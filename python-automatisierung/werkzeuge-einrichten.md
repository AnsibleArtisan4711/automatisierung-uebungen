# Labor und Werkzeuge einrichten

*Erstellt am 14.12.2026. Getestet mit Python 3.13.18 unter Ubuntu 24.04 im Container.*

## Übungssystem

- Linux (Ubuntu 24.04 LTS oder ähnlich), WSL oder macOS; unter Windows ist das Vorgehen nicht getestet (Pfade und `bash`-Befehle weichen ab). **Python ab 3.11** (wegen `tomllib` in Modul 13; die meisten Aufgaben laufen ab 3.10).
- Ein normaler Benutzer, ein Texteditor und ein Terminal.

## Pakete

| Werkzeug | Gebraucht in | Hinweis |
|---|---|---|
| `python3` | alle Module | `python3 --version` |
| `requests` | 10, 12 | `python3 -m pip install requests` in einer virtuellen Umgebung |
| `PyYAML` | 07 | Import `yaml` |
| `psutil` | 11 | |
| `pytest`, `mypy`, `ruff` | 14, 15 | |
| `paramiko` | 11 | nur Aufgabe 3, **nicht ausgeführt** |
| `git`, `bash`, `diff`, `sed` | 13, 15 und einzelne Aufgaben | Standardwerkzeuge |

Installation unter Debian und Ubuntu zum Beispiel mit `sudo apt install python3 python3-venv python3-pip git`; Python-Pakete installierst du in einer virtuellen Umgebung (`python3 -m venv .venv`, `.venv/bin/python -m pip install ...`), nicht systemweit.

## Vorgehen

1. Jede Übung beginnt mit einer **Vorbereitung**: Sie legt `~/uebungNN` an und arbeitet nur dort.
2. Alle Dateien einer Übung liegen in diesem Ordner; die Aufgaben bauen aufeinander auf.
3. Kein Modul braucht ein Konto oder echte Dienste. Netzwerkaufgaben laufen gegen einen lokalen Testserver.

## Testdaten

Namen, Adressen (`example.invalid`, `192.0.2.x`), Token und Zugangsdaten sind erfunden.

## Aufräumen

`rm -r ~/uebungNN` für jedes Modul, das du ausprobiert hast. Virtuelle Umgebungen liegen im jeweiligen Übungsordner und verschwinden mit ihm.
