#!/usr/bin/env bash
# Modul 3: Variablen, Schleifen und Bedingungen (alle Hosts: Verbindungsart local).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
mkdir -p group_vars host_vars
cat > group_vars/all.yml <<'EOF'
port: 80
umgebung: test
EOF
cat > group_vars/web.yml <<'EOF'
port: 8080
pakete: [nginx, curl]
EOF
cat > host_vars/web02.yml <<'EOF'
port: 8081
EOF
step "1. Variablen aus Gruppen und Hosts (Vorrang: Host vor Gruppe vor all)"
cat group_vars/all.yml group_vars/web.yml host_vars/web02.yml | sed 's/^/  /'
ansible alle_server -m ansible.builtin.debug -a "msg='port={{ port }} umgebung={{ umgebung }}'" 2>&1 | awk '/SUCCESS/{h=$1} /"msg"/{gsub(/.*"msg": "|"$/,""); print "  " h ": " $0}'
step "2. Vorrang an einem Beispiel: -e (extra vars) schlägt alles"
ansible web02 -m ansible.builtin.debug -a "var=port" 2>&1 | grep '"port"' | sed 's/^ *//; s/"//g'
ansible web02 -e port=9999 -m ansible.builtin.debug -a "var=port" 2>&1 | grep '"port"' | sed 's/^ *//; s/"//g'
step "3. Schleifen (loop), Bedingungen (when) und register"
cat > vars.yml <<'EOF'
---
- hosts: alle_server
  gather_facts: false
  vars:
    nutzer: [anna, bernd, carla]
  tasks:
    - name: Eine Datei je Nutzer
      ansible.builtin.copy:
        dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/nutzer_{{ item }}.txt"
        content: "{{ item | upper }}\n"
      loop: "{{ nutzer }}"

    - name: Nur Webserver bekommen die Portdatei
      ansible.builtin.copy:
        dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/port.txt"
        content: "{{ port }}\n"
      when: "'web' in group_names"

    - name: Anzahl der Dateien ermitteln
      ansible.builtin.find:
        paths: "{{ ziel_wurzel }}/{{ inventory_hostname }}"
        patterns: "*.txt"
      register: gefunden

    - name: Ausgabe
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }}: {{ gefunden.matched }} Dateien, port={{ port }}"
EOF
ansible-playbook vars.yml > $W/lauf1.txt 2>&1
grep -E '^skipping' $W/lauf1.txt | sed 's/^/  /'
grep '"msg"' $W/lauf1.txt | sed -E 's/^ +"msg": "/  /; s/"$//'
grep -E '^(web|db)0[0-9] +:' $W/lauf1.txt | sed 's/  */ /g'
for h in web01 db01; do echo "$h: $(ls $Z/$h | tr '\n' ' ')"; done
step "4. Dasselbe noch einmal: Schleifen und Bedingungen sind idempotent"
ansible-playbook vars.yml 2>&1 | grep -E '^(web|db)0[0-9] +:' | sed 's/  */ /g'
step "5. Fakten und Ausdrücke: Operatoren, Filter, default"
cat > ausdruck.yml <<'EOF'
---
- hosts: web01
  gather_facts: false
  vars:
    zahlen: [3, 9, 4]
    leer: ""
  tasks:
    - ansible.builtin.debug:
        msg:
          - "max={{ zahlen | max }} summe={{ zahlen | sum }} sortiert={{ zahlen | sort }}"
          - "undefiniert: {{ gibt_es_nicht | default('Vorgabe') }}"
          - "leer-oder: {{ leer | default('ersatz', true) }}"
          - "port ist groesser 1024: {{ port > 1024 }}"
          - "gruppen: {{ group_names }}"
EOF
ansible-playbook ausdruck.yml 2>&1 | grep -E '^ +"' | sed 's/^ *//; s/,$//; s/^"//; s/"$//' | tail -n +2
step "6. Fehlerbild: undefinierte Variable"
cat > undef.yml <<'EOF'
---
- hosts: web01
  gather_facts: false
  tasks:
    - ansible.builtin.debug: msg="{{ fehlt }}"
EOF
ansible-playbook undef.yml 2>&1 | grep -E 'fatal' | sed -E 's/(fatal: \[web01\]: FAILED!).*"msg": "([^"]*)".*/\1 \2/'
