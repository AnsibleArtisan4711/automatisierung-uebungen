#!/usr/bin/env bash
# Modul 2: Provider, Ressourcen, Datenquellen, count, depends_on. Modell (Ressourcentyp local_file).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Ressourcen mit count und eine Datenquelle (liest eine vorhandene Datei)"
mkdir -p /tmp/p22/vorhanden; printf 'Standort: Labor\n' > /tmp/p22/vorhanden/info.txt
cat > main.tf <<'TF'
variable "anzahl" {
  type    = number
  default = 3
}

data "local_file" "info" {
  filename = "/tmp/p22/vorhanden/info.txt"
}

resource "local_file" "knoten" {
  count    = var.anzahl
  filename = "/tmp/p22/ziel/knoten-${count.index}.txt"
  content  = "Knoten ${count.index}: ${data.local_file.info.content}"
}

resource "local_file" "uebersicht" {
  filename   = "/tmp/p22/ziel/uebersicht.txt"
  content    = "Anzahl Knoten: ${var.anzahl}\n"
  depends_on = [local_file.knoten]
}
TF
cat main.tf
step "2. Plan: drei Knoten und die Übersicht (die Übersicht erst nach den Knoten)"
tf plan
step "3. Anwenden und Ergebnis"
tf apply
ls /tmp/p22/ziel
cat /tmp/p22/ziel/knoten-2.txt
step "4. Weniger Knoten: count von 3 auf 2 löscht den letzten"
tf -var anzahl=2 plan
tf -var anzahl=2 apply
ls /tmp/p22/ziel
step "5. Datenquelle ohne Datei: Fehler beim Planen"
rm /tmp/p22/vorhanden/info.txt
tf plan
step "6. Ressourcentyp unbekannt (das Modell kennt nur local_file)"
cat > main.tf <<'TF'
resource "aws_instance" "x" {
  filename = "a"
}
TF
tf validate
