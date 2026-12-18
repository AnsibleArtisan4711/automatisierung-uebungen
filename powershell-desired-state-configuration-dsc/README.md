# PowerShell Desired State Configuration (DSC) (P24)

Übungsreihe zu PowerShell Desired State Configuration (DSC): Konzept deklarativer Konfiguration, Konfigurationen und Ressourcen, Local Configuration Manager, Push und Pull, eigene Ressourcen, Prüfen auf Abweichungen, Einordnung gegenüber Ansible und Gruppenrichtlinien. 8 Module, 100 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 2 (Vertiefung). PowerShell und DSC werden nicht ausgeführt; alles Gezeigte ist ein Lernmodell in Python. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan P24 (Reihe „Lehrplan-Prompts“, Datei `P24-powershell-desired-state-configuration-dsc.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt, PowerShell und DSC nicht.** Ein Lernmodell in Python (`dscsim.py`) bildet Konfiguration, Kompilieren mit Prüfsumme, Ressourcen (Get/Test/Set), LCM, Push/Pull und Drift ab. PowerShell-Beispiele sind Text ohne Syntaxprüfung. **Stand der DSC-Versionen (20.11.2026):** nach Suchauszügen von Microsoft Learn, nicht vollständig gelesen; Zukunft und Supportzeiträume nicht bestätigt. Die Ausgaben stehen in den Ordnern `beispiele/`. Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Zwei Windows-Server-VMs `dsc01` (Pull-Server und Ziel) und `dsc02` (Ziel) unter **Hyper-V** (Lehrplan) am privaten Switch `Lab-DSC` (`10.60.0.0/24`). Das Labor wurde **nicht** aufgebaut. Die Skripte brauchen die VMs nicht und arbeiten unter `/tmp/p24`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [Konzept der deklarativen Konfiguration](01-konzept-deklarativ/) | 9 h | Skript im Container ausgeführt (Modell dscsim.py); DSC und PowerShell nicht ausgeführt. |
| 02 | [Konfigurationen und Ressourcen](02-konfigurationen-und-ressourcen/) | 10,5 h | Skript im Container ausgeführt (Modell dscsim.py). |
| 03 | [Local Configuration Manager (LCM)](03-lcm/) | 9 h | Skript im Container ausgeführt (Modell dscsim.py). |
| 04 | [Push und Pull](04-push-und-pull/) | 10,5 h | Skript im Container ausgeführt (Modell dscsim.py). |
| 05 | [Eigene Ressourcen](05-eigene-ressourcen/) | 9 h | Skript im Container ausgeführt (Modell dscsim.py). |
| 06 | [Auf Abweichungen prüfen und korrigieren](06-abweichungen-pruefen/) | 10,5 h | Skript im Container ausgeführt (Modell dscsim.py). |
| 07 | [Einordnung gegenüber Ansible, Gruppenrichtlinien und Microsoft DSC 3](07-einordnung/) (Priorität 2) | 7,5 h | Skript im Container ausgeführt (YAML einlesen; Vergleich ist Text). |
| 08 | [Abschlussprojekt](08-abschluss/) | 9 h | Skript im Container ausgeführt (Modell dscsim.py). |

Summe 75 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): benötigte Werkzeuge und Regeln für das Labor.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“ mit der Kennzeichnung ausgeführt oder nicht ausgeführt je Aufgabe.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein; `dscsim.py` (Modell) liegt im Kursordner. Benötigt: `python3` und PyYAML (`python3-yaml`).

## Hinweise

- Alle Namen und Adressen sind erfunden.
- Die Skripte arbeiten nur unter `/tmp/p24` und räumen am Ende auf.
- Die Ausgaben stammen vom Modell `dscsim.py`, nicht von DSC; PowerShell-Texte sind nicht geprüft.

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
