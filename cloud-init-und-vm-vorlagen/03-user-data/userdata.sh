#!/usr/bin/env bash
# Modul 3: user-data in der Praxis (Benutzer, Schlüssel, Pakete, Dateien, Befehle). Echt: cloud-init schema.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Eine vollständige user-data-Datei"
cat > user-data <<'YAML'
#cloud-config
hostname: web01
timezone: Europe/Berlin
ssh_pwauth: false
users:
  - name: admin
    groups: [sudo]
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    lock_passwd: true
    ssh_authorized_keys:
      - ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIUebungsSchluesselNurFuerDieUebung admin@lab
package_update: true
packages:
  - nginx
  - curl
write_files:
  - path: /etc/motd
    permissions: "0644"
    content: |
      Server web01 (Übung)
runcmd:
  - [ systemctl, enable, --now, nginx ]
final_message: "web01 ist bereit"
YAML
cat user-data
step "2. Schema prüfen"
cmd cloud-init schema -c user-data
step "3. Welche Schlüssel enthält die Datei? (Python liest das YAML)"
python3 -c "import yaml;d=yaml.safe_load(open('user-data'));print(sorted(d))"
step "4. Typische Fehler: Dateirechte als Zahl, runcmd als Text, Benutzerliste als Text"
cat > fehler.yaml <<'YAML'
#cloud-config
write_files:
  - path: /etc/x
    permissions: 644
runcmd: ls
users:
  - name: admin
    sudoo: ALL
YAML
cloud-init schema -c fehler.yaml --annotate 2>&1 | sed '/^$/d'
step "5. Hinweise zur Sicherheit (Fachwissen)"
cat <<'TXT'
- Keine Kennwörter und keine privaten Schlüssel in user-data: die Daten sind auf dem Zielsystem lesbar und können im Image oder
  in Protokollen verbleiben.
- Öffentliche Schlüssel (ssh_authorized_keys) sind unkritisch; der Schlüssel im Beispiel ist erfunden.
- "ssh_pwauth: false" und "lock_passwd: true" verhindern Anmeldung per Kennwort.
TXT
