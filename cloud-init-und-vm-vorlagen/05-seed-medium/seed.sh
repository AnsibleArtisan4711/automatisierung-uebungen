#!/usr/bin/env bash
# Modul 5: Datenquelle NoCloud (Seed-Medium mit user-data und meta-data). Echt: cloud-localds, isoinfo, cloud-init schema.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Die Dateien: user-data, meta-data (instance-id) und optional network-config"
cat > user-data <<'YAML'
#cloud-config
hostname: web01
packages:
  - nginx
YAML
printf 'instance-id: web01-v1\nlocal-hostname: web01\n' > meta-data
printf 'network:\n  version: 2\n  ethernets:\n    eth0:\n      dhcp4: true\n' > network-config
cat meta-data
step "2. Vor dem Bau prüfen"
cloud-init schema -c user-data
cloud-init schema -c network-config --schema-type network-config
step "3. Seed-Abbild erzeugen (cloud-localds) und seine Eigenschaften"
cloud-localds -N network-config seed.img user-data meta-data
isoinfo -d -i seed.img | grep -iE 'volume id'
echo "Dateien im Abbild:"; isoinfo -J -f -i seed.img | sort
step "4. Der Inhalt im Abbild stimmt mit den Dateien überein"
for f in user-data meta-data network-config; do
  if [ "$(isoinfo -J -i seed.img -x "/$f")" = "$(cat $f)" ]; then echo "gleich: $f"; else echo "ABWEICHUNG: $f"; fi
done
step "5. Neue Instanz: andere instance-id (cloud-init behandelt das als neuen ersten Start, Fachwissen)"
printf 'instance-id: web01-v2\nlocal-hostname: web01\n' > meta-data
cloud-localds -N network-config seed2.img user-data meta-data
isoinfo -J -i seed2.img -x /meta-data | head -1
step "6. Alternativen und Grenzen"
cat <<'TXT'
NoCloud ist eine von mehreren Datenquellen (weitere: Cloud-Anbieter, Konfigurationslaufwerk, Proxmox-Cloud-Init-Laufwerk).
Nicht ausgeführt: das Einbinden des Abbilds in eine VM und der Start; ob und wann cloud-init die Daten übernimmt, wurde nicht
in einer VM geprüft.
TXT
