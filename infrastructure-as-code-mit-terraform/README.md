# Infrastructure as Code mit Terraform (P22)

Übungsreihe zu Infrastructure as Code mit Terraform (und OpenTofu): Konzept und HCL, Ressourcen und Datenquellen, Variablen und Ausgaben, Plan und Apply, State und Remote State, Module, Import und Zusammenspiel mit cloud-init und Ansible sowie Sicherheit der Zugangsdaten. 8 Module, 100 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 2 (Vertiefung). Terraform und OpenTofu werden nicht ausgeführt; HCL wird echt eingelesen, das Verhalten ist ein Lernmodell. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan P22 (Reihe „Lehrplan-Prompts“, Datei `P22-infrastructure-as-code-mit-terraform.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt, Terraform und OpenTofu nicht.** Echt: Einlesen der HCL-Dateien (`python-hcl2` 8.2.0), `cloud-init schema` (26.2) und `ansible-inventory` (`ansible-core` 2.22.0) in Modul 7. **Modell:** Plan, Zustand, Abhängigkeiten, Apply, Import, Drift und Sperre in `tfsim.py` mit dem Ressourcentyp `local_file`. Lizenz- und Forkangaben nach einer Übersichtsseite vom 20.11.2026. Die Ausgaben stehen in den Ordnern `beispiele/`. Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Eine Arbeitsplatz-VM `iac01` (Ubuntu) und ein lokaler Virtualisierungshost als Ziel unter **Hyper-V** (Lehrplan) am privaten Switch `Lab-IaC` (`10.40.0.0/24`). Das Labor wurde **nicht** aufgebaut. Die Skripte brauchen weder VM noch Terraform und arbeiten unter `/tmp/p22`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [Konzept und die Sprache HCL](01-konzept-und-hcl/) | 9 h | Skript im Container ausgeführt (HCL-Parser echt, Plan und Apply Modell; Terraform nicht ausgeführt). |
| 02 | [Provider, Ressourcen und Datenquellen](02-ressourcen-und-datenquellen/) | 9 h | Skript im Container ausgeführt (Modell tfsim.py, HCL-Parser echt). |
| 03 | [Variablen, lokale Werte und Ausgaben](03-variablen-und-ausgaben/) | 9 h | Skript im Container ausgeführt (Modell tfsim.py). |
| 04 | [Plan, Apply und der Abhängigkeitsgraph](04-plan-und-apply/) | 10,5 h | Skript im Container ausgeführt (Modell tfsim.py). |
| 05 | [State und Remote State](05-state-und-remote-state/) | 10,5 h | Skript im Container ausgeführt (Modell tfsim.py). |
| 06 | [Module](06-module/) | 10,5 h | Skript im Container ausgeführt (Modell tfsim.py). |
| 07 | [Import und Zusammenspiel mit cloud-init und Ansible](07-import-und-zusammenspiel/) (Priorität 2) | 7,5 h | Skript im Container ausgeführt (Modell tfsim.py; cloud-init schema und ansible-inventory echt). |
| 08 | [Sicherheit der Zugangsdaten und Abschlussprojekt](08-sicherheit-und-abschluss/) | 9 h | Skript im Container ausgeführt (Modell tfsim.py; grep echt). |

Summe 75 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): benötigte Werkzeuge und Regeln für das Labor.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“ mit der Kennzeichnung ausgeführt oder nicht ausgeführt je Aufgabe.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein; `tfsim.py` (Modell) liegt im Kursordner. Benötigt: `python3`, `python-hcl2` (`pip install python-hcl2`), für Modul 7 zusätzlich `cloud-init` und `ansible-core` (optional, sonst wird Schritt 6 übersprungen).

## Hinweise

- Alle Namen, Adressen und Kennwörter sind erfunden; Kennwörter sind Übungswerte.
- Die Skripte arbeiten nur unter `/tmp/p22` und räumen am Ende auf.
- Die Ausgaben stammen vom Modell `tfsim.py`, nicht von Terraform oder OpenTofu.

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
