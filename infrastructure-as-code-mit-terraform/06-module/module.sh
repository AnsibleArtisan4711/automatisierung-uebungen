#!/usr/bin/env bash
# Modul 6: Module (Wiederverwendung), Eingaben, Ausgaben, Adressen. Modell.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
mkdir -p modules/seite
step "1. Das Modul modules/seite (Eingabe, Ressource, Ausgabe)"
cat > modules/seite/main.tf <<'TF'
variable "name" {
  type = string
}

variable "text" {
  type    = string
  default = "Willkommen"
}

resource "local_file" "seite" {
  filename = "/tmp/p22/ziel/${var.name}.html"
  content  = "<h1>${upper(var.name)}</h1><p>${var.text}</p>\n"
}

output "datei" {
  value = local_file.seite.filename
}
TF
cat modules/seite/main.tf
step "2. Der Aufruf: dasselbe Modul zweimal mit verschiedenen Eingaben"
cat > main.tf <<'TF'
module "start" {
  source = "./modules/seite"
  name   = "start"
}

module "kontakt" {
  source = "./modules/seite"
  name   = "kontakt"
  text   = "Schreiben Sie uns"
}

resource "local_file" "sitemap" {
  filename = "/tmp/p22/ziel/sitemap.txt"
  content  = "${module.start.datei}\n${module.kontakt.datei}\n"
}

output "seiten" {
  value = [module.start.datei, module.kontakt.datei]
}
TF
cat main.tf
step "3. Reihenfolge: die Sitemap wartet auf beide Module"
tf graph
step "4. Anwenden: die Adressen enthalten den Modulnamen"
tf apply | tail -4
tf state-list
step "5. Ergebnis"
cat /tmp/p22/ziel/kontakt.html
cat /tmp/p22/ziel/sitemap.txt
tf output
step "6. Eine Eingabe im Aufruf ändern: nur das betroffene Modul ändert sich"
sed -i 's/Schreiben Sie uns/Rufen Sie uns an/' main.tf
tf plan
step "7. Pflichteingabe vergessen: Fehler"
cat > main.tf <<'TF'
module "start" {
  source = "./modules/seite"
}
TF
tf plan
