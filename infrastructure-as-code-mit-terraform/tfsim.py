#!/usr/bin/env python3
"""tfsim.py - Lernmodell von Terraform/OpenTofu (P22). KEIN echtes Terraform und KEIN OpenTofu.

Echt ist nur das Einlesen der HCL-Dateien (Bibliothek python-hcl2). Plan, Zustand (State), Abhaengigkeiten, Apply, Import
und Drift sind ein kleines Modell in Python. Es kennt genau EINEN Ressourcentyp, "local_file" (filename, content,
file_permission), und die Datenquelle "local_file". Befehle: validate, plan, apply, destroy, output, graph, state-list, import. Umgebungsvariablen TF_VAR_name setzen Variablen.
Ausgaben sind deutsch und bewusst NICHT das Format des echten Werkzeugs.
"""
import sys, os, re, json, glob, hashlib
import hcl2

UNKNOWN = '(bekannt nach apply)'
SENS = '(sensibel)'
FRESH = {'filename', 'content', 'file_permission'}


class Err(Exception):
    pass


def q(s):
    return s[1:-1] if isinstance(s, str) and len(s) >= 2 and s[0] == '"' and s[-1] == '"' else s


def unesc(s):
    return re.sub(r'\\(["\\nt])', lambda m: {'n': '\n', 't': '\t', '"': '"', '\\': '\\'}[m.group(1)], s)


def clean(d):
    return {k: v for k, v in d.items() if k != '__is_block__'}


def parse_dir(d):
    out = {'variable': {}, 'locals': {}, 'resource': {}, 'data': {}, 'output': {}, 'module': {}}
    files = sorted(glob.glob(os.path.join(d, '*.tf')))
    if not files:
        raise Err(f'Keine .tf-Dateien in {d}')
    for f in files:
        try:
            doc = hcl2.loads(open(f, encoding='utf-8').read())
        except Exception as e:
            raise Err(f'Syntaxfehler in {os.path.basename(f)} (HCL-Parser: {type(e).__name__})')
        for b in doc.get('variable', []):
            for n, a in b.items():
                out['variable'][q(n)] = clean(a)
        for b in doc.get('locals', []):
            out['locals'].update(clean(b))
        for key in ('resource', 'data'):
            for b in doc.get(key, []):
                for t, names in b.items():
                    for n, a in names.items():
                        out[key][(q(t), q(n))] = clean(a)
        for key in ('output', 'module'):
            for b in doc.get(key, []):
                for n, a in b.items():
                    out[key][q(n)] = clean(a)
    return out


class Mod:
    def __init__(self, d, prefix, args, parent, overrides):
        self.dir, self.prefix, self.args, self.parent, self.ov = d, prefix, args, parent, overrides
        self.b = parse_dir(d)
        self.children = {}
        for n, a in self.b['module'].items():
            src = q(a['source'])
            self.children[n] = Mod(os.path.normpath(os.path.join(d, src)), prefix + f'module.{n}.', clean(a), self, {})

    def all_res(self):
        for k in sorted(self.b['resource']):
            yield self, k
        for n in sorted(self.children):
            yield from self.children[n].all_res()

    def sens_vars(self):
        return {n for n, a in self.b['variable'].items() if a.get('sensitive') is True}


def exprs_in(raw):
    """alle ${...}-Ausdruecke in einem Rohwert (rekursiv)"""
    if isinstance(raw, str):
        return re.findall(r'\$\{([^{}]*)\}', raw)
    if isinstance(raw, list):
        return [e for x in raw for e in exprs_in(x)]
    if isinstance(raw, dict):
        return [e for k, x in raw.items() if k != '__is_block__' for e in exprs_in(x)]
    return []


