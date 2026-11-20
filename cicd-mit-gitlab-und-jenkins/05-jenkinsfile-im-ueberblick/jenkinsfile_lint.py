#!/usr/bin/env python3
"""Einfache Formprüfung eines Jenkinsfiles (Lernmodell): Klammern, Pflichtblöcke, Stufen. KEIN Ersatz für Jenkins."""
import sys, re
t = open(sys.argv[1], encoding='utf-8').read()
t = re.sub(r'//[^\n]*', '', t)
fehler = []
if t.count('{') != t.count('}'): fehler.append('Klammern unausgewogen: %d öffnend, %d schließend' % (t.count('{'), t.count('}')))
for blk in ('pipeline', 'agent', 'stages', 'stage', 'steps'):
    if not re.search(r'\b%s\b' % blk, t): fehler.append('Block fehlt: ' + blk)
stufen = re.findall(r"stage\('([^']+)'\)", t)
n_st = len(re.findall(r'\bstage\(', t)); n_steps = len(re.findall(r'\bsteps\s*\{', t))
if n_st != n_steps: fehler.append('%d Stufen, aber %d steps-Blöcke' % (n_st, n_steps))
if re.search(r"(password|passwort|token)\s*=\s*['\"][^'\"]+['\"]", t, re.I): fehler.append('möglicher Klartext-Zugangswert im Skript')
print('Stufen:', ', '.join(stufen) if stufen else '-')
print('Ergebnis:', 'ok' if not fehler else '%d Fehler' % len(fehler))
for f in fehler: print('  -', f)
sys.exit(1 if fehler else 0)
