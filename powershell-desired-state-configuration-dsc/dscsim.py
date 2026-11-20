#!/usr/bin/env python3
"""dscsim.py - Lernmodell von PowerShell Desired State Configuration (P24). KEIN PowerShell und KEIN echtes DSC.

Modelliert werden: Konfiguration -> Kompilieren (mit Prüfsumme), Ressourcen mit Get/Test/Set (File, Setting, Service; die
"Dateisysteme", Einstellungen und Dienste der Knoten sind Dateien unter dem Wurzelverzeichnis), Local Configuration Manager
(Modell: RefreshMode Push/Pull, ConfigurationMode ApplyOnly/ApplyAndMonitor/ApplyAndAutoCorrect), Pull-Verzeichnis, Drift.
Die Ausgaben sind deutsch und NICHT das Format der echten Werkzeuge.
Befehle: compile, get, test, set, lcm-set, lcm-get, refresh
"""
import sys, os, json, hashlib, shutil
import yaml

TYPES = {}
class Err(Exception):
    pass

def node_dir(root, node):
    return os.path.join(root, 'knoten', node)

def path_of(root, node, p):
    return os.path.join(node_dir(root, node), p.lstrip('/'))

def jload(p, default):
    return json.load(open(p, encoding='utf-8')) if os.path.exists(p) else default

def jsave(p, d):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    json.dump(d, open(p, 'w', encoding='utf-8'), indent=1, sort_keys=True, ensure_ascii=False)

# ---- Ressourcen: get / test / set --------------------------------------------------------------------------
def file_get(root, node, pr):
    p = path_of(root, node, pr['DestinationPath'])
    return {'Ensure': 'Present' if os.path.exists(p) else 'Absent', 'Contents': open(p, encoding='utf-8').read() if os.path.exists(p) else None}

def file_test(root, node, pr):
    g = file_get(root, node, pr)
    want = pr.get('Ensure', 'Present')
    if want == 'Absent':
        return g['Ensure'] == 'Absent'
    return g['Ensure'] == 'Present' and ('Contents' not in pr or g['Contents'] == pr['Contents'])

def file_set(root, node, pr):
    p = path_of(root, node, pr['DestinationPath'])
    if pr.get('Ensure', 'Present') == 'Absent':
        if os.path.exists(p):
            os.remove(p)
        return
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'w', encoding='utf-8').write(pr.get('Contents', ''))

def set_store(root, node):
    return os.path.join(node_dir(root, node), 'einstellungen.json')

def setting_get(root, node, pr):
    d = jload(set_store(root, node), {})
    return {'Ensure': 'Present' if pr['Key'] in d else 'Absent', 'Value': d.get(pr['Key'])}

def setting_test(root, node, pr):
    g = setting_get(root, node, pr)
    if pr.get('Ensure', 'Present') == 'Absent':
        return g['Ensure'] == 'Absent'
    return g['Ensure'] == 'Present' and g['Value'] == pr['Value']

def setting_set(root, node, pr):
    d = jload(set_store(root, node), {})
    if pr.get('Ensure', 'Present') == 'Absent':
        d.pop(pr['Key'], None)
    else:
        d[pr['Key']] = pr['Value']
    jsave(set_store(root, node), d)

def svc_store(root, node):
    return os.path.join(node_dir(root, node), 'dienste.json')

def service_get(root, node, pr):
    d = jload(svc_store(root, node), {})
    return {'State': d.get(pr['Name'], {}).get('State', 'Stopped'), 'StartupType': d.get(pr['Name'], {}).get('StartupType', 'Manual')}

def service_test(root, node, pr):
    g = service_get(root, node, pr)
    return all(g[k] == pr[k] for k in ('State', 'StartupType') if k in pr)

def service_set(root, node, pr):
    d = jload(svc_store(root, node), {})
    cur = d.setdefault(pr['Name'], {'State': 'Stopped', 'StartupType': 'Manual'})
    for k in ('State', 'StartupType'):
        if k in pr:
            cur[k] = pr[k]
    jsave(svc_store(root, node), d)

