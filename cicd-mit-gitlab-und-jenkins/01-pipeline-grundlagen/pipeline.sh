#!/usr/bin/env bash
# Modul 1: Eine Pipeline besteht aus Stufen mit Rückgabecodes. Kleine Pipeline in Bash: Abbruch bei Fehler, Protokoll je Stufe.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Stufen als Funktionen mit Rückgabecode"
stufe_lint()  { echo "lint: 3 Dateien geprüft"; return 0; }
stufe_test()  { echo "test: 5 Tests, 0 Fehler"; return 0; }
stufe_build() { echo "build: Paket beispiel-1.0.tar erzeugt"; return 0; }
stufe_deploy(){ echo "deploy: nach Test-Umgebung kopiert"; return 0; }
lauf() {  # lauf STUFE...  : bricht bei der ersten fehlgeschlagenen Stufe ab
  local n=0 s
  for s in "$@"; do n=$((n+1)); printf '[%d] %-6s ' $n "$s"; out=$("stufe_$s" 2>&1); rc=$?
    if [ $rc -eq 0 ]; then echo "OK      $out"; else echo "FEHLER  $out (Code $rc)"; echo "Abbruch: Folgestufen werden nicht ausgeführt."; return $rc; fi
  done; echo "Pipeline erfolgreich"; }
lauf lint test build deploy
step "2. Eine Stufe schlägt fehl: die Folgestufen entfallen"
stufe_test() { echo "test: 5 Tests, 1 Fehler"; return 1; }
lauf lint test build deploy; echo "Rückgabecode der Pipeline: $?"
step "3. Fehler zulassen (allow_failure) für eine unkritische Stufe"
stufe_lint() { echo "lint: 2 Warnungen"; return 3; }
stufe_test() { echo "test: 5 Tests, 0 Fehler"; return 0; }
lauf_tol() { for s in "$@"; do out=$("stufe_$s" 2>&1); rc=$?; if [ $rc -ne 0 ] && [ "$s" = lint ]; then echo "$s: Warnung ignoriert (Code $rc)"; elif [ $rc -ne 0 ]; then echo "$s: FEHLER"; return $rc; else echo "$s: OK"; fi; done; echo "Pipeline erfolgreich (mit Warnung)"; }
lauf_tol lint test build deploy
step "4. Protokoll je Stufe in eine Datei schreiben"
mkdir -p "$W/log"; for s in lint test; do "stufe_$s" > "$W/log/$s.txt" 2>&1; done; ls "$W/log"; cat "$W/log/test.txt"
