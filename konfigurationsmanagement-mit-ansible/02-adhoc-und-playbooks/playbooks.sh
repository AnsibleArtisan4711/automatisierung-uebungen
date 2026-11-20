#!/usr/bin/env bash
# Modul 2: Ad-hoc-Befehle und Playbooks (alle Hosts: Verbindungsart local, Dateien unter /tmp/p21/ziel/<Host>).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Ad-hoc: ein Modul, ein Auftrag (copy legt eine Datei auf jedem Webserver an)"
ansible web -m ansible.builtin.copy -a "dest=$Z/{{ inventory_hostname }}/hallo.txt content='Hallo von {{ inventory_hostname }}\n' mode=0644" 2>&1 | grep -E 'CHANGED|SUCCESS' | awk '{print "  " $1, $2, $3}'
for h in web01 web02; do echo "$h: $(cat $Z/$h/hallo.txt)"; done
step "2. Ad-hoc: command liest nur, ändert nichts (immer CHANGED, außer mit changed_when)"
ansible db01 -m ansible.builtin.command -a "ls $Z" 2>&1 | grep -E 'CHANGED|SUCCESS|^web|^db' | sed 's/^/  /'
step "3. Ein Playbook (YAML): eine Play, ein Zielgruppe, mehrere Aufgaben (tasks)"
cat > basis.yml <<'EOF'
---
- name: Basisstruktur auf den Servern
  hosts: alle_server
  gather_facts: false
  tasks:
    - name: Verzeichnisse anlegen
      ansible.builtin.file:
        path: "{{ ziel_wurzel }}/{{ inventory_hostname }}/{{ item }}"
        state: directory
        mode: "0755"
      loop: [etc, var, log]

    - name: Kennzeichnung schreiben
      ansible.builtin.copy:
        dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/etc/rolle.txt"
        content: "Rolle: {{ group_names | join(',') }}\n"
        mode: "0644"
EOF
cat basis.yml
step "4. Syntaxprüfung und Aufgabenliste (ohne etwas zu ändern)"
cmd ansible-playbook basis.yml --syntax-check
ansible-playbook basis.yml --list-tasks 2>&1 | grep -E 'play #|^ +[A-Z]' | sed -E 's/^ +/  /; s/\tTAGS: \[\]//'
step "5. Trockenlauf (--check): zeigt, was geändert würde, und ändert nichts"
ansible-playbook basis.yml --check 2>&1 | grep -E '^(PLAY|TASK)|^(ok|changed)|^(web|db)0' | sed -E 's/ \*+$//' | head -40
echo "Nach dem Trockenlauf existiert $Z/web01/etc: $([ -d $Z/web01/etc ] && echo ja || echo nein)"
step "6. Echter Lauf, dann derselbe Lauf noch einmal (Idempotenz)"
for i in 1 2; do echo "Lauf $i:"; ansible-playbook basis.yml 2>&1 | grep -A5 'PLAY RECAP' | sed 's/  */ /g'; done
step "7. Ergebnis auf dem Ziel"
for h in web01 db01; do echo "$h: $(ls $Z/$h | tr '\n' ' ')| $(cat $Z/$h/etc/rolle.txt)"; done
step "8. Fehler: eine Aufgabe schlägt fehl, der Lauf stoppt für diesen Host"
cat > fehler.yml <<'EOF'
---
- hosts: db01
  gather_facts: false
  tasks:
    - ansible.builtin.command: ls /gibt/es/nicht
    - ansible.builtin.debug: msg="wird nicht erreicht"
EOF
ansible-playbook fehler.yml 2>&1 | grep -E 'fatal|PLAY RECAP|^db01' | sed -E 's/(fatal: \[db01\]: FAILED!).*/\1 ... "rc": 2/; s/ \*+$//; s/  +/ /g'
ansible-playbook fehler.yml >/dev/null 2>&1; echo "Rückgabecode des Playbooks: $?"