TYPES.update({'File': (file_get, file_test, file_set, ['DestinationPath']), 'Setting': (setting_get, setting_test, setting_set, ['Key']),
              'Service': (service_get, service_test, service_set, ['Name'])})

def load_modules(d):
    for f in sorted(os.listdir(d)):
        if f.endswith('.py'):
            ns = {}
            exec(compile(open(os.path.join(d, f), encoding='utf-8').read(), f, 'exec'), ns)
            TYPES[ns['TYPE']] = (ns['get'], ns['test'], ns['set'], ns.get('KEYS', []))

# ---- Kompilieren ----------------------------------------------------------------------------------------------
def order(res):
    names = {f"{r['type']}/{r['name']}": r for r in res}
    done, out = set(), []
    while len(done) < len(names):
        ready = sorted(k for k, r in names.items() if k not in done and set(r.get('dependsOn', [])) <= done)
        if not ready:
            raise Err('Zyklus oder unbekannte Abhängigkeit bei: ' + ', '.join(sorted(k for k in names if k not in done)))
        done.add(ready[0]); out.append(names[ready[0]])
    return out

def compile_cfg(src, outdir):
    try:
        doc = yaml.safe_load(open(src, encoding='utf-8'))
    except yaml.YAMLError as e:
        raise Err(f'Syntaxfehler in {os.path.basename(src)} (YAML)')
    res = doc.get('resources', [])
    ids = set()
    for r in res:
        if r['type'] not in TYPES:
            raise Err(f"Unbekannter Ressourcentyp: {r['type']} (Modell kennt: {', '.join(sorted(TYPES))})")
        for k in TYPES[r['type']][3]:
            if k not in r.get('props', {}):
                raise Err(f"{r['type']}/{r['name']}: Pflichteigenschaft {k} fehlt")
        ids.add(f"{r['type']}/{r['name']}")
    for r in res:
        for d in r.get('dependsOn', []):
            if d not in ids:
                raise Err(f"{r['type']}/{r['name']}: dependsOn verweist auf unbekannte Ressource {d}")
    ordered = order(res)
    out = {'configuration': doc['configuration'], 'node': doc['node'], 'resources': ordered}
    os.makedirs(outdir, exist_ok=True)
    p = os.path.join(outdir, doc['node'] + '.json')
    jsave(p, out)
    cs = hashlib.sha256(open(p, 'rb').read()).hexdigest()
    open(p + '.checksum', 'w').write(cs + '\n')
    print(f"kompiliert: {doc['node']}.json ({len(ordered)} Ressourcen) + Prüfsumme")

# ---- Anwenden / Prüfen ----------------------------------------------------------------------------------------------
def run(root, cfgfile, mode):
    cfg = json.load(open(cfgfile, encoding='utf-8'))
    node = cfg['node']
    changed = drift = 0
    for r in cfg['resources']:
        g, t, s, _ = TYPES[r['type']]
        ok = t(root, node, r['props'])
        tag = f"{r['type']}/{r['name']}"
        if ok:
            print(f'[Test] {tag}: im Sollzustand')
        else:
            drift += 1
            if mode == 'test':
                print(f'[Test] {tag}: ABWEICHUNG')
            else:
                s(root, node, r['props'])
                changed += 1
                print(f'[Set]  {tag}: angewendet')
    return changed, drift

def cmd_get(root, cfgfile):
    cfg = json.load(open(cfgfile, encoding='utf-8'))
    for r in cfg['resources']:
        print(f"{r['type']}/{r['name']}: " + json.dumps(TYPES[r['type']][0](root, cfg['node'], r['props']), ensure_ascii=False, sort_keys=True))

def lcm_path(root, node):
    return os.path.join(node_dir(root, node), 'lcm.json')

def lcm_get(root, node):
    return jload(lcm_path(root, node), {'RefreshMode': 'Push', 'ConfigurationMode': 'ApplyAndMonitor', 'RefreshFrequencyMins': 30, 'PullDir': None})

