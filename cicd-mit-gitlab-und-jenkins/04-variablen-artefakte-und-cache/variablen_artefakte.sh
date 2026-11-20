#!/usr/bin/env bash
# Modul 4: Variablen, Artefakte und Cache im Modell-Läufer (runner.py, KEIN GitLab). Erfundene Beispielwerte.
. "$(dirname "$0")/../lab.sh"
lab_up; R="$(dirname "$0")/../runner.py"; P="$W/projekt"; mkdir -p "$P"
echo "paketliste-v1" > "$P/lock.txt"
cat > "$P/ci.yml" <<'Y'
stages: [build, test]
variables:
  UMGEBUNG: test
  VERSION: "1.0"
bauen:
  stage: build
  script:
    - echo "baue Version $VERSION fuer $UMGEBUNG"
    - test -d abhaengigkeiten && echo "aus Cache wiederhergestellt" || (mkdir -p abhaengigkeiten && echo x > abhaengigkeiten/paket && echo "neu angelegt")
    - mkdir -p dist && echo "Version $VERSION" > dist/paket.txt
  artifacts:
    paths: [dist]
  cache:
    key:
      files: [lock.txt]
    paths: [abhaengigkeiten]
pruefen:
  stage: test
  variables:
    UMGEBUNG: abnahme
  script:
    - echo "Job $CI_JOB_NAME in Stufe $CI_JOB_STAGE, Umgebung $UMGEBUNG"
    - cat dist/paket.txt
Y
step "1. Erster Lauf: Variablen werden eingesetzt, Artefakt wandert von Job bauen zu Job pruefen, Cache fehlt"
python3 "$R" "$P/ci.yml" "$W/lauf1"
step "2. Zweiter Lauf mit unveränderter Sperrdatei: der Cache trifft, die Abhängigkeiten werden nicht neu angelegt"
python3 "$R" "$P/ci.yml" "$W/lauf1" | grep -E 'Cache|aus Cache|neu angelegt'
step "3. Cache-Inhalt nach dem ersten Lauf (je Schlüssel ein Ordner)"
echo "Anzahl Cache-Einträge: $(ls "$W/lauf1/cache" | wc -l)"
step "4. Die Sperrdatei ändert sich: neuer Schlüssel, Cache fehlt, es entsteht ein zweiter Eintrag"
echo "paketliste-v2" > "$P/lock.txt"
python3 "$R" "$P/ci.yml" "$W/lauf1" | grep -E 'Cache|aus Cache|neu angelegt'
echo "Anzahl Cache-Einträge: $(ls "$W/lauf1/cache" | wc -l)"
step "5. Artefakt und Cache sind verschieden"
echo "Artefakt: Ergebnis des Jobs, wird an spätere Jobs weitergegeben (Paket)."
echo "Cache: Zwischenspeicher zur Beschleunigung (Abhängigkeiten); darf fehlen, ohne dass das Ergebnis falsch wird."
