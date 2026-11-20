#!/usr/bin/env bash
# Modul 1: Konzept und Sprache HCL. Das Einlesen der HCL-Dateien ist echt (python-hcl2); Plan und Apply sind ein Modell.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Eine erste Konfiguration (HCL): beschreibt den Zielzustand, nicht die Schritte"
cat > main.tf <<'TF'
terraform {
  required_version = ">= 1.6"
}

variable "projekt" {
  type    = string
  default = "demo"
}

resource "local_file" "begruessung" {
  filename = "/tmp/p22/ziel/${var.projekt}/hallo.txt"
  content  = "Hallo aus ${var.projekt}\n"
}
TF
cat main.tf
step "2. Der HCL-Parser liest die Datei (echt): Blöcke und Attribute als Datenstruktur"
python3 - <<'PY'
import hcl2, json
d = hcl2.loads(open('main.tf').read())
print('Blöcke:', sorted(k for k in d))
r = d['resource'][0]['"local_file"']['"begruessung"']
print('Attribute von local_file.begruessung:', sorted(k for k in r if k != '__is_block__'))
PY
step "3. Prüfen, planen, anwenden (Modell)"
tf validate
tf plan
tf apply
echo "Datei auf dem Ziel: $(cat /tmp/p22/ziel/demo/hallo.txt)"
step "4. Deklarativ und idempotent: zweiter Plan ohne Änderung"
tf plan
step "5. Syntaxfehler: der Parser meldet die Datei (Klammer fehlt)"
cat > kaputt.tf <<'TF'
variable "x" {
  default = "a"
TF
tf validate
rm kaputt.tf
step "6. Stand zu Lizenz und Fork (Text, nicht ausgeführt)"
cat <<'TXT'
Terraform (HashiCorp): vor August 2023 unter MPL, danach unter der Business Source License (BUSL).
OpenTofu: Fork unter MPL 2.0, getragen von der Linux Foundation; erste Benennung OpenTF (August 2023), dann OpenTofu.
Stand 20.11.2026 nach einer Übersichtsseite (Wikipedia); die Lizenzbedingungen im Wortlaut wurden nicht gelesen.
TXT