def refs_in(expr):
    expr = re.sub(r'"[^"]*"', '', expr)
    out = []
    for m in re.finditer(r'(?<![\w.\]])([A-Za-z_][\w-]*(?:\[[^\]]*\])?(?:\.[A-Za-z_][\w-]*(?:\[[^\]]*\])?)+)', expr):
        out.append(re.findall(r'\[[^\]]+\]|[A-Za-z_][\w-]*', m.group(1)))
    return out


class Sim:
    def __init__(self, d, statefile, ov):
        self.root = Mod(d, '', {}, None, ov)
        self.sf = statefile
        self.state = {'version': 1, 'serial': 0, 'resources': {}}
        if os.path.exists(statefile):
            self.state = json.load(open(statefile, encoding='utf-8'))
        self.cache = {}
        self.pending = set()
        self.res = {}
        for mod, (t, n) in self.root.all_res():
            self.res[mod.prefix + f'{t}.{n}'] = (mod, t, n)

    # ---------- Auswertung ----------
    def var(self, mod, name):
        v = mod.b['variable'].get(name)
        if v is None:
            raise Err(f'Variable "{name}" ist nicht deklariert')
        if mod.parent is None:
            if name in mod.ov:
                val = mod.ov[name]
            elif 'default' in v:
                val = self.lit(v['default'])
            else:
                raise Err(f'Variable "{name}" hat keinen Wert (kein default, kein -var)')
        else:
            if name in mod.args:
                val = self.ev(mod.parent, mod.args[name], None)
            elif 'default' in v:
                val = self.lit(v['default'])
            else:
                raise Err(f'Pflichtargument "{name}" fehlt im Modulaufruf {mod.prefix.rstrip(".")}')
        t = q(v.get('type', '"string"')) if isinstance(v.get('type'), str) else 'string'
        t = t.replace('${', '').replace('}', '')
        if t == 'number':
            try:
                val = int(val)
            except (TypeError, ValueError):
                raise Err(f'Variable "{name}": "{val}" ist keine Zahl')
        return val

    def lit(self, raw):
        if isinstance(raw, str):
            return unesc(q(raw)) if raw.startswith('"') else raw
        return raw

    def tmpl(self, mod, s, ctx):
        def sub(m):
            v = self.expr(mod, m.group(1), ctx)
            return str(v)
        parts = re.split(r'(\$\{[^{}]*\})', s)
        return ''.join(sub(re.fullmatch(r'\$\{([^{}]*)\}', p)) if p.startswith('${') and p.endswith('}') else unesc(p) for p in parts)

    def ev(self, mod, raw, ctx):
        if isinstance(raw, list):
            return [self.ev(mod, x, ctx) for x in raw]
        if isinstance(raw, dict):
            return {k: self.ev(mod, v, ctx) for k, v in raw.items() if k != '__is_block__'}
        if isinstance(raw, str):
            m = re.fullmatch(r'\$\{([^{}]*)\}', raw)
            if m:
                return self.expr(mod, m.group(1), ctx)
            if raw.startswith('"') and raw.endswith('"'):
                return self.tmpl(mod, raw[1:-1], ctx)
            return self.tmpl(mod, raw, ctx)
        return raw

    def expr(self, mod, e, ctx):
        e = e.strip()
        if re.fullmatch(r'-?\d+', e):
            return int(e)
        if e in ('true', 'false'):
            return e == 'true'
        if len(e) >= 2 and e[0] == '"' and e[-1] == '"':
            return self.tmpl(mod, e[1:-1], ctx)
        m = re.fullmatch(r'(upper|lower|length)\((.*)\)', e)
        if m:
            v = self.expr(mod, m.group(2), ctx)
            return {'upper': lambda x: str(x).upper(), 'lower': lambda x: str(x).lower(), 'length': len}[m.group(1)](v)
        m = re.fullmatch(r'join\(\s*("[^"]*")\s*,(.*)\)', e)
        if m:
            return q(m.group(1)).join(str(x) for x in self.expr(mod, m.group(2), ctx))
        m = re.fullmatch(r'\[(.*)\]', e)
        if m:
            return [self.expr(mod, x, ctx) for x in re.findall(r'"[^"]*"|[^,\s][^,]*', m.group(1))] if m.group(1).strip() else []
        tok = re.findall(r'\[[^\]]+\]|[A-Za-z_][\w-]*', e)
        if not tok or not re.fullmatch(r'[A-Za-z_][\w\-\.\[\]\*]*', e):
            raise Err(f'Ausdruck wird vom Modell nicht unterstützt: {e}')
        return self.ref(mod, tok, ctx)

    def ref(self, mod, tok, ctx):
        h = tok[0]
        if h == 'var':
            return self.var(mod, tok[1])
        if h == 'local':
            if tok[1] not in mod.b['locals']:
                raise Err(f'Verweis auf nicht deklarierten lokalen Wert: local.{tok[1]}')
            return self.ev(mod, mod.b['locals'][tok[1]], ctx)
        if h == 'count':
            return ctx['index']
        if h == 'data':
            t, n = tok[1], tok[2]
            if (t, n) not in mod.b['data']:
                raise Err(f'Verweis auf nicht deklarierte Datenquelle: data.{t}.{n}')
            fn = self.ev(mod, mod.b['data'][(t, n)]['filename'], ctx)
            if not os.path.exists(fn):
                raise Err(f'Datenquelle data.{t}.{n}: Datei {fn} nicht gefunden')
            return open(fn, encoding='utf-8').read()
        if h == 'module':
            ch = mod.children.get(tok[1])
            if ch is None or tok[2] not in ch.b['output']:
                raise Err(f'Verweis auf nicht vorhandene Modulausgabe: module.{tok[1]}.{tok[2]}')
            return self.ev(ch, ch.b['output'][tok[2]]['value'], ctx)
        t, n = h, tok[1]
        if (t, n) not in mod.b['resource']:
            raise Err(f'Verweis auf nicht deklarierte Ressource: {t}.{n}')
        rest = tok[2:]
        idx = None
        if rest and rest[0].startswith('['):
            ix = rest[0][1:-1]
            idx = ctx['index'] if ix == 'count.index' else int(ix)
            rest = rest[1:]
        return self.attr(mod.prefix + f'{t}.{n}', idx, rest[0] if rest else 'id')

    def count(self, addr):
        mod, t, n = self.res[addr]
        c = mod.b['resource'][(t, n)].get('count')
        return None if c is None else int(self.ev(mod, c, {'index': 0}))

    def inst_addrs(self, addr):
        c = self.count(addr)
        return [addr] if c is None else [f'{addr}[{i}]' for i in range(c)]

    def attr(self, addr, idx, name):
        full = addr if idx is None else f'{addr}[{idx}]'
        if name == 'id':
            if full in self.pending:
                return UNKNOWN
            r = self.state['resources'].get(full)
            return r['attrs']['id'] if r else UNKNOWN
        key = (full, name)
        if key not in self.cache:
            mod, t, n = self.res[addr]
            body = mod.b['resource'][(t, n)]
            if name == 'file_permission' and name not in body:
                self.cache[key] = '0644'
            elif name not in body:
                raise Err(f'{addr} hat kein Attribut "{name}"')
            else:
                self.cache[key] = None
                self.cache[key] = self.ev(mod, body[name], {'index': idx or 0})
        return self.cache[key]

    # ---------- Abhaengigkeiten ----------
    def deps_of(self, addr):
        mod, t, n = self.res[addr]
        body = mod.b['resource'][(t, n)]
        out = set()
        todo = list(exprs_in({k: v for k, v in body.items() if k != 'depends_on'}))
        for d in body.get('depends_on', []):
            todo += exprs_in(d)
        seen = set()
        while todo:
            e = todo.pop()
            for tok in refs_in(e):
                h = tok[0]
                if h == 'local' and ('l', mod.prefix, tok[1]) not in seen:
                    seen.add(('l', mod.prefix, tok[1]))
                    todo += exprs_in(mod.b['locals'].get(tok[1]))
                elif h == 'module' and tok[1] in mod.children:
                    ch = mod.children[tok[1]]
                    o = ch.b['output'].get(tok[2], {}).get('value')
                    for e2 in exprs_in(o):
                        for t2 in refs_in(e2):
                            if (t2[0], t2[1]) in ch.b['resource']:
                                out.add(ch.prefix + f'{t2[0]}.{t2[1]}')
                elif h in ('var', 'data', 'count'):
                    continue
                elif (h, tok[1] if len(tok) > 1 else '') in mod.b['resource']:
                    out.add(mod.prefix + f'{h}.{tok[1]}')
        out.discard(addr)
        return out

    def order(self):
        deps = {a: self.deps_of(a) for a in self.res}
        done, order = set(), []
        while len(done) < len(deps):
            ready = sorted(a for a in deps if a not in done and deps[a] <= done)
            if not ready:
                rest = sorted(a for a in deps if a not in done)
                raise Err('Zyklus in den Abhängigkeiten: ' + ', '.join(rest))
            a = ready[0]
            done.add(a)
            order.append(a)
        return order, deps

    # ---------- Befehle ----------
    def validate(self, quiet=False):
        errs = []
        for mod, (t, n) in self.root.all_res():
            body = mod.b['resource'][(t, n)]
            if t != 'local_file':
                errs.append(f'Ressourcentyp "{t}" kennt das Modell nicht (nur local_file)')
                continue
            for k in ('filename', 'content'):
                if k not in body:
                    errs.append(f'{mod.prefix}{t}.{n}: Pflichtargument "{k}" fehlt')
            for e in exprs_in(body):
                for tok in refs_in(e):
                    h = tok[0]
                    if h == 'var' and tok[1] not in mod.b['variable']:
                        errs.append(f'{mod.prefix}{t}.{n}: Variable "{tok[1]}" ist nicht deklariert')
                    elif h == 'local' and tok[1] not in mod.b['locals']:
                        errs.append(f'{mod.prefix}{t}.{n}: lokaler Wert "{tok[1]}" ist nicht deklariert')
                    elif h not in ('var', 'local', 'data', 'module', 'count') and (h, tok[1]) not in mod.b['resource']:
                        errs.append(f'{mod.prefix}{t}.{n}: Verweis auf nicht deklarierte Ressource {h}.{tok[1]}')
        try:
            self.order()
        except Err as e:
            errs.append(str(e))
        if errs:
            print('Konfiguration ist UNGÜLTIG:')
            for e in errs:
                print('  -', e)
            return 1
        if not quiet:
            print('Konfiguration ist gültig.')
        return 0

    def desired(self):
        want = {}
        order, _ = self.order()
        sens = self.root.sens_vars()
        for a in order:
            mod, t, n = self.res[a]
            for ia in self.inst_addrs(a):
                idx = None if ia == a else int(ia[len(a) + 1:-1])
                body = mod.b['resource'][(t, n)]
                attrs = {k: self.attr(a, idx, k) for k in ('filename', 'content', 'file_permission')}
                s = any(re.search(r'\bvar\.' + v + r'\b', e) for e in exprs_in(body.get('content')) for v in mod.sens_vars())
                want[ia] = {'attrs': attrs, 'sens': s}
        return want, order

    def refresh(self):
        notes = []
        for addr in sorted(self.state['resources']):
            r = self.state['resources'][addr]
            fn = r['attrs']['filename']
            if not os.path.exists(fn):
                notes.append(f'Drift: {addr}: Datei {os.path.basename(fn)} wurde außerhalb gelöscht')
                del self.state['resources'][addr]
                continue
            cur = open(fn, encoding='utf-8').read()
            if cur != r['attrs']['content']:
                notes.append(f'Drift: {addr}: Inhalt von {os.path.basename(fn)} wurde außerhalb geändert')
                r['attrs']['content'] = cur
        return notes

    def make_plan(self):
        notes = self.refresh()
        self.pending = set()
        for _ in range(5):
            self.cache = {}
            want, order = self.desired()
            acts = []
            for a, w in want.items():
                cur = self.state['resources'].get(a)
                if cur is None:
                    acts.append(('create', a, w, None))
                else:
                    diff = [k for k in FRESH if cur['attrs'].get(k) != w['attrs'][k]]
                    if 'filename' in diff:
                        acts.append(('replace', a, w, cur))
                    elif diff:
                        acts.append(('update', a, w, cur))
            newp = {a for k, a, w, c in acts if k in ('create', 'replace')}
            if newp == self.pending:
                break
            self.pending = newp
        for a in sorted(set(self.state['resources']) - set(want), reverse=True):
            acts.append(('destroy', a, None, self.state['resources'][a]))
        return notes, acts

    def show_plan(self, notes, acts):
        for n in notes:
            print(n)
        sym = {'create': '+', 'update': '~', 'replace': '-/+', 'destroy': '-'}
        txt = {'create': 'wird erstellt', 'update': 'wird geändert', 'replace': 'wird ersetzt', 'destroy': 'wird gelöscht'}
        for k, a, w, cur in acts:
            print(f'# {a} {txt[k]}')
            src = w['attrs'] if w else cur['attrs']
            for key in ('filename', 'content', 'file_permission'):
                if k in ('update', 'replace') and cur['attrs'].get(key) == src[key]:
                    continue
                if k == 'destroy' and key != 'filename':
                    continue
                hide = bool(w and w['sens'] and key == 'content')
                v = json.dumps(SENS if hide else src[key], ensure_ascii=False)
                old = ''
                if k in ('update', 'replace'):
                    old = ' (vorher: ' + json.dumps(SENS if hide else cur['attrs'].get(key), ensure_ascii=False) + ')'
                print(f'  {sym[k]} {key} = {v}{old}')
        c = {k: sum(1 for x in acts if x[0] == k) for k in ('create', 'update', 'replace', 'destroy')}
        if not acts:
            print('Keine Änderungen. Die Infrastruktur entspricht der Konfiguration.')
        else:
            print(f'Plan: {c["create"]} hinzufügen, {c["update"]} ändern, {c["replace"]} ersetzen, {c["destroy"]} löschen.')
        return c

    def save(self, changed):
        if changed:
            self.state['serial'] += 1
        json.dump(self.state, open(self.sf, 'w', encoding='utf-8'), indent=1, sort_keys=True, ensure_ascii=False)

    def write(self, a, w):
        at = w['attrs']
        os.makedirs(os.path.dirname(at['filename']), exist_ok=True)
        open(at['filename'], 'w', encoding='utf-8').write(at['content'])
        os.chmod(at['filename'], int(at['file_permission'], 8))
        rid = 'id-' + hashlib.sha1(at['filename'].encode()).hexdigest()[:8]
        self.state['resources'][a] = {'type': 'local_file', 'attrs': dict(at, id=rid)}

    def apply(self, auto_destroy=False):
        notes, acts = self.make_plan()
        self.show_plan(notes, acts)
        self.pending = set()
        if notes and not acts:
            self.save(True)
        n = {'create': 0, 'update': 0, 'replace': 0, 'destroy': 0}
        for k, a, w, cur in acts:
            if k in ('destroy', 'replace'):
                fn = cur['attrs']['filename']
                if os.path.exists(fn):
                    os.remove(fn)
                del self.state['resources'][a]
            if k != 'destroy':
                self.cache = {}
                want, _ = self.desired()
                self.write(a, want[a])
            n[k] += 1
            print(f'{a}: {txt_done[k]}')
        if acts or notes:
            self.save(bool(acts) or bool(notes))
        print(f'Apply abgeschlossen: {n["create"]} hinzugefügt, {n["update"]} geändert, {n["replace"]} ersetzt, {n["destroy"]} gelöscht.')
        return 0

    def destroy(self):
        order, _ = self.order()
        inst = [i for a in reversed(order) for i in reversed(self.inst_addrs(a))]
        rest = sorted(set(self.state['resources']) - set(inst), reverse=True)
        for a in [x for x in inst if x in self.state['resources']] + rest:
            fn = self.state['resources'][a]['attrs']['filename']
            if os.path.exists(fn):
                os.remove(fn)
            print(f'{a}: gelöscht')
            del self.state['resources'][a]
        self.save(True)
        print('Destroy abgeschlossen.')
        return 0

    def outputs(self):
        self.cache = {}
        for n in sorted(self.root.b['output']):
            o = self.root.b['output'][n]
            v = SENS if o.get('sensitive') is True else self.ev(self.root, o['value'], {'index': 0})
            print(f'{n} = {json.dumps(v, ensure_ascii=False)}')
        return 0

    def do_import(self, addr, fn):
        if addr not in self.res:
            raise Err(f'Keine Ressource {addr} in der Konfiguration')
        if not os.path.exists(fn):
            raise Err(f'Datei {fn} existiert nicht')
        content = open(fn, encoding='utf-8').read()
        perm = format(os.stat(fn).st_mode & 0o777, '04o')
        rid = 'id-' + hashlib.sha1(fn.encode()).hexdigest()[:8]
        self.state['resources'][addr] = {'type': 'local_file', 'attrs': {'filename': fn, 'content': content, 'file_permission': perm, 'id': rid}}
        self.save(True)
        print(f'{addr}: importiert aus {fn}')
        return 0


