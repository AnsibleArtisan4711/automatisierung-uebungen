#!/usr/bin/env bash
# Modul 6: Vorlagenformate für Hyper-V, Proxmox und Cloud. Echt: qemu-img convert/info. Nicht ausgeführt: Hyper-V, Proxmox, Cloud.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Ein Quellabbild (qcow2, 1 GiB, leer)"
qemu-img create -f qcow2 vorlage.qcow2 1G >/dev/null
qemu-img info vorlage.qcow2 | grep -E 'file format|virtual size'
step "2. Umwandeln für andere Plattformen (qemu-img convert)"
qemu-img convert -f qcow2 -O vhdx vorlage.qcow2 vorlage.vhdx
qemu-img convert -f qcow2 -O vpc vorlage.qcow2 vorlage.vhd
qemu-img convert -f qcow2 -O vmdk vorlage.qcow2 vorlage.vmdk
qemu-img convert -f qcow2 -O raw vorlage.qcow2 vorlage.raw
for f in vorlage.vhdx vorlage.vhd vorlage.vmdk vorlage.raw; do
  qemu-img info --output=json "$f" | python3 -c "import sys,json;d=json.load(sys.stdin);print('$f', d['format'])"
done
step "3. Die Größen stimmen überein (virtuelle Größe in Bytes)"
for f in vorlage.qcow2 vorlage.vhdx vorlage.vhd vorlage.vmdk vorlage.raw; do
  qemu-img info --output=json "$f" | python3 -c "import sys,json;d=json.load(sys.stdin);print('$f', d['virtual-size'])"
done
step "4. Vergleich der Abbilder auf Inhaltsgleichheit (qemu-img compare)"
qemu-img compare vorlage.qcow2 vorlage.vhdx
qemu-img compare vorlage.qcow2 vorlage.raw
step "5. Aufgabenteilung je Plattform (Fachwissen, NICHT ausgeführt)"
cat <<'TXT'
Hyper-V : virtuelle Festplatte als VHDX; Generation 2 (UEFI) braucht ein UEFI-fähiges Abbild; Vorlage = VM oder Festplatte
          kopieren; Windows-Vorlagen werden mit Sysprep verallgemeinert (Modul 7).
Proxmox : Abbild als Festplatte der VM importieren, VM als Vorlage markieren, Klone (verknüpft oder vollständig) anlegen;
          cloud-init-Laufwerk über die Oberfläche oder die Befehlszeile hinzufügen.
Cloud   : Anbieter stellen fertige Cloud-Abbilder bereit; sie werden meist mit user-data (cloud-init) eingerichtet.
Befehle und Menünamen dazu wurden nicht geprüft; die Dokumentation von Hyper-V und Proxmox wurde nicht gelesen.
TXT
