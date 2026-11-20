#!/usr/bin/env bash
# Modul 6: Abweichungen (Drift) prüfen und korrigieren; ApplyOnly, ApplyAndMonitor, ApplyAndAutoCorrect. Modell (dscsim.py).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
web01_yaml
dsc compile web01.yaml out >/dev/null
dsc set out/web01.json >/dev/null
step "1. Ausgangslage: alles im Sollzustand"
dsc test out/web01.json
step "2. Drift herbeiführen: Datei von Hand ändern, Dienst anhalten, Einstellung ändern"
echo "Von Hand geändert" > "$DSC_ROOT/knoten/web01/inetpub/index.html"
python3 - <<'PY'
import json, os
r = os.environ['DSC_ROOT'] + '/knoten/web01/'
d = json.load(open(r + 'dienste.json')); d['W3SVC']['State'] = 'Stopped'; json.dump(d, open(r + 'dienste.json', 'w'))
e = json.load(open(r + 'einstellungen.json')); e['http_port'] = '8080'; json.dump(e, open(r + 'einstellungen.json', 'w'))
PY
step "3. Test zeigt alle Abweichungen und liefert Rückgabecode 1"
dsc test out/web01.json
echo "Rückgabecode: $?"
step "4. Ein Knoten im Modus ApplyOnly ändert nach dem ersten Anwenden nichts mehr"
dsc lcm-set web01 ConfigurationMode=ApplyOnly
dsc refresh web01
step "5. ApplyAndMonitor meldet nur"
dsc lcm-set web01 ConfigurationMode=ApplyAndMonitor
dsc refresh web01
cat "$DSC_ROOT/knoten/web01/inetpub/index.html"
step "6. ApplyAndAutoCorrect stellt den Sollzustand wieder her"
dsc lcm-set web01 ConfigurationMode=ApplyAndAutoCorrect
dsc refresh web01
cat "$DSC_ROOT/knoten/web01/inetpub/index.html"
step "7. Danach wieder im Sollzustand"
dsc test out/web01.json
step "8. Wichtig (Fachwissen): AutoCorrect heilt nur, was beschrieben ist; wer den Sollzustand ändern will, ändert die Konfiguration, nicht den Knoten"
cat <<'TXT'
Abweichungen sind nicht automatisch Fehler: ein Notfalleingriff kann berechtigt sein. Darum wird entschieden, welche Knoten nur melden
(Monitor) und welche automatisch korrigieren. Im echten DSC 1.1 legt das der LCM fest; hier nur als Modell gezeigt.
TXT
