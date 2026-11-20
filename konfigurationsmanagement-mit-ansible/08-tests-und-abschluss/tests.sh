#!/usr/bin/env bash
# Modul 8: Tests, Fehlersuche und Abschlussprojekt (alle Hosts: Verbindungsart local). ansible-lint wurde NICHT ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"; mkdir -p templates
step "1. Das Abschlussprojekt: Webserver-Konfiguration für Gruppe web (Vorlage, Handler, Prüfung)"
cat > templates/app.conf.j2 <<'EOF'
listen={{ app_port }}
name={{ inventory_hostname }}
EOF
cat > projekt.yml <<'EOF'
---
- name: Anwendung konfigurieren
  hosts: web
  gather_facts: false
  vars:
    app_port: 8080
  tasks:
    - name: Konfiguration
      ansible.builtin.template:
        src: app.conf.j2
        dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/app.conf"
        mode: "0640"
      notify: Anwendung neu laden

    - name: Vorab-Prüfung der erzeugten Datei
      ansible.builtin.command: grep -q '^listen=[0-9]' "{{ ziel_wurzel }}/{{ inventory_hostname }}/app.conf"
      changed_when: false

    - name: Port muss im erlaubten Bereich liegen
      ansible.builtin.assert:
        that:
          - app_port | int > 1023
          - app_port | int < 65536
        fail_msg: "Port {{ app_port }} ist nicht erlaubt"
        success_msg: "Port {{ app_port }} ist in Ordnung"

  handlers:
    - name: Anwendung neu laden
      ansible.builtin.copy:
        dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/reload.log"
        content: "neu geladen\n"
EOF
step "2. Test 1: YAML-Stil (yamllint) und Syntax"
yamllint -d "{extends: relaxed, rules: {line-length: {max: 120}}}" projekt.yml && echo "yamllint: keine Meldungen"
cmd ansible-playbook projekt.yml --syntax-check
step "3. Test 2: Trockenlauf, dann echter Lauf, dann Idempotenz-Test (zweiter Lauf muss changed=0 melden)"
ansible-playbook projekt.yml --check 2>&1 | grep -E '^(web|db)0[0-9] +:' | sed 's/  */ /g'
ansible-playbook projekt.yml 2>&1 | grep -E '^(web|db)0[0-9] +:|msg' | sed -E 's/  */ /g; s/^ "msg": //'
ansible-playbook projekt.yml > $W/zweiter.txt 2>&1
grep -E '^(web|db)0[0-9] +:' $W/zweiter.txt | sed 's/  */ /g'
if grep -E '^(web|db)0[0-9] +:' $W/zweiter.txt | grep -qv 'changed=0'; then echo "TEST FEHLGESCHLAGEN: nicht idempotent"; else echo "TEST BESTANDEN: idempotent"; fi
step "4. Fehlersuche: absichtlicher Fehler (Port zu klein) und Ausgabe mit -e"
ansible-playbook projekt.yml -e app_port=80 --limit web01 2>&1 | grep -E 'fatal|FAILED|fail_msg|msg|^web01' | sed -E 's/  +/ /g; s/(fatal: \[web01\]: FAILED!).*/\1/' | head -4
step "5. Fehlersuche: Variablen und Fakten ansehen (debug, setup)"
ansible web01 -m ansible.builtin.debug -a "var=hostvars['web01'].ziel_wurzel" 2>&1 | grep ziel_wurzel | sed 's/^ *//; s/"//g'
ansible web01 -m ansible.builtin.setup -a "filter=ansible_os_family" 2>&1 | grep -E 'os_family' | sed 's/^ *//; s/"//g; s/,$//'
step "6. block / rescue / always: Fehler abfangen"
cat > rescue.yml <<'EOF'
---
- hosts: web01
  gather_facts: false
  tasks:
    - block:
        - ansible.builtin.command: ls /gibt/es/nicht
      rescue:
        - ansible.builtin.debug: msg="Fehler abgefangen, es geht weiter"
      always:
        - ansible.builtin.debug: msg="läuft immer"
EOF
ansible-playbook rescue.yml 2>&1 | grep -E '^fatal|"msg"|^web01 +:' | sed -E 's/(fatal: \[web01\]: FAILED!).*/\1 (wird abgefangen, "ignoriert")/; s/  +/ /g; s/^ "msg": //'
step "7. Ab einer Aufgabe starten (--start-at-task)"
ansible-playbook projekt.yml --start-at-task "Port muss im erlaubten Bereich liegen" 2>&1 | grep -E '^TASK' | sed -E 's/ \*+$//'
step "8. Abnahmeliste des Abschlussprojekts (automatisch)"
for h in web01 web02; do
  [ "$(stat -c %a $Z/$h/app.conf)" = 640 ] && echo "ok   $h app.conf Rechte 640" || echo "FEHLT $h app.conf Rechte"
  grep -q "name=$h" $Z/$h/app.conf && echo "ok   $h Inhalt" || echo "FEHLT $h Inhalt"
done
[ ! -e $Z/db01/app.conf ] && echo "ok   db01 unberührt (nicht in Gruppe web)"
