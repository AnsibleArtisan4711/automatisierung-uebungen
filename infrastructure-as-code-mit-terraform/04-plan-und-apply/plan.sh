#!/usr/bin/env bash
# Modul 4: Plan und Apply, Abhängigkeitsgraph, Ändern, Ersetzen, Löschen, Zyklus. Modell.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Drei Ressourcen mit Verweisen: Datenbank-Konfiguration, App-Konfiguration, Start-Skript"
cat > main.tf <<'TF'
variable "port" {
  type    = number
  default = 5432
}

resource "local_file" "db" {
  filename = "/tmp/p22/ziel/db.conf"
  content  = "port=${var.port}\n"
}

resource "local_file" "app" {
  filename = "/tmp/p22/ziel/app.conf"
  content  = "db_datei=${local_file.db.filename}\n"
}

resource "local_file" "start" {
  filename = "/tmp/p22/ziel/start.txt"
  content  = "startet nach ${local_file.app.id}\n"
}
TF
cat main.tf
step "2. Abhängigkeitsgraph: Reihenfolge ergibt sich aus den Verweisen, nicht aus der Dateireihenfolge"
tf graph
step "3. Plan (Verweis auf id: erst nach dem Anlegen bekannt)"
tf plan
step "4. Apply und ein zweiter Plan (idempotent)"
tf apply | tail -5
tf plan
step "5. Änderung eines Werts: nur db wird geändert, app und start bleiben"
tf -var port=5433 plan
tf -var port=5433 apply | tail -3
step "6. Neuer Dateiname erzwingt Ersetzen (löschen und neu anlegen)"
sed -i 's#/tmp/p22/ziel/app.conf#/tmp/p22/ziel/anwendung.conf#' main.tf
tf -var port=5433 plan
tf -var port=5433 apply | tail -4
ls /tmp/p22/ziel
step "7. Destroy: in umgekehrter Reihenfolge"
tf destroy
step "8. Zyklus: a verweist auf b, b auf a"
cat > main.tf <<'TF'
resource "local_file" "a" {
  filename = "/tmp/p22/ziel/a.txt"
  content  = local_file.b.filename
}
resource "local_file" "b" {
  filename = "/tmp/p22/ziel/b.txt"
  content  = local_file.a.filename
}
TF
tf validate
