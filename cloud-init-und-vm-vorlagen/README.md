# cloud-init und VM-Vorlagen (P23)

Übungsreihe zu cloud-init und VM-Vorlagen: Konzept der Vorlagen (Golden Image), cloud-init mit user-data und Netzwerkkonfiguration, Seed-Medium (NoCloud), Abbildformate für Hyper-V, Proxmox und Cloud, Sysprep und Packer in Grundzügen sowie Wartung der Vorlagen. 8 Module, 100 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 2 (Vertiefung). Konfigurationsdateien und Werkzeuge werden echt geprüft; der Start einer VM wird nicht ausgeführt. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan P23 (Reihe „Lehrplan-Prompts“, Datei `P23-cloud-init-und-vm-vorlagen.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt:** `cloud-init` 26.2 (`schema`, `devel render`, `devel net-convert`, `devel make-mime`), `cloud-localds`, `isoinfo`, `qemu-img`, `xmllint` und `python-hcl2`. **Nicht ausgeführt:** VM-Start mit cloud-init, Hyper-V, Proxmox, Cloud, Windows, Sysprep, Packer. Die Dokumentation wurde nicht gelesen. Die Ausgaben stehen in den Ordnern `beispiele/`. Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Eine Arbeitsplatz-VM `bau01` (Ubuntu) und ein Virtualisierungshost als Ziel unter **Hyper-V** (Lehrplan) am privaten Switch `Lab-Vorlagen` (`10.50.0.0/24`). Das Labor wurde **nicht** aufgebaut. Die Skripte brauchen die VMs nicht und arbeiten unter `/tmp/p23`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [Konzept der Vorlagen (Golden Image)](01-vorlagen-konzept/) | 7,5 h | Skript im Container ausgeführt (echtes qemu-img und sha256sum). |
| 02 | [cloud-init: Grundlagen und user-data](02-cloud-init-grundlagen/) | 10,5 h | Skript im Container ausgeführt (echtes cloud-init 26.2: schema, devel). |
| 03 | [user-data in der Praxis](03-user-data/) | 10,5 h | Skript im Container ausgeführt (echtes cloud-init schema). |
| 04 | [Netzwerkkonfiguration mit cloud-init](04-netzwerkkonfiguration/) | 9 h | Skript im Container ausgeführt (echtes cloud-init schema und net-convert). |
| 05 | [Seed-Medium (NoCloud)](05-seed-medium/) | 9 h | Skript im Container ausgeführt (echtes cloud-localds, isoinfo, cloud-init schema). |
| 06 | [Vorlagenformate für Hyper-V, Proxmox und Cloud](06-vorlagenformate/) | 9 h | Skript im Container ausgeführt (echtes qemu-img). |
| 07 | [Sysprep für Windows und Packer in Grundzügen](07-sysprep-und-packer/) (Priorität 2) | 9 h | Skript im Container ausgeführt (xmllint, HCL-Parser echt); Sysprep, Windows, Packer nicht ausgeführt. |
| 08 | [Wartung von Vorlagen und Abschlussprojekt](08-wartung-und-abschluss/) | 10,5 h | Skript im Container ausgeführt (Dateioperationen auf nachgebautem Baum; qemu-img, cloud-init echt). |

Summe 75 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): benötigte Werkzeuge für das Labor.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“ mit der Kennzeichnung ausgeführt oder nicht ausgeführt je Aufgabe.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein; `run_all.sh` führt alle aus. Benötigte Pakete (Ubuntu): `cloud-init`, `cloud-image-utils`, `genisoimage`, `qemu-utils`, `libxml2-utils`, `python3`; für Modul 7 zusätzlich `python-hcl2` (pip), für Modul 3 `python3-yaml`.

## Hinweise

- Alle Namen, Adressen und Schlüssel sind erfunden; der SSH-Schlüssel der Beispiele ist nur zur Übung.
- Die Skripte arbeiten nur unter `/tmp/p23` und räumen am Ende auf; das Verallgemeinerungsskript nie auf einem laufenden System ausführen.
- Die Ausgaben hängen von den Versionen der Werkzeuge ab (getestet: cloud-init 26.2).

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
