#!/usr/bin/env bash
# Modul 7: Deployment mit Release-Ordnern, Umschalten per Symlink, Gesundheitsprüfung und Rückfall (Rollback). Nur Dateien unter /tmp/p65.
. "$(dirname "$0")/../lab.sh"
lab_up; Z="$W/ziel"; mkdir -p "$Z/releases"
release() {  # release NUMMER INHALT : legt Release an
  mkdir -p "$Z/releases/$1"; echo "$2" > "$Z/releases/$1/version.txt"; }
gesund() { grep -q '^ok' "$Z/current/version.txt"; }   # einfache Gesundheitsprüfung: Datei beginnt mit "ok"
umschalten() { ln -sfn "$Z/releases/$1" "$Z/current.neu" && mv -T "$Z/current.neu" "$Z/current"; }   # atomar umschalten
deploy() {
  local neu="$1" alt; alt=$(readlink "$Z/current" 2>/dev/null | xargs -r basename)
  umschalten "$neu"; echo "umgeschaltet auf $neu (vorher: ${alt:--})"
  if gesund; then echo "Gesundheitsprüfung: ok"; else echo "Gesundheitsprüfung: FEHLER"; if [ -n "$alt" ]; then umschalten "$alt"; echo "Rollback auf $alt"; fi; fi
  echo "aktiv: $(basename "$(readlink "$Z/current")")"; }
step "1. Erstes Release"
release 1 "ok v1"; deploy 1
step "2. Zweites Release, gesund"
release 2 "ok v2"; deploy 2
step "3. Drittes Release ist fehlerhaft: automatischer Rollback"
release 3 "fehler v3"; deploy 3
step "4. Releases bleiben erhalten (Rückfall möglich), aktiv ist 2"
ls "$Z/releases" | tr '\n' ' '; echo; cat "$Z/current/version.txt"
step "5. Aufräumen: nur die letzten zwei Releases behalten (das aktive nie löschen)"
release 4 "ok v4"; deploy 4 >/dev/null
aktiv=$(basename "$(readlink "$Z/current")"); for r in $(ls "$Z/releases" | sort -n | head -n -2); do [ "$r" != "$aktiv" ] && rm -rf "$Z/releases/$r" && echo "entfernt: $r"; done
ls "$Z/releases" | tr '\n' ' '; echo "(aktiv: $aktiv)"
step "6. Geheimnisse in Protokollen maskieren (Muster, siehe Übungsreihe P63)"
echo 'deploy --token=Beispiel-Token-7 --host=test01' | sed -E 's/(token|passwort|password)=[^ ]+/\1=***/'
