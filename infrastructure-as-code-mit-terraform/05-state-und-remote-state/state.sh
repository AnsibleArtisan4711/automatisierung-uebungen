#!/usr/bin/env bash
# Modul 5: State, Drift, Sperre, gemeinsamer Zustand, sensible Werte im Zustand. Modell.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
cat > main.tf <<'TF'
variable "kennwort" {
  type      = string
  sensitive = true
}

resource "local_file" "dienst" {
  filename = "/tmp/p22/ziel/dienst.conf"
  content  = "kennwort=${var.kennwort}\n"
}

resource "local_file" "hinweis" {
  filename = "/tmp/p22/ziel/hinweis.txt"
  content  = "verwaltet\n"
}
TF
export TF_VAR_kennwort=Uebung-123
step "1. Zustand anlegen und ansehen (JSON-Datei neben der Konfiguration)"
tf apply | tail -2
tf state-list
python3 - <<'PY'
import json
s = json.load(open('terraform.tfstate.json'))
print('version:', s['version'], 'serial:', s['serial'], 'Ressourcen:', len(s['resources']))
print('id von hinweis:', s['resources']['local_file.hinweis']['attrs']['id'])
PY
step "2. Wichtig: das Kennwort steht im Zustand im Klartext"
grep -c 'Uebung-123' terraform.tfstate.json
step "3. Zweiter Lauf ohne Änderung erhöht die serial nicht"
tf apply | tail -1
python3 -c "import json;print('serial:',json.load(open('terraform.tfstate.json'))['serial'])"
step "4. Drift: Datei wird außerhalb von Terraform geändert, eine andere gelöscht"
echo "von Hand" > /tmp/p22/ziel/hinweis.txt
rm /tmp/p22/ziel/dienst.conf
tf plan
tf apply | tail -3
cat /tmp/p22/ziel/hinweis.txt
step "5. Sperre: ein zweiter Lauf wird abgewiesen, solange die Sperre besteht"
touch terraform.tfstate.json.lock
tf apply
rm terraform.tfstate.json.lock
step "6. Gemeinsamer Zustand (Modell): zweites Arbeitsverzeichnis nutzt dieselbe Zustandsdatei"
mkdir -p /tmp/p22/gemeinsam; cp terraform.tfstate.json /tmp/p22/gemeinsam/projekt.json
mkdir -p ../zweiter; cp main.tf ../zweiter/
(cd ../zweiter && tf -state /tmp/p22/gemeinsam/projekt.json plan)
step "7. Ohne Zustand würde ein zweiter Lauf alles neu anlegen wollen"
(cd ../zweiter && tf plan | tail -1)
