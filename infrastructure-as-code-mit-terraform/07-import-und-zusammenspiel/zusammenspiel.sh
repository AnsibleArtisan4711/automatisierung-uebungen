#!/usr/bin/env bash
# Modul 7 (Priorität 2): Import vorhandener Dateien, Zusammenspiel mit cloud-init und Ansible. Terraform-Teil = Modell;
# echt geprüft werden die erzeugte cloud-init-Datei (cloud-init schema) und das erzeugte Ansible-Inventar (ansible-inventory).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Import: eine vorhandene Datei in die Verwaltung aufnehmen"
mkdir -p /tmp/p22/ziel; printf 'handgemacht\n' > /tmp/p22/ziel/alt.txt
cat > main.tf <<'TF'
resource "local_file" "alt" {
  filename = "/tmp/p22/ziel/alt.txt"
  content  = "handgemacht\n"
}
TF
tf plan
tf import local_file.alt /tmp/p22/ziel/alt.txt
tf plan
step "2. Import ohne passende Ressource in der Konfiguration: Fehler"
tf import local_file.gibtsnicht /tmp/p22/ziel/alt.txt
rm -rf /tmp/p22/ziel terraform.tfstate.json
step "3. Terraform (Modell) erzeugt user-data für cloud-init und ein Ansible-Inventar"
cat > main.tf <<'TF'
variable "knoten" {
  type    = number
  default = 2
}

resource "local_file" "userdata" {
  count    = var.knoten
  filename = "/tmp/p22/ziel/user-data-web${count.index}.yaml"
  content  = "#cloud-config\nhostname: web${count.index}\nusers:\n  - name: admin\n    sudo: ALL=(ALL) NOPASSWD:ALL\npackages:\n  - nginx\n"
}

resource "local_file" "inventar" {
  filename = "/tmp/p22/ziel/inventar.ini"
  content  = "[web]\nweb0 ansible_host=10.0.0.10\nweb1 ansible_host=10.0.0.11\n"
}
TF
tf apply | tail -1
ls /tmp/p22/ziel
cat /tmp/p22/ziel/user-data-web1.yaml
step "4. Echt geprüft: cloud-init prüft die erzeugten Dateien gegen sein Schema"
for f in /tmp/p22/ziel/user-data-web*.yaml; do cmd cloud-init schema -c "$f"; done
step "5. Fehler in der Vorlage: Schlüssel falsch geschrieben (Tippfehler wird vom Schema gefunden)"
sed 's/^packages:/paketes:/' /tmp/p22/ziel/user-data-web0.yaml > /tmp/p22/kaputt.yaml
cloud-init schema -c /tmp/p22/kaputt.yaml 2>&1 | sed -n '1,2p'
step "6. Echt geprüft: Ansible liest das erzeugte Inventar"
if command -v ansible-inventory >/dev/null; then
  ansible-inventory -i /tmp/p22/ziel/inventar.ini --graph 2>&1
else echo "ansible-inventory nicht installiert, Schritt übersprungen"; fi
step "7. Grenze: Terraform legt Ressourcen an, konfiguriert aber nicht die Software darin"
cat <<'TXT'
Aufgabenteilung (üblich): Terraform erzeugt die Infrastruktur (VM, Netz), cloud-init richtet beim ersten Start Benutzer und
Pakete ein, Ansible konfiguriert danach dauerhaft. Hier wurde nur die Übergabe der Daten (user-data, Inventar) gezeigt.
TXT
