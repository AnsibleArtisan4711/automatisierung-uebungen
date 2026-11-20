#!/usr/bin/env bash
# Modul 5: Rollen (alle Hosts: Verbindungsart local).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Rollengerüst anlegen (ansible-galaxy role init, ohne Netzwerk)"
mkdir -p roles
ansible-galaxy role init roles/webserver 2>&1 | sed 's#/tmp/p21/proj/##'
(cd roles && find webserver -type f | sort | sed 's/^/  /')
step "2. Rolle füllen: defaults (niedrigster Vorrang), tasks, templates, handlers, meta"
cat > roles/webserver/defaults/main.yml <<'EOF'
---
web_port: 80
web_name: "{{ inventory_hostname }}"
web_seiten: [index]
EOF
cat > roles/webserver/tasks/main.yml <<'EOF'
---
- name: Wurzelverzeichnis
  ansible.builtin.file:
    path: "{{ ziel_wurzel }}/{{ inventory_hostname }}/www"
    state: directory
    mode: "0755"
  tags: [verzeichnis]

- name: Seiten aus Vorlage
  ansible.builtin.template:
    src: seite.html.j2
    dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/www/{{ item }}.html"
    mode: "0644"
  loop: "{{ web_seiten }}"
  notify: Webserver neu laden
  tags: [inhalt]
EOF
cat > roles/webserver/templates/seite.html.j2 <<'EOF'
<h1>{{ web_name }}: {{ item }}</h1><p>Port {{ web_port }}</p>
EOF
cat > roles/webserver/handlers/main.yml <<'EOF'
---
- name: Webserver neu laden
  ansible.builtin.copy:
    dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/reload.log"
    content: "neu geladen\n"
EOF
cat > roles/webserver/meta/main.yml <<'EOF'
---
dependencies:
  - role: basis
galaxy_info:
  author: Uebung
  description: Beispielrolle
  license: MIT
  min_ansible_version: "2.14"
EOF
mkdir -p roles/basis/tasks
cat > roles/basis/tasks/main.yml <<'EOF'
---
- name: Basisdatei (Abhängigkeit der Rolle webserver)
  ansible.builtin.copy:
    dest: "{{ ziel_wurzel }}/{{ inventory_hostname }}/basis.txt"
    content: "basis fertig\n"
EOF
find roles -type f -name '*.yml' -o -type f -name '*.j2' | sort | sed 's/^/  /'
step "3. Playbook, das die Rolle einsetzt (Rollenvariablen überschreiben die defaults)"
cat > site.yml <<'EOF'
---
- hosts: web
  gather_facts: false
  roles:
    - role: webserver
      vars:
        web_port: 8080
        web_seiten: [index, kontakt]
EOF
cat site.yml
ansible-playbook site.yml 2>&1 | grep -E '^(TASK|RUNNING HANDLER)|^(web|db)0[0-9] +:' | sed -E 's/ \*+$//; s/  +/ /g'
step "4. Ergebnis (web01) und Abhängigkeit"
ls $Z/web01 $Z/web01/www | sed 's/^/  /'
cat $Z/web01/www/kontakt.html
step "5. Nur Teile ausführen: Tags"
ansible-playbook site.yml --list-tags 2>&1 | grep TASK | sed 's/^ *//'
rm -rf $Z/web01/www
ansible-playbook site.yml --tags verzeichnis --limit web01 2>&1 | grep -E '^TASK|^web01 +:' | sed -E 's/ \*+$//; s/  +/ /g'
echo "Seiten nach --tags verzeichnis: $(ls $Z/web01/www | wc -l)"
ansible-playbook site.yml --skip-tags verzeichnis --limit web01 2>&1 | grep -E '^TASK|^web01 +:' | sed -E 's/ \*+$//; s/  +/ /g'
echo "Seiten nach --skip-tags verzeichnis: $(ls $Z/web01/www | wc -l)"
step "6. Fehlerbild: Rolle nicht gefunden"
cat > falsch.yml <<'EOF'
---
- hosts: web01
  gather_facts: false
  roles: [gibt_es_nicht]
EOF
ansible-playbook falsch.yml 2>&1 | grep -E 'ERROR' | sed -E 's/ was not found in:.*/ was not found in: <Suchpfade>/' | head -2
