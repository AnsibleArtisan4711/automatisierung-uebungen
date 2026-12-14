# Übung Modul 07: Module, venv und pip, JSON, YAML, CSV

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Ein eigenes Paket bauen und als Programm starten.
- Eine virtuelle Umgebung anlegen und prüfen.
- CSV-Dateien mit Sonderformat zuverlässig lesen.
- YAML sicher laden und Fehler verständlich melden.

## Voraussetzungen

Module 03 bis 06; PyYAML (`python3 -c "import yaml"`). Skript Modul 07.

## Hintergrund

Ein **Modul** ist eine Python-Datei, ein **Paket** ein Ordner mit `__init__.py`. Eine **virtuelle Umgebung** gibt jedem Projekt seine eigenen Pakete. Konfigurations- und Austauschformate haben Fallen: CSV kennt viele Trennzeichen und Kodierungen, YAML wandelt Texte in Werte um (`NO` wird `False`), JSON ist streng und einfach. Lade fremde Daten immer mit den sicheren Funktionen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Paket** | Ordner mit `__init__.py`, der Module bündelt |
| **`venv`** | virtuelle Umgebung für Projektpakete |
| **BOM** | unsichtbare Markierung am Dateianfang (Byte Order Mark) |
| **`safe_load`** | YAML laden, ohne beliebige Objekte zu erzeugen |
| **`__main__.py`** | Einstiegspunkt für `python -m paket` |

## Material

Wie in Modul 01.

## Aufgabe

### Aufgabe 1: Ein eigenes Paket

Baue ein Paket und starte es mit `-m`.

### Aufgabe 2: Virtuelle Umgebung

Lege eine venv an und prüfe sie.

### Aufgabe 3: CSV mit BOM

Lies eine Tabelle aus einer Tabellenkalkulation.

### Aufgabe 4: YAML

Lade YAML sicher und übersetze Fehler.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen. `pip install` aus dem Netz wurde **nicht** ausgeführt; die virtuelle Umgebung und die Konfigurationsdateien wurden geprüft.*

### Vorbereitung

```bash
mkdir -p ~/uebung07 && cd ~/uebung07
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung07`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Ein eigenes Paket

Ein Paket ist ein Ordner mit `__init__.py`. Mit `__main__.py` lässt es sich als Programm starten (`python3 -m zahlen`).

Speichere als `zahlen/__init__.py`:

```python
"""Kleines Beispielpaket."""
```

Speichere als `zahlen/rechnen.py`:

```python
def addiere(a, b):
    return a + b


if __name__ == "__main__":
    print("rechnen.py direkt gestartet")
```

Speichere als `zahlen/__main__.py`:

```python
import sys

from .rechnen import addiere

a, b = float(sys.argv[1]), float(sys.argv[2])
print(f"{a:g} + {b:g} = {addiere(a, b):g}")
```

Starte:

```bash
python3 -m zahlen 2 3.5
python3 -c "import zahlen.rechnen as r; print(r.__name__, r.addiere(1, 2))"
python3 zahlen/rechnen.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
2 + 3.5 = 5.5
zahlen.rechnen 3
rechnen.py direkt gestartet
```

*Kontrolle:* Du erklärst `__name__`: `__main__` beim direkten Start, der Modulname beim Import.

### Aufgabe 2: Virtuelle Umgebung

Eine virtuelle Umgebung hält die Pakete eines Projekts getrennt vom System. Sie entsteht mit `python3 -m venv`; das System wird nicht verändert.

Speichere als `a2.py`:

```python
import importlib.metadata as m
import sys

print("in venv:", sys.prefix != sys.base_prefix)
print("Pakete:", sorted(d.metadata["Name"] for d in m.distributions()))
```

Starte:

```bash
python3 -m venv .venv
.venv/bin/python a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
in venv: True
Pakete: ['pip']
```

Eine Installation mit `.venv/bin/python -m pip install paket` bräuchte Netz und wurde hier **nicht** ausgeführt. Unter Debian und Ubuntu meldet `pip install` ohne venv `externally-managed-environment`; das wurde im Container nicht nachgestellt.

*Kontrolle:* Du erklärst, warum man `python -m pip` statt `pip` schreibt (derselbe Interpreter wie dein Skript).

### Aufgabe 3: CSV mit Semikolon, Komma und BOM

