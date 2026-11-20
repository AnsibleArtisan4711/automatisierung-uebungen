#!/usr/bin/env bash
# Modul 4: Vorlagen (Jinja2) und Handler (alle Hosts: Verbindungsart local).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
mkdir -p templates group_vars
cat > group_vars/web.yml <<'EOF'
port: 8080
server_name: "{{ inventory_hostname }}.lab.example"
backends: [10.0.0.11, 10.0.0.12]
EOF
cat > templates/web.conf.j2 <<'EOF'
# Verwaltet von Ansible, nicht von Hand ändern
server {
    listen {{ port }};
    server_name {{ server_name }};
{% for b in backends %}
    upstream_{{ loop.index }} {{ b }};
{% endfor %}
{% if port != 80 %}
    # nicht der Standardport
{% endif %}
}
EOF
step "1. Die Vorlage (Jinja2) und die Variablen"
cat templates/web.conf.j2; cat group_vars/web.yml
step "2. Playbook mit template-Modul und Handler (läuft nur, wenn sich die Datei ändert)"
cat > web.yml <<'EOF'
---
- hosts: web
  gather_facts: false
  tasks:
    - name: Konfiguration aus Vorlage
      ansible.builtin.template:
        src: web.conf.j2
        dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/web.conf"
        mode: "0644"
      notify: Dienst neu laden

  handlers:
    - name: Dienst neu laden
      ansible.builtin.copy:
        dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/reload.log"
        content: "neu geladen\n"
EOF
cat web.yml
step "3. Erster Lauf: Datei neu, Handler läuft"
ansible-playbook web.yml 2>&1 | grep -E '^(TASK|RUNNING HANDLER)|^(changed|ok)|^(web|db)0[0-9] +:' | sed -E 's/ \*+$//; s/  +/ /g'
step "4. Das erzeugte Ergebnis (web01)"
cat $Z/web01/web.conf
step "5. Zweiter Lauf ohne Änderung: Handler läuft nicht"
rm -f $Z/web01/reload.log $Z/web02/reload.log
ansible-playbook web.yml 2>&1 | grep -E '^(RUNNING HANDLER)|^(web|db)0[0-9] +:' | sed -E 's/ \*+$//; s/  +/ /g'
echo "reload.log vorhanden: $([ -f $Z/web01/reload.log ] && echo ja || echo nein)"
step "6. Nach Änderung der Variablen läuft der Handler wieder (nur Host web02 mit eigenem Port)"
echo 'port: 9090' > host_vars_web02.tmp; mkdir -p host_vars; mv host_vars_web02.tmp host_vars/web02.yml
ansible-playbook web.yml 2>&1 | grep -E '^(RUNNING HANDLER|changed:|ok:)|^(web|db)0[0-9] +:' | sed -E 's/ \*+$//; s/  +/ /g'
grep listen $Z/web02/web.conf
step "7. Vorschau mit Unterschied: --check --diff zeigt nur die Zeilenänderung"
sed -i 's/9090/9191/' host_vars/web02.yml
ansible-playbook web.yml --check --diff --limit web02 2>&1 | grep -E '^[-+][^-+]|^(web|db)0[0-9] +:' | sed -E 's/  +/ /g'
step "8. Handler sofort ausführen und Reihenfolge (meta: flush_handlers)"
cat > flush.yml <<'EOF'
---
- hosts: web01
  gather_facts: false
  tasks:
    - ansible.builtin.copy: {dest: "{{ ziel_wurzel }}/web01/a.txt", content: "a\n"}
      notify: melden
    - ansible.builtin.meta: flush_handlers
    - ansible.builtin.debug: msg="nach dem Handler"
  handlers:
    - name: melden
      ansible.builtin.debug: msg="Handler gelaufen"
EOF
ansible-playbook flush.yml 2>&1 | grep -E '^(TASK|RUNNING HANDLER)|msg' | sed -E 's/ \*+$//; s/^ +"msg": /  msg=/'
