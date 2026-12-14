# Übung Modul 13: Git, Projektstruktur, pyproject.toml

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Ein Projekt im src-Layout aufbauen und als Paket starten.
- Eine `pyproject.toml` lesen und Syntaxfehler erkennen.
- Mit `.gitignore` Dateien ausschließen und Ausnahmen setzen.
- Versionen in Datei und Tag abgleichen.

## Voraussetzungen

Git ab 2.32, Module 03 bis 12; Git-Grundlagen (Git-Skript Module 01 bis 03). Skript Modul 13.

## Hintergrund

Ein Projekt ist mehr als ein Skript: Es hat eine **Struktur** (Paket unter `src/`), eine **Beschreibung** (`pyproject.toml`) und eine **Versionsverwaltung** (Git mit `.gitignore`, Tags für Releases). Die Version soll an einer Stelle gepflegt oder zumindest automatisch abgeglichen werden.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **src-Layout** | Paket liegt unter `src/` statt im Projektstamm |
| **`pyproject.toml`** | Projektbeschreibung und Werkzeugkonfiguration |
| **TOML** | Konfigurationsformat mit Abschnitten und Werten |
| **`.gitignore`** | Muster für Dateien, die Git ignoriert |
| **Tag** | dauerhafter Name für einen Commit, etwa `v0.2.0` |

## Material

Wie in Modul 01, dazu Git. Die Aufgaben bauen aufeinander auf.

## Aufgabe

### Aufgabe 1: Paket im src-Layout

Baue und starte das Paket `zeilen`.

### Aufgabe 2: TOML prüfen

Lies die Projektdatei und provoziere Fehler.

### Aufgabe 3: `.gitignore`

Prüfe, was ignoriert wird.

### Aufgabe 4: Version und Tag

Gleiche Versionen ab.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen. `pip install` des Pakets wurde **nicht** ausgeführt (das Paket läuft über `PYTHONPATH=src`); `python -m build` und ein Upload wurden nicht benutzt.*

### Vorbereitung

```bash
mkdir -p ~/uebung13 && cd ~/uebung13
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung13`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Ein Paket im src-Layout

Das Paket `zeilen` liegt unter `src/`. So wird zwangsläufig das installierte (oder per `PYTHONPATH` bereitgestellte) Paket getestet und nicht zufällig der Ordner im Arbeitsverzeichnis. Das Paket wird hier **nicht installiert**; `PYTHONPATH=src` genügt zum Ausprobieren.

Speichere als `zeilen/pyproject.toml`:

```toml
[build-system]
requires = ["setuptools>=68"]
build-backend = "setuptools.build_meta"

[project]
name = "zeilen"
version = "0.1.0"
description = "Zählt Zeilen, Wörter und Zeichen"
requires-python = ">=3.10"

[project.scripts]
zeilen = "zeilen.cli:main"
```

Speichere als `zeilen/src/zeilen/__init__.py`:

```python
__version__ = "0.1.0"
```

Speichere als `zeilen/src/zeilen/core.py`:

```python
from pathlib import Path


def zaehle(pfad):
    text = Path(pfad).read_text(encoding="utf-8")
    return len(text.splitlines()), len(text.split()), len(text)
```

Speichere als `zeilen/src/zeilen/cli.py`:

```python
import argparse

from .core import zaehle


def main(argv=None):
    p = argparse.ArgumentParser(prog="zeilen", description="Zählt Zeilen, Wörter und Zeichen.")
    p.add_argument("datei")
    a = p.parse_args(argv)
    z, w, c = zaehle(a.datei)
    print(f"{z} {w} {c}")
    return 0
```

Speichere als `zeilen/src/zeilen/__main__.py`:

```python
import sys

from .cli import main

sys.exit(main())
```

Starte:

```bash
printf 'eins zwei\ndrei\n' > t.txt
cd zeilen
PYTHONPATH=src python3 -m zeilen ../t.txt
PYTHONPATH=src python3 -c "import zeilen; print(zeilen.__version__)"
python3 src/zeilen/cli.py ../t.txt
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
2 3 15
0.1.0
Traceback (most recent call last):
  File "~/uebung13/zeilen/src/zeilen/cli.py", line 3, in <module>
    from .core import zaehle
ImportError: attempted relative import with no known parent package
```

*Kontrolle:* Du erklärst, warum der letzte Aufruf scheitert (relative Importe funktionieren nur im Paket) und was der Punkt in `from .core import zaehle` bedeutet.

### Aufgabe 2: `pyproject.toml` lesen und Fehler finden

`tomllib` (Standardbibliothek ab Python 3.11) liest TOML. Prüfe die Datei und sieh dir an, wie ein typischer Fehler gemeldet wird.

Speichere als `a2.py`:

```python
import tomllib

with open("zeilen/pyproject.toml", "rb") as f:
    d = tomllib.load(f)
print(d["project"]["name"], d["project"]["version"], d["project"]["scripts"])

for kaputt in ["name = mein tool\n", "requires = setuptools\n", 'version = "1.0"\nversion = "2.0"\n']:
    try:
        tomllib.loads(kaputt)
    except tomllib.TOMLDecodeError as e:
        print("TOML-Fehler:", e)
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
zeilen 0.1.0 {'zeilen': 'zeilen.cli:main'}
TOML-Fehler: Invalid value (at line 1, column 8)
TOML-Fehler: Invalid value (at line 1, column 12)
TOML-Fehler: Cannot overwrite a value (at line 2, column 16)
```