Eine Tabellenkalkulation exportiert mit Semikolon, Dezimalkomma und einem unsichtbaren BOM am Anfang. `utf-8-sig` entfernt das BOM.

Speichere als `a3.py`:

```python
import csv
import io


def lies_preise(daten):
    text = daten.decode("utf-8-sig")
    leser = csv.DictReader(io.StringIO(text), delimiter=";")
    return [{"artikel": z["Artikel"], "preis": float(z["Preis"].replace(",", "."))} for z in leser]


daten = "\ufeffArtikel;Preis\nKabel;4,50\nSwitch;129,90\n".encode("utf-8")
print(lies_preise(daten))
print(daten[:5])
```

Starte:

```bash
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
[{'artikel': 'Kabel', 'preis': 4.5}, {'artikel': 'Switch', 'preis': 129.9}]
b'\xef\xbb\xbfAr'
```

*Kontrolle:* Du erklärst, was passiert, wenn du mit `utf-8` statt `utf-8-sig` dekodierst (der Spaltenname lautet dann `\ufeffArtikel`).

### Aufgabe 4: YAML sicher lesen

`safe_load` liest nur einfache Datentypen. Fehler werden in eine eigene Ausnahme mit Datei, Zeile und Spalte übersetzt. Beachte auch das „Norwegen-Problem“ von YAML 1.1.

Speichere als `a4.py`:

```python
import yaml


class ConfigFehler(Exception):
    pass


def lade_yaml(text, name):
    try:
        return yaml.safe_load(text)
    except yaml.YAMLError as e:
        m = getattr(e, "problem_mark", None)
        ort = f"{name}, Zeile {m.line + 1}, Spalte {m.column + 1}" if m else name
        raise ConfigFehler(f"YAML-Fehler in {ort}") from e


print(lade_yaml("server: web01\nports: [22, 80]\n", "ok.yaml"))
print(lade_yaml("land: NO\nan: yes\nnr: 010\n", "norwegen.yaml"))
try:
    lade_yaml("a: [1, 2\nb: 3\n", "kaputt.yaml")
except ConfigFehler as e:
    print(e)
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
{'server': 'web01', 'ports': [22, 80]}
{'land': False, 'an': True, 'nr': 8}
YAML-Fehler in kaputt.yaml, Zeile 2, Spalte 2
```

*Kontrolle:* Du erklärst das Norwegen-Problem (`NO` wird zu `False`; Texte mit Anführungszeichen schreiben) und warum `yaml.load` ohne `Loader` gefährlich ist (kann Python-Objekte erzeugen).

## Hinweise

- Das Anlegen einer venv ist offline möglich; das Installieren von Paketen braucht Netz und wurde hier nicht ausgeführt.
- Der YAML-Fehlertext stammt von PyYAML; Zeilen- und Spaltenangabe stehen im `problem_mark`.
- Die Ausgabe zu `Pakete:` kann bei dir leicht abweichen, wenn dein Python weitere Pakete in die venv legt.

## Kontrollfragen

1. Worin unterscheiden sich Modul, Paket und Skript?
2. Was enthält `__name__` bei einem Import?
3. Wann wählst du JSON, YAML, TOML oder CSV?
4. Was ist das Norwegen-Problem?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `2 + 3.5 = 5.5`; beim Import `zahlen.rechnen 3`; beim direkten Start `rechnen.py direkt gestartet`.

**Aufgabe 2:** `in venv: True` und nur `pip` als Paket.

**Aufgabe 3:** Zwei Datensätze mit Preisen als Kommazahlen; das BOM sind die Bytes `\xef\xbb\xbf`.

**Aufgabe 4:** `NO` wird `False`, `yes` wird `True`, `010` wird die Zahl 8 (Oktal in YAML 1.1); der kaputte Text führt zu einer `ConfigFehler`-Meldung mit Zeile und Spalte.

**Kontrollfragen:** (1) Modul: eine Datei; Paket: ein Ordner mit Modulen; Skript: eine direkt gestartete Datei. (2) Den Modulnamen. (3) JSON für Datenaustausch, YAML für lesbare Konfiguration, TOML für Projektdateien, CSV für Tabellen. (4) YAML 1.1 liest `NO` als Wahrheitswert.

</details>

## Erweiterungen

- Lies mit `tomllib` eine `pyproject.toml` (Modul 13).
- Schreibe eine Funktion, die die Preise als JSON ausgibt.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 07.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
