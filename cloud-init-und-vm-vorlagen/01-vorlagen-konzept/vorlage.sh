#!/usr/bin/env bash
# Modul 1: Vorlagen (Golden Image) und Differenzdatenträger. Echt: qemu-img (Abbilder anlegen, Backing-Kette, Prüfsumme).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Idee: eine gepflegte Vorlage, viele Klone"
cat <<'TXT'
Golden Image = gepflegtes, möglichst allgemeines Abbild (Betriebssystem, Updates, Grundwerkzeuge, keine Geheimnisse).
Klone entstehen aus der Vorlage und erhalten ihre Besonderheiten (Name, Netz, Benutzer) beim ersten Start, z. B. mit cloud-init.
TXT
step "2. Eine Basis-Abbilddatei anlegen (leer, 2 GiB, qcow2) und ansehen"
qemu-img create -f qcow2 vorlage-v1.qcow2 2G >/dev/null
qemu-img info vorlage-v1.qcow2 | grep -E 'file format|virtual size|backing'
step "3. Differenzdatenträger: Klone verweisen auf die Vorlage (Backing File) und sind anfangs winzig"
chmod a-w vorlage-v1.qcow2
for n in web01 web02; do qemu-img create -f qcow2 -b vorlage-v1.qcow2 -F qcow2 $n.qcow2 >/dev/null; done
qemu-img info web01.qcow2 | grep -E 'file format|virtual size|backing file:|backing file format'
ls -l web01.qcow2 vorlage-v1.qcow2 | awk '{print $1, $NF}'
step "4. Die Kette ansehen (Klon -> Vorlage)"
qemu-img info --backing-chain web02.qcow2 | grep -E '^image:|backing file:' | sed -E 's/^(image|backing file): /\1 = /'
step "5. Schreibschutz und Prüfsumme der Vorlage festhalten (Versionsstand)"
sha256sum vorlage-v1.qcow2 > vorlage-v1.qcow2.sha256
awk '{print length($1) " Zeichen", $2}' vorlage-v1.qcow2.sha256
sha256sum -c vorlage-v1.qcow2.sha256
step "6. Eine veränderte Kopie fällt über die Prüfsumme auf"
cp vorlage-v1.qcow2 kopie.qcow2; chmod u+w kopie.qcow2; echo x >> kopie.qcow2
sed 's/vorlage-v1.qcow2/kopie.qcow2/' vorlage-v1.qcow2.sha256 > kopie.sha256
sha256sum -c kopie.sha256 2>&1 | sed 's/^sha256sum: //'
cat <<'TXT'
Hinweis (Fachwissen): Der Schreibschutz der Vorlage (r--r--r--) schützt nicht gegen den Benutzer root. Wird eine Vorlage verändert,
während Klone auf ihr aufbauen, können die Klone beschädigt werden. Darum neue Versionen als neue Datei anlegen (vorlage-v2.qcow2).
TXT
