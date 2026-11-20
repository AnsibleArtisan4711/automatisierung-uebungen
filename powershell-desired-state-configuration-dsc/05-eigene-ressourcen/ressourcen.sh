#!/usr/bin/env bash
# Modul 5: Eigene Ressourcen (Get/Test/Set) als Modell: ein Python-Modul liefert einen neuen Ressourcentyp "Notiz". Modell (dscsim.py).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Eine eigene Ressource besteht aus drei Funktionen: get, test, set (Modell als Python-Datei)"
mkdir -p module
cat > module/notiz.py <<'PY'
import os
TYPE = 'Notiz'
KEYS = ['Titel']

def _pfad(root, node, pr):
    return os.path.join(root, 'knoten', node, 'notizen', pr['Titel'] + '.txt')

def get(root, node, pr):
    p = _pfad(root, node, pr)
    return {'Vorhanden': os.path.exists(p), 'Text': open(p, encoding='utf-8').read() if os.path.exists(p) else None}

def test(root, node, pr):
    g = get(root, node, pr)
    return g['Vorhanden'] and g['Text'] == pr.get('Text', '')

def set(root, node, pr):
    p = _pfad(root, node, pr)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'w', encoding='utf-8').write(pr.get('Text', ''))
PY
cat module/notiz.py
step "2. Ohne das Modul ist der Typ unbekannt"
cat > cfg.yaml <<'YAML'
configuration: Eigene
node: srv01
resources:
  - type: Notiz
    name: Hinweis
    props: {Titel: wartung, Text: "Wartungsfenster Sonntag\n"}
YAML
dsc compile cfg.yaml out
step "3. Mit dem Modul (Umgebungsvariable DSC_MODULES): kompilieren, prüfen, anwenden, prüfen"
export DSC_MODULES="$P/module"
dsc compile cfg.yaml out
dsc test out/srv01.json
dsc set out/srv01.json
dsc test out/srv01.json
cat "$DSC_ROOT/knoten/srv01/notizen/wartung.txt"
step "4. Pflichteigenschaft der eigenen Ressource fehlt"
sed 's/Titel: wartung, //' cfg.yaml > f1.yaml
dsc compile f1.yaml out
step "5. So sieht eine eigene Ressource in PowerShell aus (TEXT, NICHT ausgeführt, Syntax ungeprüft)"
cat <<'PS1'
# Skriptbasiert (Fachwissen): ein Modul mit drei Funktionen und einem Schema
function Get-TargetResource  { param([string]$Titel) ... }
function Test-TargetResource { param([string]$Titel, [string]$Text) ... }   # $true oder $false
function Set-TargetResource  { param([string]$Titel, [string]$Text) ... }
# Klassenbasiert (Fachwissen): [DscResource()] class Notiz { [DscProperty(Key)] [string]$Titel; [bool]Test() {...}; [void]Set() {...}; [Notiz]Get() {...} }
PS1
step "6. Grundregeln für eigene Ressourcen (Fachwissen, aus dem Modell abgeleitet)"
cat <<'TXT'
Test ändert nie etwas und liefert nur wahr oder falsch. Set muss idempotent sein. Get beschreibt den Ist-Zustand. Der Schlüssel (hier
Titel) bestimmt, welche Instanz gemeint ist. Das Modell zeigt das Prinzip, nicht die Technik von PowerShell (MOF-Schema, Module, Gallery).
TXT