txt_done = {'create': 'erstellt', 'update': 'geändert', 'replace': 'ersetzt', 'destroy': 'gelöscht'}


def main(argv):
    ov, statefile, d = {k[7:]: v for k, v in sorted(os.environ.items()) if k.startswith('TF_VAR_')}, 'terraform.tfstate.json', '.'
    args, i = [], 0
    while i < len(argv):
        a = argv[i]
        if a == '-var':
            k, _, v = argv[i + 1].partition('=')
            ov[k] = v
            i += 2
        elif a == '-state':
            statefile = argv[i + 1]
            i += 2
        elif a == '-chdir':
            d = argv[i + 1]
            i += 2
        else:
            args.append(a)
            i += 1
    if not args:
        print(__doc__)
        return 2
    cmd = args[0]
    try:
        sim = Sim(d, statefile, ov)
        lock = statefile + '.lock'
        if cmd in ('apply', 'destroy', 'import'):
            if os.path.exists(lock):
                raise Err(f'Zustand ist gesperrt ({os.path.basename(lock)} vorhanden): ein anderer Lauf ist aktiv')
            open(lock, 'w').write('gesperrt\n')
        try:
            if cmd == 'validate':
                return sim.validate()
            if cmd == 'plan':
                if sim.validate(True):
                    return 1
                sim.show_plan(*sim.make_plan())
                return 0
            if cmd == 'apply':
                if sim.validate(True):
                    return 1
                return sim.apply()
            if cmd == 'destroy':
                return sim.destroy()
            if cmd == 'graph':
                order, deps = sim.order()
                for a in order:
                    print(f'{a} <- ' + (', '.join(sorted(deps[a])) or '(keine)'))
                return 0
            if cmd == 'output':
                return sim.outputs()
            if cmd == 'state-list':
                for a in sorted(sim.state['resources']):
                    print(a)
                return 0
            if cmd == 'import':
                return sim.do_import(args[1], args[2])
            raise Err(f'Unbekannter Befehl: {cmd}')
        finally:
            if cmd in ('apply', 'destroy', 'import') and os.path.exists(lock):
                os.remove(lock)
    except Err as e:
        print(f'Fehler: {e}')
        return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
