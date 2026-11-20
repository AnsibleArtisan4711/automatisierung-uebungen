#!/usr/bin/env bash
# Modul 8: Sicherheit der Zugangsdaten und Abschlussprojekt. Modell (tfsim.py); die Suche nach Geheimnissen ist echt (grep).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Schlechtes Beispiel: Kennwort steht im Quelltext"
cat > main.tf <<'TF'
resource "local_file" "dienst" {
  filename = "/tmp/p22/ziel/dienst.conf"
  content  = "benutzer=app\npassword = \"Geheim-123\"\n"
}
TF
cat main.tf
step "2. Einfache Suche nach Geheimnissen in den .tf-Dateien (echt, grep)"
suche() { grep -nEi 'password|passwort|kennwort|secret|token|api[_-]?key' --include='*.tf' -r . | sed -E 's/^\.\///'; }
suche
step "3. Besser: Wert als sensible Variable, geliefert über die Umgebung (TF_VAR_...)"
cat > main.tf <<'TF'
variable "kennwort" {
  type      = string
  sensitive = true
}

resource "local_file" "dienst" {
  filename = "/tmp/p22/ziel/dienst.conf"
  content  = "benutzer=app\npassword=${var.kennwort}\n"
}
TF
export TF_VAR_kennwort=Uebung-123
tf plan
tf apply | tail -1
step "4. Trotzdem: der Zustand enthält den Wert; er gehört nicht in die Versionsverwaltung"
grep -c 'Uebung-123' terraform.tfstate.json
printf '*.tfstate.json\n*.tfstate\n.terraform/\n*.tfvars\n' > .gitignore
cat .gitignore
step "5. Abschlussprojekt: Modul zweimal, Ausgabe, sensible Variable, Rechte 600"
mkdir -p modules/dienst
cat > modules/dienst/main.tf <<'TF'
variable "name" {
  type = string
}

variable "kennwort" {
  type      = string
  sensitive = true
}

resource "local_file" "konfig" {
  filename = "/tmp/p22/ziel/${var.name}.conf"
  content  = "name=${var.name}\npassword=${var.kennwort}\n"
  file_permission = "0600"
}

output "datei" {
  value = local_file.konfig.filename
}
TF
cat > main.tf <<'TF'
variable "kennwort" {
  type      = string
  sensitive = true
}

module "web" {
  source   = "./modules/dienst"
  name     = "web"
  kennwort = var.kennwort
}

module "db" {
  source   = "./modules/dienst"
  name     = "db"
  kennwort = var.kennwort
}

output "dateien" {
  value = [module.web.datei, module.db.datei]
}
TF
rm -f terraform.tfstate.json; rm -rf /tmp/p22/ziel
tf validate
tf plan
tf apply | tail -1
step "6. Abnahmeliste (automatisch)"
ok() { if eval "$2"; then echo "ok   $1"; else echo "FEHLT $1"; fi; }
ok "validate ohne Fehler" "python3 '$HERE/tfsim.py' validate >/dev/null"
ok "zweiter Plan ohne Änderung" "python3 '$HERE/tfsim.py' plan | grep -q 'Keine Änderungen'"
ok "Dateirechte 600 (web)" "[ \"\$(stat -c %a /tmp/p22/ziel/web.conf)\" = 600 ]"
ok "Dateirechte 600 (db)" "[ \"\$(stat -c %a /tmp/p22/ziel/db.conf)\" = 600 ]"
ok "kein Kennwort im Quelltext" "! grep -rqE 'Uebung-123|Geheim' --include='*.tf' ."
ok "Zustand in .gitignore" "grep -q 'tfstate' .gitignore"
step "7. Drift im Abschlussprojekt erkennen"
echo "manipuliert" > /tmp/p22/ziel/db.conf
tf plan | sed -n '1,4p'
