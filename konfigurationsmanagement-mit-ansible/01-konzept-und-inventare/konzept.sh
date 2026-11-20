#!/usr/bin/env bash
# Modul 1: Konzept (agentenlos, idempotent) und Inventare. Verbindungsart "local": alle Hosts sind dieser Rechner.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Version und Konfigurationsdatei"
ansible --version | sed -n '1p;2p' | sed -E 's/\[core [0-9.]+\]/[core VERSION]/'
step "2. Das Inventar (INI-Format) und die Gruppen"
cat inventar.ini
cmd ansible-inventory --graph
step "3. Die Variablen eines Hosts (Gruppenvariable wird vererbt)"
ansible-inventory --host web01 | python3 -c "import sys,json; d=json.load(sys.stdin); print({k:d[k] for k in sorted(d)})"
step "4. Hosts nach Muster auswählen (--list-hosts)"
for m in all web 'web:db' 'all:!db' 'web01'; do echo "Muster '$m':"; ansible "$m" --list-hosts 2>&1 | tail -n +2 | sed 's/^ */  /'; done
step "5. Idempotenz: gleicher Auftrag zweimal (CHANGED beim ersten, SUCCESS ohne Änderung beim zweiten Mal)"
for i in 1 2; do echo "Lauf $i:"; ansible web01 -m ansible.builtin.file -a "path=$Z/web01/daten state=directory mode=0750" 2>&1 | grep -E 'CHANGED|SUCCESS' | awk '{print "  " $1, $2, $3}'; done
echo "Verzeichnis: $(stat -c '%a %n' $Z/web01/daten)"
step "6. Agentenlos: Ansible öffnet eine Verbindung, überträgt das Modul, führt es aus und räumt auf (Auszug aus -vvv)"
ansible web01 -m ansible.builtin.ping -vvv 2>&1 | grep -E 'ESTABLISH|Using module file' | sed -E 's#USER: .*#USER: <Benutzer>#; s#.*/ansible/modules/#Using module file .../ansible/modules/#'
