#!/usr/bin/env bash
# Modul 2: cloud-init Grundlagen (user-data, Kopfzeile, Schema, mehrteilige Daten, Jinja). Echt: cloud-init 26.2 (schema, devel).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Eine kleine user-data-Datei (#cloud-config) und die Schemaprüfung"
cat > user-data <<'YAML'
#cloud-config
hostname: web01
packages:
  - nginx
YAML
cat user-data
cmd cloud-init schema -c user-data
step "2. Fehlerhafte Datei: Tippfehler und falscher Typ, mit Anmerkungen (--annotate)"
printf '#cloud-config\nhostnam: web01\npackages: nginx\n' > falsch.yaml
cloud-init schema -c falsch.yaml --annotate 2>&1 | sed '/^$/d'
step "3. Ohne die erste Zeile wird die Datei nicht als Konfiguration erkannt"
printf 'hostname: web01\n' > ohne-kopf.yaml
cloud-init schema -c ohne-kopf.yaml 2>&1 | sed -n '1,2p'
step "4. Mehrteilige Daten (MIME): Konfiguration und Skript zusammen"
printf '#!/bin/sh\necho hallo\n' > start.sh
cloud-init devel make-mime -a user-data:cloud-config -a start.sh:x-shellscript | grep -E '^Content-Type' | sed -E 's/boundary="[^"]+"/boundary="<ZUFALL>"/'
step "5. Vorlagen mit Jinja ('## template: jinja') und Instanzdaten"
printf '## template: jinja\n#cloud-config\nhostname: web-{{ v1.region }}\n' > jinja.yaml
echo '{"v1": {"region": "lab"}}' > instanz.json
cmd cloud-init devel render -i instanz.json jinja.yaml
step "6. Ablauf in Stufen (Fachwissen, hier nicht ausgeführt)"
cat <<'TXT'
cloud-init läuft beim Start in Stufen (u. a. früh vor dem Netz, nach dem Netz, Konfiguration, Abschluss). Welche Module
laufen, steht in /etc/cloud/cloud.cfg; "pro Instanz" läuft ein Modul nur beim ersten Start einer neuen instance-id.
Dieses Verhalten wurde hier nicht in einer VM geprüft.
TXT
