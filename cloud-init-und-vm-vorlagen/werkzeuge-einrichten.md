# Werkzeuge einrichten (P23)

*Erstellt am 18.12.2026. Die Skripte wurden im Container ausgeführt; keine VM wurde gestartet.*

## Was du brauchst

| Was | Wofür |
|---|---|
| Ubuntu 24.04 (VM oder WSL) mit `bash` und `python3` | alle Skripte |
| `cloud-init` (Version 26.2 im Test), `cloud-image-utils` (`cloud-localds`), `genisoimage` (`isoinfo`), `qemu-utils` (`qemu-img`), `libxml2-utils` (`xmllint`) | Module 1 bis 8 |
| `python-hcl2` (pip) | Modul 7 |

Installation unter Ubuntu: `sudo apt install cloud-init cloud-image-utils genisoimage qemu-utils libxml2-utils`, dazu `pip install python-hcl2`. **Installiere cloud-init nicht auf einem Rechner, dessen Dienste du nicht verändern willst**: Das Paket bringt Dienstdateien mit, die Skripte rufen aber nur `cloud-init schema` und `cloud-init devel` auf.

## Aufräumen

Die Skripte arbeiten unter einem temporären Verzeichnis und löschen es am Ende; prüfe, dass keine Testabbilder zurückbleiben.
