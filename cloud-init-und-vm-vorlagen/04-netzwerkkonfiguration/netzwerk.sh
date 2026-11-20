#!/usr/bin/env bash
# Modul 4: Netzwerkkonfiguration (network-config Version 2). Echt: cloud-init schema und "devel net-convert" (nach netplan).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Statische Adresse (Netzwerk-Konfiguration, Version 2)"
cat > network-config <<'YAML'
network:
  version: 2
  ethernets:
    eth0:
      addresses: [10.50.0.21/24]
      routes:
        - to: default
          via: 10.50.0.1
      nameservers:
        addresses: [10.50.0.2]
YAML
cat network-config
step "2. Schema prüfen"
cmd cloud-init schema -c network-config --schema-type network-config
step "3. In netplan umsetzen (Werkzeug von cloud-init, ohne Wirkung auf dieses System)"
cloud-init devel net-convert -p network-config -k yaml -d ausgabe -D ubuntu -O netplan >/dev/null 2>&1
echo "Datei: $(cd ausgabe && find . -type f)"
grep -v '^#' ausgabe/etc/netplan/50-cloud-init.yaml
step "4. DHCP statt fester Adresse"
cat > dhcp.yaml <<'YAML'
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: true
YAML
cmd cloud-init schema -c dhcp.yaml --schema-type network-config
step "5. Tippfehler in der Konfiguration"
cat > falsch.yaml <<'YAML'
network:
  version: 2
  ethernets:
    eth0:
      adress: [10.50.0.21/24]
YAML
cloud-init schema -c falsch.yaml --schema-type network-config 2>&1 | sed -n '1,3p'
step "6. Grenze"
cat <<'TXT'
Geprüft wurde nur die Konfigurationsdatei und ihre Umsetzung in netplan-Text. Ob eine VM die Adresse wirklich annimmt, hängt von
Netzwerkdienst, Schnittstellenname (hier eth0 angenommen) und Datenquelle ab und wurde hier nicht getestet.
TXT
