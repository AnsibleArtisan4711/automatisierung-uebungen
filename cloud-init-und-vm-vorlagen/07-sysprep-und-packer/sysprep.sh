#!/usr/bin/env bash
# Modul 7 (Priorität 2): Sysprep für Windows und Packer in Grundzügen. Echt: HCL-Parser (python-hcl2), xmllint.
# NICHT ausgeführt: Sysprep, Windows, Packer.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Sysprep (Windows) - nur Beschreibung, nicht ausgeführt"
cat <<'TXT'
Sysprep verallgemeinert eine Windows-Installation (entfernt u. a. die Computer-SID-Bindung und Maschinenspezifisches), damit sie als
Vorlage dienen kann. Aufruf (Beispiel, nicht geprüft): sysprep /generalize /oobe /shutdown /unattend:unattend.xml
Die Antwortdatei unattend.xml steuert die Einrichtung beim ersten Start. Menüs, Optionen und Einschränkungen: nicht geprüft.
TXT
step "2. Eine Antwortdatei als XML: Wohlgeformtheit prüfen (echt, xmllint)"
cat > unattend.xml <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<unattend xmlns="urn:schemas-microsoft-com:unattend">
  <settings pass="specialize">
    <component name="Microsoft-Windows-Shell-Setup" processorArchitecture="amd64">
      <ComputerName>WIN-VORLAGE</ComputerName>
    </component>
  </settings>
</unattend>
XML
xmllint --noout unattend.xml && echo "wohlgeformt: unattend.xml"
step "3. Fehlerfall: Element nicht geschlossen"
sed 's#</ComputerName>##' unattend.xml > kaputt.xml
xmllint --noout kaputt.xml 2>&1 | sed -n '1p'
echo "Hinweis: xmllint prüft nur die Wohlgeformtheit, nicht die Gültigkeit für Windows."
step "4. Packer-Datei (HCL): Aufbau lesen (echt, HCL-Parser; Packer selbst nicht ausgeführt)"
cat > ubuntu.pkr.hcl <<'HCL'
source "qemu" "ubuntu" {
  iso_url      = "https://beispiel.invalid/ubuntu.iso"
  iso_checksum = "none"
  disk_size    = "10G"
  format       = "qcow2"
}

build {
  sources = ["source.qemu.ubuntu"]

  provisioner "shell" {
    inline = ["apt-get update", "apt-get -y upgrade"]
  }
}
HCL
python3 - <<'PY'
import hcl2
d = hcl2.loads(open('ubuntu.pkr.hcl').read())
print('Blöcke:', sorted(d))
print('Quelle:', list(d['source'][0]), '->', sorted(k for k in d['source'][0]['"qemu"']['"ubuntu"'] if k != '__is_block__'))
b = d['build'][0]
print('build enthält:', sorted(k for k in b if k != '__is_block__'))
PY
step "5. Syntaxfehler in der Packer-Datei"
printf 'build {\n  sources = ["source.qemu.ubuntu"\n}\n' > kaputt.pkr.hcl
python3 -c "
import hcl2
try:
    hcl2.loads(open('kaputt.pkr.hcl').read())
except Exception as e:
    print('Syntaxfehler (HCL-Parser:', type(e).__name__ + ')')"
step "6. Grundgedanke von Packer (Fachwissen, nicht ausgeführt)"
cat <<'TXT'
Packer baut Abbilder reproduzierbar aus einer Beschreibung: Quelle (ISO oder Basis-Abbild) -> Einrichtungsschritte (provisioner) ->
Ergebnis (Abbild). Ob die Datei ein gültiges Packer-Programm ist, prüft erst Packer selbst (validate); der Parser hier prüft nur HCL-Syntax.
TXT
