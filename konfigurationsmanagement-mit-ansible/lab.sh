#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe (P21). Echt ausgeführt: ansible-core (pip) mit der Verbindungsart "local", d. h. alle
# "Hosts" des Inventars sind dieser Rechner; ihre Dateien liegen getrennt unter /tmp/p21/ziel/<Host>/. Es gibt KEINEN SSH-Zugriff
# auf andere Rechner und KEIN Windows. Windows-Teile (WinRM) sind Text.
W=/tmp/p21; P=$W/proj; Z=$W/ziel
export ANSIBLE_NOCOLOR=1 ANSIBLE_HOME=$W/.ansible ANSIBLE_CONFIG=$P/ansible.cfg ANSIBLE_FORCE_COLOR=0 PYTHONWARNINGS=ignore
step() { echo; echo "## $*"; }
cmd() { echo "\$ $*"; "$@" 2>&1; return $?; }
lab_down() { rm -rf "$W"; }
lab_up() {
  lab_down; mkdir -p "$P" "$Z/web01" "$Z/web02" "$Z/db01"
  cat > "$P/ansible.cfg" <<'EOF'
[defaults]
inventory = inventar.ini
interpreter_python = auto_silent
host_key_checking = False
retry_files_enabled = False
forks = 1
nocows = True
deprecation_warnings = False
localhost_warning = False
EOF
  cat > "$P/inventar.ini" <<'EOF'
[web]
web01 ansible_connection=local
web02 ansible_connection=local

[db]
db01 ansible_connection=local

[alle_server:children]
web
db

[alle_server:vars]
ziel_wurzel=/tmp/p21/ziel
EOF
}
trap 'lab_down >/dev/null 2>&1' EXIT
