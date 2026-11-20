#!/usr/bin/env bash
# Modul 7 (Priorität 2): Einordnung gegenüber Ansible und Gruppenrichtlinien; DSC-3-Dokument lesen. Echt: YAML einlesen. Alles andere Text/Modell.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Ein Konfigurationsdokument im Stil von Microsoft DSC 3 (YAML), nur eingelesen, nicht ausgeführt"
cat > dsc3.yaml <<'YAML'
resources:
  - name: Betriebssystem
    type: Microsoft/OSInfo
    properties: {}
  - name: Startwert
    type: Microsoft.Windows/Registry
    properties:
      keyPath: HKLM\Software\Beispiel
      valueName: Modus
      valueData:
        String: Test
YAML
python3 - <<'PY'
import yaml
d = yaml.safe_load(open('dsc3.yaml'))
for r in d['resources']:
    print(f"{r['name']}: Typ {r['type']}, Eigenschaften: {sorted(r['properties'])}")
PY
echo "Hinweis: Typnamen stammen aus der Dokumentation (Suchauszüge); Aufbau des Dokuments und Eigenschaften sind nicht gegen die Dokumentation oder ein echtes dsc geprüft."
step "2. Dasselbe Prinzip im Modell von Modul 2 (JSON/YAML statt MOF/PowerShell)"
web01_yaml
python3 -c "
import yaml
d = yaml.safe_load(open('web01.yaml'))
print('Knoten:', d['node'], '| Ressourcen:', [r['type'] for r in d['resources']])"
step "3. Vergleich der Ansätze (Fachwissen, nicht geprüft)"
cat <<'TXT'
DSC 1.1 (Windows PowerShell): deklarativ, Windows-Server, Konfiguration wird zu MOF-Dateien kompiliert, LCM auf jedem Knoten, Push oder Pull.
Ansible:                     deklarativ in Playbooks, agentenlos (SSH/WinRM), Ablauf vom Steuerknoten aus; keine dauerhafte Prüfung auf dem Ziel.
Gruppenrichtlinien (GPO):    Einstellungen für Domänenmitglieder aus dem Verzeichnisdienst; gut für Benutzer- und Rechnereinstellungen, nicht für beliebige Software.
Microsoft DSC 3:            eigenständiges Programm, plattformübergreifend, JSON/YAML, kein LCM (nach Microsoft Learn, 20.11.2026).
Auswahl hängt von Umfeld, Betriebsmodell und vorhandenen Werkzeugen ab; eine Empfehlung wird hier nicht ausgesprochen.
TXT
step "4. Quellenlage"
cat <<'TXT'
Gelesen wurden am 20.11.2026 nur Suchauszüge von Microsoft Learn (Übersichtsseiten zu DSC, LCM-Einstellungen, Installation von DSC 3). Die
Seiten selbst wurden nicht vollständig gelesen; Versionsnummern und Unterstützungszeiträume sind nicht bestätigt.
TXT