*Kontrolle:* Du nennst, was in TOML Text von Zahlen unterscheidet (Anführungszeichen) und warum doppelte Schlüssel nicht erlaubt sind.

### Aufgabe 3: `.gitignore` prüfen

Welche Dateien ignoriert Git, welche bleiben sichtbar? `git check-ignore` beantwortet das ohne Commit. Beachte die Ausnahme mit `!`.

Speichere als `proj/.gitignore`:

```text
.env
.venv/
__pycache__/
*.bak
!config.example.env
```

Starte:

```bash
cd proj && git init -q . 2>/dev/null
mkdir -p .venv/bin src/paket/__pycache__ daten
touch .env config.example.env notizen.bak .venv/bin/python src/paket/__pycache__/m.cpython-313.pyc daten/export.csv
for f in .env config.example.env notizen.bak .venv/bin/python src/paket/__pycache__/m.cpython-313.pyc daten/export.csv; do
  if git check-ignore -q "$f"; then echo "ignoriert: $f"; else echo "verfolgt:   $f"; fi
done
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
ignoriert: .env
verfolgt:   config.example.env
ignoriert: notizen.bak
ignoriert: .venv/bin/python
ignoriert: src/paket/__pycache__/m.cpython-313.pyc
verfolgt:   daten/export.csv
```

*Kontrolle:* Du erklärst, warum `.env` ignoriert, aber `config.example.env` mit aufgenommen wird und warum `*.py` in einer `.gitignore` ein Fehler wäre.

### Aufgabe 4: Version erhöhen und taggen

Die Version steht an zwei Stellen (`pyproject.toml` und `__init__.py`) und im Tag. Ein kleines Skript prüft, dass alle drei übereinstimmen. Die Git-Identität dieser Übung liegt in einer eigenen Konfigurationsdatei.

Speichere als `zeilen/pruefe_version.py`:

```python
import re
import subprocess
import sys
import tomllib

with open("pyproject.toml", "rb") as f:
    v_toml = tomllib.load(f)["project"]["version"]
v_modul = re.search(r'__version__ = "([^"]+)"', open("src/zeilen/__init__.py", encoding="utf-8").read()).group(1)
tag = subprocess.run(["git", "describe", "--tags", "--abbrev=0"], capture_output=True, text=True).stdout.strip().lstrip("v")
print("pyproject:", v_toml, "| Modul:", v_modul, "| Tag:", tag)
sys.exit(0 if v_toml == v_modul == tag else 1)
```

Starte:

```bash
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
cd zeilen
git init -q .
printf '__pycache__/\n.venv/\n' > .gitignore
git add . && git commit -q -m "Version 0.1.0" && git tag -a v0.1.0 -m "0.1.0"
sed -i 's/0.1.0/0.2.0/' pyproject.toml src/zeilen/__init__.py
git commit -q -am "Version 0.2.0" && git tag -a v0.2.0 -m "0.2.0"
python3 pruefe_version.py; echo "Code: $?"
sed -i 's/0.2.0/0.3.0/' pyproject.toml
python3 pruefe_version.py; echo "Code: $?"
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
pyproject: 0.2.0 | Modul: 0.2.0 | Tag: 0.2.0
Code: 0
pyproject: 0.3.0 | Modul: 0.2.0 | Tag: 0.2.0
Code: 1
```

*Kontrolle:* Du erklärst, warum man Versionsnummern prüft, bevor man veröffentlicht (ein Release mit uneinheitlicher Version ist schwer zu rückverfolgen).

## Hinweise

- Das Paket wird nicht mit `pip install` installiert; das braucht Netz für den Build-Backend und wurde hier nicht ausgeführt. Die Datei `pyproject.toml` ist nur mit `tomllib` geprüft, nicht mit einem Build.
- Ein `__pycache__`-Ordner entsteht beim Ausführen; er gehört in die `.gitignore`.
- Die Meldungen von `tomllib` hängen von der Python-Version ab.

## Kontrollfragen

1. Warum liegt das Paket im Verzeichnis `src`?
2. Was bedeutet der Punkt in `from .core import zaehle`?
3. Wozu dient `!` in einer `.gitignore`?
4. Wie unterscheidet sich ein annotierter von einem leichten Tag?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `2 3 15`, danach `0.1.0`; der letzte Aufruf endet mit `ImportError` (relativer Import ohne Paket).

**Aufgabe 2:** Die Projektdatei liefert `zeilen 0.1.0` und das Skript-Dictionary; alle drei Fehlertexte nennen Zeile und Spalte; der dritte meldet `Cannot overwrite a value` (doppelter Schlüssel).

**Aufgabe 3:** `.env`, `.venv/bin/python`, `__pycache__`-Datei und `notizen.bak` werden ignoriert; `config.example.env` und `daten/export.csv` bleiben sichtbar.

**Aufgabe 4:** Alle drei Versionen stimmen überein (Code 0); nach der Änderung nur in `pyproject.toml` Code 1.

**Kontrollfragen:** (1) Damit nicht zufällig der Ordner im Arbeitsverzeichnis getestet wird. (2) Ein relativer Import aus demselben Paket. (3) Es nimmt eine Datei von einer Ausschlussregel aus. (4) Der annotierte Tag ist ein eigenes Objekt mit Nachricht, der leichte nur ein Zeiger.

</details>

## Erweiterungen

- Lies die Version dynamisch aus `__init__.py` (Setuptools-Option `dynamic`; nicht ausgeführt).
- Richte einen `pre-commit`-Hook ein, der `pruefe_version.py` aufruft (siehe Git-Skript, Modul 09).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 13.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
