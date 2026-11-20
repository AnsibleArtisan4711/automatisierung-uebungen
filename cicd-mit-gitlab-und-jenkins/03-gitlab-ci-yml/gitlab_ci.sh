#!/usr/bin/env bash
# Modul 3: .gitlab-ci.yml verstehen. Ein eigener kleiner Läufer (runner.py, Modell, KEIN GitLab) führt Stufen und Jobs aus.
. "$(dirname "$0")/../lab.sh"
lab_up; R="$(dirname "$0")/../runner.py"; P="$W/projekt"; mkdir -p "$P"
cat > "$P/.gitlab-ci.yml" <<'Y'
stages: [lint, test, build]
lint-job:
  stage: lint
  script:
    - echo "pruefe Dateien"
    - test -f README.md
test-job:
  stage: test
  script:
    - echo "fuehre Tests aus"
    - python3 -c "assert 1 + 1 == 2"
bauen:
  stage: build
  script:
    - echo "baue Paket"
    - echo "Paket" > paket.txt
Y
echo "# Beispiel" > "$P/README.md"
step "1. Datei prüfen (Syntax und Zuordnung der Stufen)"
python3 "$R" "$P/.gitlab-ci.yml" "$W/lauf1" validate
step "2. Lauf: Stufen laufen nacheinander, Jobs derselben Stufe nebeneinander (hier der Reihe nach)"
python3 "$R" "$P/.gitlab-ci.yml" "$W/lauf1"
step "3. Fehler in der Datei: unbekannte Stufe und fehlendes script"
cat > "$P/kaputt.yml" <<'Y'
stages: [test]
a:
  stage: pruefen
  script: [echo hallo]
b:
  stage: test
Y
python3 "$R" "$P/kaputt.yml" "$W/lauf2"; echo "Rückgabecode: $?"
step "4. Ein Job schlägt fehl: Folgestufe entfällt, Job mit when: always läuft trotzdem"
cat > "$P/fehler.yml" <<'Y'
stages: [test, build, aufraeumen]
test-job:
  stage: test
  script: [exit 1]
bauen:
  stage: build
  script: [echo baue]
aufraeumen:
  stage: aufraeumen
  when: always
  script: [echo raeume auf]
Y
python3 "$R" "$P/fehler.yml" "$W/lauf3"; echo "Rückgabecode: $?"
step "5. Hinweis"
echo "Der Läufer ist ein Lernmodell. Das echte Verhalten von GitLab (Runner, Bilder, Regeln) wurde nicht ausgeführt und nicht gegen die Dokumentation geprüft."
