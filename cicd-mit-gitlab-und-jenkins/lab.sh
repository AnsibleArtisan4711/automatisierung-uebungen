#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe (P65). Alle Dateien liegen unter /tmp/p65; es wird nichts außerhalb verändert. Alle Daten sind erfunden.
W=/tmp/p65
step() { echo; echo "## $*"; }
cmd() { echo "\$ $*"; "$@" 2>&1; return $?; }
lab_up() { lab_down >/dev/null 2>&1; mkdir -p "$W"; export GIT_CONFIG_GLOBAL="$W/gitconfig"; git config --global user.name "Beispiel Person"; git config --global user.email "person@example.org"; git config --global init.defaultBranch main; git config --global advice.detachedHead false; }
lab_down() { rm -rf "$W"; }
trap 'lab_down >/dev/null 2>&1' EXIT