def refresh(root, node):
    l = lcm_get(root, node)
    cur = os.path.join(node_dir(root, node), 'aktuell.json')
    marker = os.path.join(node_dir(root, node), 'angewendet.txt')
    neu = False
    if l['RefreshMode'] == 'Pull':
        src = os.path.join(l['PullDir'], node + '.json')
        if not os.path.exists(src):
            raise Err(f'Pull-Verzeichnis enthält keine Konfiguration für {node}')
        cs = open(src + '.checksum').read().strip()
        if hashlib.sha256(open(src, 'rb').read()).hexdigest() != cs:
            raise Err('Prüfsumme der Konfiguration stimmt nicht - Konfiguration wird nicht übernommen')
        if not os.path.exists(cur) or hashlib.sha256(open(cur, 'rb').read()).hexdigest() != cs:
            os.makedirs(os.path.dirname(cur), exist_ok=True)
            shutil.copy(src, cur)
            neu = True
            print(f'Pull: neue Konfiguration übernommen (Prüfsumme {cs[:8]})')
        else:
            print('Pull: keine neue Konfiguration')
    if not os.path.exists(cur):
        raise Err('Keine Konfiguration vorhanden (weder per Push noch per Pull)')
    mode = l['ConfigurationMode']
    if neu or not os.path.exists(marker):
        ch, dr = run(root, cur, 'set')
        open(marker, 'w').write('ja\n')
        print(f'Konsistenzlauf (neue Konfiguration angewendet): {ch} Änderung(en)')
    elif mode == 'ApplyOnly':
        print('ApplyOnly: keine Prüfung nach dem ersten Anwenden')
    elif mode == 'ApplyAndMonitor':
        ch, dr = run(root, cur, 'test')
        print(f'ApplyAndMonitor: {dr} Abweichung(en) gemeldet, nichts geändert')
    else:
        ch, dr = run(root, cur, 'set')
        print(f'ApplyAndAutoCorrect: {dr} Abweichung(en) korrigiert')

def main(a):
    root = os.environ.get('DSC_ROOT', '/tmp/p24/wurzel')
    mods = os.environ.get('DSC_MODULES')
    if mods:
        load_modules(mods)
    try:
        c = a[0]
        if c == 'compile':
            compile_cfg(a[1], a[2])
        elif c == 'get':
            cmd_get(root, a[1])
        elif c == 'test':
            ch, dr = run(root, a[1], 'test')
            print('InDesiredState:', 'True' if dr == 0 else 'False')
            return 0 if dr == 0 else 1
        elif c == 'set':
            cfg = json.load(open(a[1], encoding='utf-8'))
            n = node_dir(root, cfg['node'])
            os.makedirs(n, exist_ok=True)
            shutil.copy(a[1], os.path.join(n, 'aktuell.json'))
            ch, dr = run(root, a[1], 'set')
            open(os.path.join(n, 'angewendet.txt'), 'w').write('ja\n')
            print(f'Zusammenfassung: {ch} Ressource(n) angewendet')
        elif c == 'lcm-set':
            node = a[1]
            l = lcm_get(root, node)
            for kv in a[2:]:
                k, _, v = kv.partition('=')
                l[k] = int(v) if k == 'RefreshFrequencyMins' else v
            if l['RefreshMode'] not in ('Push', 'Pull', 'Disabled'):
                raise Err('RefreshMode muss Push, Pull oder Disabled sein')
            if l['ConfigurationMode'] not in ('ApplyOnly', 'ApplyAndMonitor', 'ApplyAndAutoCorrect'):
                raise Err('ConfigurationMode muss ApplyOnly, ApplyAndMonitor oder ApplyAndAutoCorrect sein')
            jsave(lcm_path(root, node), l)
            print(f'LCM von {node} gesetzt')
        elif c == 'lcm-get':
            for k, v in sorted(lcm_get(root, a[1]).items()):
                print(f'{k} = {v}')
        elif c == 'refresh':
            refresh(root, a[1])
        else:
            raise Err(f'Unbekannter Befehl: {c}')
    except Err as e:
        print(f'Fehler: {e}')
        return 1
    return 0

if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
