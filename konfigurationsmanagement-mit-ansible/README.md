# Konfigurationsmanagement mit Ansible (P21)

Übungsreihe zu Konfigurationsmanagement mit Ansible: Konzept und Inventare, Ad-hoc-Befehle und Playbooks, Variablen, Schleifen und Bedingungen, Vorlagen und Handler, Rollen, Ansible Vault, Windows-Hosts per WinRM sowie Tests und Abschlussprojekt. 8 Module, 100 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 2 (Vertiefung). Ansible läuft echt mit der Verbindungsart `local`; SSH zu anderen Hosts und Windows sind nicht ausgeführt. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan P21 (Reihe „Lehrplan-Prompts“, Datei `P21-konfigurationsmanagement-mit-ansible.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt (`ansible-core` 2.22.0, Verbindungsart `local`).** Alle „Hosts“ sind der Übungsrechner; ihre Dateien liegen getrennt unter `/tmp/p21/ziel/<Host>/`. SSH, Dienste, Windows und WinRM wurden nicht ausgeführt, die Dokumentation wurde nicht gelesen. Die Ausgaben stehen in den Ordnern `beispiele/`. Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Vier VMs unter **Hyper-V** (Lehrplan): `ctl01` (Control Node), `web01`, `db01` (Ubuntu) und `win01` (Windows, nur Modul 7) am privaten Switch `Lab-Ansible` (`10.30.0.0/24`). Das Labor wurde **nicht** aufgebaut. Die Skripte brauchen die VMs nicht und arbeiten unter `/tmp/p21`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [Konzept und Inventare](01-konzept-und-inventare/) | 9 h | Skript im Container ausgeführt (echtes ansible-core mit Verbindungsart local). |
| 02 | [Ad-hoc-Befehle und Playbooks](02-adhoc-und-playbooks/) | 10,5 h | Skript im Container ausgeführt (echtes ansible-core). |
| 03 | [Variablen, Schleifen und Bedingungen](03-variablen-schleifen-bedingungen/) | 10,5 h | Skript im Container ausgeführt (echtes ansible-core). |
| 04 | [Vorlagen (Jinja2) und Handler](04-vorlagen-und-handler/) | 9 h | Skript im Container ausgeführt (echtes ansible-core). |
| 05 | [Rollen](05-rollen/) | 9 h | Skript im Container ausgeführt (echtes ansible-core). |
| 06 | [Ansible Vault](06-vault/) | 7,5 h | Skript im Container ausgeführt (echtes ansible-vault). |
| 07 | [Windows-Hosts per WinRM](07-windows-winrm/) (Priorität 2) | 9 h | Skript im Container ausgeführt (Syntax, Dokumentation, Fehlerbild); kein Windows, keine WinRM-Verbindung. |
| 08 | [Tests, Fehlersuche und Abschlussprojekt](08-tests-und-abschluss/) | 10,5 h | Skript im Container ausgeführt (echtes ansible-core, yamllint). |

Summe 75 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): Labor und Werkzeuge.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein; `run_all.sh` führt alle aus. Benötigte Pakete: `python3` mit `ansible-core` (2.22.0; über `pip`), `pywinrm`, `yamllint`, Sammlung `ansible.windows`.

## Hinweise

- Alle Namen, Adressen und Kennwörter sind erfunden; Kennwörter sind Übungswerte.
- Die Skripte arbeiten nur unter `/tmp/p21` und räumen am Ende auf.
- Die Ausgaben hängen von der Version von `ansible-core` ab (getestet: 2.22.0).

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
