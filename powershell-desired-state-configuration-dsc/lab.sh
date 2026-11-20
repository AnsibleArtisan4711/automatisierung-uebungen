#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe (P24). PowerShell und DSC laufen hier NICHT (Installation im Container nicht möglich).
# Alles Gezeigte ist ein MODELL in Python (dscsim.py): Konfiguration, Kompilieren, Ressourcen, LCM, Push/Pull, Drift.
# PowerShell-Textbeispiele in den Skripten sind NICHT ausgeführt und in der Syntax NICHT geprüft.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; W=/tmp/p24; P=$W/proj
export DSC_ROOT=$W/wurzel
step() { echo; echo "## $*"; }
cmd() { echo "\$ $*"; "$@" 2>&1; return $?; }
dsc() { echo "\$ dsc $*"; python3 "$HERE/dscsim.py" "$@" 2>&1; return ${PIPESTATUS[0]}; }
lab_down() { rm -rf "$W"; }
lab_up() { lab_down; mkdir -p "$P"; }
web01_yaml() { cat > "${1:-web01.yaml}" <<'YAML'
configuration: Webserver
node: web01
resources:
  - type: Service
    name: Web
    props: {Name: W3SVC, State: Running, StartupType: Automatic}
    dependsOn: [File/Startseite]
  - type: File
    name: Startseite
    props: {DestinationPath: /inetpub/index.html, Contents: "Hallo von web01\n", Ensure: Present}
  - type: Setting
    name: Port
    props: {Key: http_port, Value: "80"}
YAML
}
trap 'lab_down >/dev/null 2>&1' EXIT
