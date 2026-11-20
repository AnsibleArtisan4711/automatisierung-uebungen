#!/usr/bin/env bash
# Modul 8: Pflege von Vorlagen und Abschlussprojekt. Echt: Dateioperationen auf einem nachgebauten Verzeichnisbaum (kein echtes Abbild),
# qemu-img, sha256sum, cloud-init schema.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Ein nachgebauter Wurzelbaum einer Vorlage (Übungsdaten, kein echtes Abbild)"
mkdir -p rootfs/etc/ssh rootfs/var/log rootfs/var/lib/cloud/instances/alt rootfs/root
echo "0123456789abcdef0123456789abcdef" > rootfs/etc/machine-id
for t in rsa ecdsa ed25519; do echo "schluessel" > rootfs/etc/ssh/ssh_host_${t}_key; done
echo "Zeile" > rootfs/var/log/syslog; echo "ls" > rootfs/root/.bash_history
echo "daten" > rootfs/var/lib/cloud/instances/alt/datei
find rootfs -type f | sort
step "2. Verallgemeinern (Skript): Maschinenkennung leeren, Hostschlüssel, Protokolle, Verlauf und cloud-init-Zustand entfernen"
cat > verallgemeinern.sh <<'SH'
#!/usr/bin/env bash
# Arbeitet nur im übergebenen Wurzelverzeichnis (Übung); NICHT auf dem laufenden System ausführen.
R="${1:?Wurzelverzeichnis fehlt}"
: > "$R/etc/machine-id"
rm -f "$R"/etc/ssh/ssh_host_*
find "$R/var/log" -type f -exec truncate -s 0 {} +
rm -f "$R/root/.bash_history"
rm -rf "$R"/var/lib/cloud/instances/* 
SH
bash verallgemeinern.sh rootfs
find rootfs -type f -printf '%s %p\n' | sort -k2
step "3. Abnahme der Verallgemeinerung (automatisch)"
ok() { if eval "$2"; then echo "ok   $1"; else echo "FEHLT $1"; fi; }
ok "machine-id leer" "[ ! -s rootfs/etc/machine-id ]"
ok "keine Hostschlüssel" "[ -z \"\$(ls rootfs/etc/ssh 2>/dev/null)\" ]"
ok "Protokolle leer" "[ -z \"\$(find rootfs/var/log -type f -size +0)\" ]"
ok "kein Befehlsverlauf" "[ ! -e rootfs/root/.bash_history ]"
ok "kein cloud-init-Zustand" "[ -z \"\$(ls rootfs/var/lib/cloud/instances)\" ]"
step "4. Versionspflege: neue Vorlage als neue Datei, Prüfsumme, nur die letzten zwei Versionen behalten"
for v in 1 2 3; do qemu-img create -f qcow2 vorlage-v$v.qcow2 1G >/dev/null; sha256sum vorlage-v$v.qcow2 > vorlage-v$v.qcow2.sha256; done
ls vorlage-v*.qcow2 | sort -V | head -n -2 | while read -r alt; do rm -f "$alt" "$alt.sha256"; echo "entfernt: $alt"; done
ls vorlage-v*.qcow2 | sort -V
sha256sum -c vorlage-v3.qcow2.sha256
step "5. Abschlussprojekt: Klon aus der neuesten Vorlage mit Seed-Medium und Abnahmeliste"
cat > user-data <<'YAML'
#cloud-config
hostname: web01
packages:
  - nginx
YAML
printf 'instance-id: web01-v3\nlocal-hostname: web01\n' > meta-data
qemu-img create -f qcow2 -b vorlage-v3.qcow2 -F qcow2 web01.qcow2 >/dev/null
cloud-localds seed.img user-data meta-data
ok "Klon verweist auf die Vorlage v3" "qemu-img info web01.qcow2 | grep -q 'backing file: vorlage-v3.qcow2'"
ok "Prüfsumme der Vorlage stimmt" "sha256sum -c vorlage-v3.qcow2.sha256 >/dev/null 2>&1"
ok "user-data gültig" "cloud-init schema -c user-data >/dev/null 2>&1"
ok "Seed-Abbild trägt die Bezeichnung cidata" "isoinfo -d -i seed.img | grep -qi 'volume id: cidata'"
ok "alte Version v1 entfernt" "[ ! -e vorlage-v1.qcow2 ]"
