#!/usr/bin/env bash
# Modul 8: Betrieb und Abschlussprojekt. Vier Läufe einer vollständigen Pipeline (Modell-Läufer), Verlauf, Kennzahlen und Fehleranalyse.
. "$(dirname "$0")/../lab.sh"
lab_up; R="$(dirname "$0")/../runner.py"; P="$W/projekt"; mkdir -p "$P"; export PYTHONDONTWRITEBYTECODE=1
cat > "$P/rechnen.py" <<'PY'
def summe(a, b): return a + b
PY
cat > "$P/test_rechnen.py" <<'PY'
import os, unittest
from rechnen import summe
class T(unittest.TestCase):
    def test_summe(self): self.assertEqual(summe(2, 3), 5 if not os.environ.get('FEHLER') else 6)
unittest.main()
PY
cat > "$P/ci.yml" <<'Y'
stages: [lint, test, build, deploy]
lint:
  stage: lint
  script: [python3 -c "import ast; ast.parse(open('rechnen.py').read())"]
test:
  stage: test
  script: [python3 test_rechnen.py]
paket:
  stage: build
  script: [tar czf paket.tgz rechnen.py]
  artifacts: {paths: [paket.tgz]}
ausliefern:
  stage: deploy
  script: [tar tzf paket.tgz, echo ausgeliefert]
Y
H="$W/verlauf.csv"; echo "lauf,ergebnis,fehlerhafte_stufe" > "$H"
run() { local n=$1; shift; out=$(env "$@" python3 "$R" "$P/ci.yml" "$W/arbeit$n" 2>&1); rc=$?
  st=$(echo "$out" | grep ' FEHLER' | sed -E 's/^ *\[([a-z]+)\].*/\1/' | head -1); echo "$n,$([ $rc = 0 ] && echo ok || echo fehler),${st:--}" >> "$H"; }
step "1. Vier Läufe: 1 ok, 2 mit Testfehler, 3 ok, 4 ok"
run 1 A=1; run 2 FEHLER=1; run 3 A=1; run 4 A=1
cat "$H"
step "2. Kennzahlen aus dem Verlauf"
python3 - "$H" <<'PY'
import csv, sys
z = list(csv.DictReader(open(sys.argv[1])))
ok = sum(1 for r in z if r['ergebnis'] == 'ok')
print('Läufe: %d, erfolgreich: %d (%.0f %%)' % (len(z), ok, 100 * ok / len(z)))
erst = next(i for i, r in enumerate(z) if r['ergebnis'] == 'fehler'); beh = next(i for i, r in enumerate(z) if i > erst and r['ergebnis'] == 'ok')
print('Erster Fehler in Lauf %s, behoben in Lauf %s (Abstand: %d)' % (z[erst]['lauf'], z[beh]['lauf'], beh - erst))
print('Fehler je Stufe:', {s: sum(1 for r in z if r['fehlerhafte_stufe'] == s) for s in set(r['fehlerhafte_stufe'] for r in z if r['fehlerhafte_stufe'] != '-')})
PY
step "3. Fehleranalyse von Lauf 2: nur die fehlerhafte Stufe und die Folgestufen"
env FEHLER=1 python3 "$R" "$P/ci.yml" "$W/arbeit9" | grep -E '^\s+\[|Ergebnis'
step "4. Abschlussprojekt: Aufgabenliste"
cat <<'T'
1 Eigenes Beispielprojekt mit mindestens drei Tests anlegen
2 Pipeline mit Stufen lint, test, build, deploy beschreiben (ci.yml)
3 Server-Hook einrichten, der die Pipeline nach dem Push startet (Modul 2)
4 Release-Ordner mit Rollback verwenden (Modul 7)
5 Verlauf und Kennzahlen auswerten
6 Kurzbericht: Was lief, was nicht, was wurde nicht geprüft
T
