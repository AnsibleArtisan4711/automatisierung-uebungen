#!/usr/bin/env bash
# Modul 3: Variablen, lokale Werte, Ausgaben, sensible Werte. Modell.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Variablen mit Typ und Vorgabe, lokaler Wert, Ausgabe"
cat > main.tf <<'TF'
variable "umgebung" {
  type    = string
  default = "test"
}

variable "kennwort" {
  type      = string
  sensitive = true
}

locals {
  praefix = "app-${var.umgebung}"
}

resource "local_file" "konfig" {
  filename = "/tmp/p22/ziel/${local.praefix}.conf"
  content  = "umgebung=${var.umgebung}\nkennwort=${var.kennwort}\n"
}

output "datei" {
  value = local_file.konfig.filename
}

output "geheim" {
  value     = var.kennwort
  sensitive = true
}
TF
cat main.tf
step "2. Pflichtvariable ohne Wert: Fehler"
tf plan
step "3. Wert per -var: der sensible Inhalt wird im Plan verborgen"
tf -var kennwort=Uebung-123 plan
step "4. Anwenden und Ausgaben (sensible Ausgabe wird nicht gezeigt)"
tf -var kennwort=Uebung-123 apply
tf -var kennwort=Uebung-123 output
step "5. Die Datei auf dem Ziel enthält den Wert trotzdem im Klartext"
cat /tmp/p22/ziel/app-test.conf
step "6. Anderer Wert der Umgebung: neuer Dateiname, also ersetzen"
tf -var kennwort=Uebung-123 -var umgebung=prod plan
step "7. Falscher Typ: Zahl erwartet"
cat > typ.tf <<'TF'
variable "anzahl" {
  type = number
}
resource "local_file" "t" {
  filename = "/tmp/p22/ziel/t-${var.anzahl}.txt"
  content  = "x"
}
TF
rm main.tf
tf -var anzahl=viele plan
