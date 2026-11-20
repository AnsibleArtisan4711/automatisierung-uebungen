#!/usr/bin/env python3
"""Lern-Läufer für eine vereinfachte .gitlab-ci.yml (Modell, KEIN GitLab Runner).
Unterstützt: stages, variables (global und je Job), before_script, script, allow_failure, when (on_success/always/on_failure),
artifacts.paths, cache (key.files, paths). Jeder Job läuft in einem frischen Ordner. Aufruf: runner.py DATEI.yml ARBEITSORDNER [validate]"""
import sys, os, subprocess, shutil, hashlib, yaml, glob

def pruefen(cfg):
    fehler = []
    stages = cfg.get('stages', ['test'])
    for name, job in cfg.items():
        if name in ('stages', 'variables', 'default'): continue
        if not isinstance(job, dict): fehler.append('%s: kein Job' % name); continue
        if job.get('stage', 'test') not in stages: fehler.append('%s: Stufe %r ist nicht in stages' % (name, job.get('stage', 'test')))
        if not job.get('script'): fehler.append('%s: script fehlt' % name)
    return fehler

def kopiere(paths, quelle, ziel):
    for p in paths:
        for f in glob.glob(os.path.join(quelle, p)):
            r = os.path.relpath(f, quelle); d = os.path.join(ziel, r); os.makedirs(os.path.dirname(d) or ziel, exist_ok=True)
            if os.path.isdir(f): shutil.copytree(f, d, dirs_exist_ok=True)
            else: shutil.copy2(f, d)

def lauf(cfg, arbeit, quellordner):
    stages = cfg.get('stages', ['test']); glob_vars = {k: str(v) for k, v in cfg.get('variables', {}).items()}
    jobs = {n: j for n, j in cfg.items() if n not in ('stages', 'variables', 'default') and isinstance(j, dict)}
    art = os.path.join(arbeit, 'artefakte'); cache = os.path.join(arbeit, 'cache'); os.makedirs(art, exist_ok=True); os.makedirs(cache, exist_ok=True)
    gescheitert = False; ergebnis = {}
    for st in stages:
        for name, j in jobs.items():
            if j.get('stage', 'test') != st: continue
            when = j.get('when', 'on_success')
            if gescheitert and when == 'on_success': print('  [%s] %-8s übersprungen (vorherige Stufe fehlgeschlagen)' % (st, name)); ergebnis[name] = 'übersprungen'; continue
            if not gescheitert and when == 'on_failure': print('  [%s] %-8s übersprungen (nur bei Fehler)' % (st, name)); ergebnis[name] = 'übersprungen'; continue
            d = os.path.join(arbeit, 'job-' + name); shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
            for f in os.listdir(quellordner): shutil.copy2(os.path.join(quellordner, f), d) if os.path.isfile(os.path.join(quellordner, f)) else None
            for vorher in os.listdir(art): shutil.copytree(os.path.join(art, vorher), d, dirs_exist_ok=True)   # Artefakte früherer Jobs
            c = j.get('cache')
            if c:
                inh = b''.join(open(os.path.join(d, f), 'rb').read() for f in c.get('key', {}).get('files', []) if os.path.exists(os.path.join(d, f)))
                key = hashlib.sha256(inh).hexdigest()[:8]; cd = os.path.join(cache, key)
                if os.path.isdir(cd): shutil.copytree(cd, d, dirs_exist_ok=True); print('  [%s] %-8s Cache %s: Treffer' % (st, name, key))
                else: print('  [%s] %-8s Cache %s: fehlt' % (st, name, key))
            env = dict(os.environ); env.update(glob_vars); env.update({k: str(v) for k, v in j.get('variables', {}).items()}); env['CI_JOB_NAME'] = name; env['CI_JOB_STAGE'] = st
            zeilen = list(cfg.get('default', {}).get('before_script', [])) + list(j.get('before_script', [])) + list(j['script'])
            rc = 0
            for z in zeilen:
                p = subprocess.run(['bash', '-c', z], cwd=d, env=env, capture_output=True, text=True)
                for l in (p.stdout + p.stderr).splitlines(): print('      | ' + l)
                if p.returncode: rc = p.returncode; break
            if rc == 0:
                if j.get('artifacts'): kopiere(j['artifacts'].get('paths', []), d, os.path.join(art, name))
                if c: kopiere(c.get('paths', []), d, cd)
                print('  [%s] %-8s OK' % (st, name)); ergebnis[name] = 'OK'
            elif j.get('allow_failure'): print('  [%s] %-8s FEHLER (erlaubt, Code %d)' % (st, name, rc)); ergebnis[name] = 'Warnung'
            else: print('  [%s] %-8s FEHLER (Code %d)' % (st, name, rc)); ergebnis[name] = 'FEHLER'; gescheitert = True
    return ergebnis, gescheitert

if __name__ == '__main__':
    cfg = yaml.safe_load(open(sys.argv[1], encoding='utf-8')); f = pruefen(cfg)
    if f: print('Prüfung: %d Fehler' % len(f)); [print('  - ' + x) for x in f]; sys.exit(2)
    print('Prüfung: ok')
    if len(sys.argv) > 3 and sys.argv[3] == 'validate': sys.exit(0)
    erg, bad = lauf(cfg, sys.argv[2], os.path.dirname(os.path.abspath(sys.argv[1])))
    print('Ergebnis:', ', '.join('%s=%s' % kv for kv in erg.items())); sys.exit(1 if bad else 0)
