#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe (P22). Terraform/OpenTofu laufen hier NICHT (Installation im Container nicht möglich).
# Echt: das Einlesen der HCL-Dateien (python-hcl2), Dateien schreiben, Python. MODELL: Plan, Apply, State, Abhängigkeiten,
# Import, Drift (tfsim.py) - kein echtes Terraform, nur der Ressourcentyp local_file.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; W=/tmp/p22; P=$W/proj
step() { echo; echo "## $*"; }
cmd() { echo "\$ $*"; "$@" 2>&1; return $?; }
tf() { echo "\$ tf $*"; python3 "$HERE/tfsim.py" "$@" 2>&1; return ${PIPESTATUS[0]}; }
lab_down() { rm -rf "$W"; }
lab_up() { lab_down; mkdir -p "$P"; }
trap 'lab_down >/dev/null 2>&1' EXIT
