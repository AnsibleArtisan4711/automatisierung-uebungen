# CI/CD mit GitLab und Jenkins (P65)

Übungsreihe zu CI/CD mit GitLab und Jenkins: Pipeline-Grundlagen, Git-Abläufe und Hooks, die Datei `.gitlab-ci.yml`, Variablen, Artefakte und Cache, Jenkinsfile im Überblick, Tests und Qualitätstore, Auslieferung mit Rückfall sowie Betrieb und Abschlussprojekt. 8 Module, 100 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 2 (Vertiefung). Praxisübungen mit Bash, Git und einem eigenen Lernläufer; GitLab und Jenkins werden nicht betrieben. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan P65 (Reihe „Lehrplan-Prompts“, Datei `P65-ci-cd-mit-gitlab-und-jenkins.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt, nicht in Hyper-V.** Die Skripte liefen mit Bash, Git und Python 3 unter Ubuntu 24.04; die Ausgaben stehen in den Ordnern `beispiele/`. Alle Daten sind erfunden. **GitLab, GitLab Runner und Jenkins wurden nicht ausgeführt**; der Läufer `runner.py` ist ein Modell, das Jenkinsfile eine Textdatei. Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Eine Linux-VM unter **Hyper-V** (Lehrplan): `ci01` (`10.65.0.2`, Debian oder Ubuntu) am privaten Switch `Lab-CICD` (`10.65.0.0/24`); optional `gitlab01` und `jenkins01`. Das Labor wurde **nicht** aufgebaut. Die Skripte arbeiten unter `/tmp/p65`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [Pipeline-Grundlagen](01-pipeline-grundlagen/) | 7,5 h | Skript im Container ausgeführt (Stufen simuliert). |
| 02 | [Git-Abläufe und Hooks](02-git-ablaeufe-und-hooks/) | 10,5 h | Skript im Container ausgeführt. |
| 03 | [Die Datei .gitlab-ci.yml](03-gitlab-ci-yml/) | 10,5 h | Skript im Container ausgeführt; Läufer ist ein Modell. |
| 04 | [Variablen, Artefakte und Cache](04-variablen-artefakte-und-cache/) | 9 h | Skript im Container ausgeführt; Läufer ist ein Modell. |
| 05 | [Jenkinsfile im Überblick](05-jenkinsfile-im-ueberblick/) (Priorität 2) | 9 h | Skript im Container ausgeführt; Jenkins nicht installiert. |
| 06 | [Tests und Qualitätstore](06-tests-und-qualitaetstore/) | 10,5 h | Skript im Container ausgeführt. |
| 07 | [Auslieferung und Rückfall](07-auslieferung-und-rueckfall/) | 9 h | Skript im Container ausgeführt. |
| 08 | [Betrieb und Abschlussprojekt](08-betrieb-und-abschlussprojekt/) | 9 h | Skript im Container ausgeführt; Läufer ist ein Modell. |

Summe 75 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): Labor und Werkzeuge.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein; der Lernläufer `runner.py` liegt im Kursordner.

## Hinweise

- Die Skripte legen Dateien nur unter `/tmp/p65` an und räumen auf; Git nutzt eine eigene Konfigurationsdatei dort.
- `runner.py` ist ein Lernmodell und führt die Zeilen der `script`-Abschnitte mit `bash -c` aus. **Nur eigene, geprüfte YAML-Dateien ausführen.**
- Die Datei `Jenkinsfile.beispiel` wurde nicht mit Jenkins ausgeführt.

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
