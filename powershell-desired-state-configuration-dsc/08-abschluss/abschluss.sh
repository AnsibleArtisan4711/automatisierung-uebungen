#!/usr/bin/env bash
# Modul 8: Abschlussprojekt: Webserver-Knoten mit Pull, AutoCorrect, eigener Ressource, Drift und Abnahmeliste. Modell (dscsim.py).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Eigene Ressource und Konfiguration des Projekts"
mkdir -p module
cat > module/notiz.py <<'PY'
import os
TYPE = 'Notiz'
KEYS = ['Titel']
def _p(root, node, pr): return os.path.join(root, 'knoten', node, 'notizen', pr['Titel'] + '.txt')
def get(root, node, pr):
    p = _p(root, node, pr)
    return {'Vorhanden': os.path.exists(p), 'Text': open(p, encoding='utf-8').read() if os.path.exists(p) else None}
def test(root, node, pr):
    g = get(root, node, pr); return g['Vorhanden'] and g['Text'] == pr.get('Text', '')
def set(root, node, pr):
    p = _p(root, node, pr); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'w', encoding='utf-8').write(pr.get('Text', ''))
PY
export DSC_MODULES="$P/module"
cat > web02.yaml <<'YAML'
configuration: Webserver
node: web02
resources:
  - {type: File, name: Startseite, props: {DestinationPath: /inetpub/index.html, Contents: "Willkommen\n", Ensure: Present}}
  - {type: Service, name: Web, props: {Name: W3SVC, State: Running, StartupType: Automatic}, dependsOn: [File/Startseite]}
  - {type: Setting, name: Port, props: {Key: http_port, Value: "80"}}
  - {type: Notiz, name: Betrieb, props: {Titel: betrieb, Text: "Betreuer: Team Betrieb\n"}}
YAML
dsc compile web02.yaml bereit
step "2. Bereitstellung (Pull-Verzeichnis) und LCM des Knotens"
mkdir -p "$W/pull"; cp bereit/web02.json bereit/web02.json.checksum "$W/pull/"
dsc lcm-set web02 RefreshMode=Pull "PullDir=$W/pull" ConfigurationMode=ApplyAndAutoCorrect
dsc refresh web02
step "3. Drift: Datei gelöscht, Notiz geändert"
rm "$DSC_ROOT/knoten/web02/inetpub/index.html"
echo "gehört mir" > "$DSC_ROOT/knoten/web02/notizen/betrieb.txt"
dsc test bereit/web02.json
echo "Rückgabecode: $?"
step "4. Der nächste Konsistenzlauf korrigiert"
dsc refresh web02
step "5. Abnahmeliste (automatisch)"
ok() { if eval "$2"; then echo "ok   $1"; else echo "FEHLT $1"; fi; }
ok "Konfiguration kompiliert mit Prüfsumme" "[ -s bereit/web02.json.checksum ]"
ok "Sollzustand erreicht (test)" "python3 '$HERE/dscsim.py' test bereit/web02.json >/dev/null"
ok "Startseite vorhanden" "[ -f \"\$DSC_ROOT/knoten/web02/inetpub/index.html\" ]"
ok "Notiz wiederhergestellt" "grep -q 'Team Betrieb' \"\$DSC_ROOT/knoten/web02/notizen/betrieb.txt\""
ok "LCM im Pull-Modus mit AutoCorrect" "python3 '$HERE/dscsim.py' lcm-get web02 | grep -q 'RefreshMode = Pull' && python3 '$HERE/dscsim.py' lcm-get web02 | grep -q 'ApplyAndAutoCorrect'"
