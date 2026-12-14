# Übung Modul 05: subprocess und argparse

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Externe Programme ohne Shell starten und alle Fehlerwege abfangen.
- Ein Kommandozeilenprogramm mit Optionen und Unterbefehlen bauen.
- Rückgabecodes bewusst setzen und auswerten.
- Das Einschleusen von Befehlen (Injection) vermeiden.

## Voraussetzungen

Module 03 und 04. Linux-Programme `find`, `ls`, `sleep`, `touch`. Skript Modul 05.

## Hintergrund

`subprocess.run()` startet ein Programm. Übergibst du den Befehl als **Liste**, läuft er ohne Shell; Sonderzeichen in Daten bleiben Daten. Der **Rückgabecode** 0 heißt Erfolg, alles andere Fehler; `argparse` baut daraus Programme, die sich wie Linux-Werkzeuge verhalten (Optionen, Hilfe, Fehlermeldung mit Code 2). Ein gutes Werkzeug meldet Ergebnis über Text **und** Rückgabecode.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Rückgabecode** | Zahl 0 bis 255, die ein Programm beim Ende meldet |
| **`shell=True`** | führt den Befehlstext in einer Shell aus (riskant bei fremden Eingaben) |
| **`capture_output`** | fängt Ausgabe und Fehlerausgabe ab |
| **Unterbefehl** | Teilbefehl wie bei `git commit` |
| **`stderr`** | Kanal für Fehlermeldungen |

## Material

Linux-Terminal. Beispieldateien legen die Aufgaben selbst an.

## Aufgabe

### Aufgabe 1: Befehle sicher starten

Fange alle Fehlerwege eines Aufrufs ab.

### Aufgabe 2: Kommandozeilenprogramm

Zähle Zeilen und Wörter mit Optionen.

### Aufgabe 3: `find` aufrufen

Suche Dateien ohne Shell.

### Aufgabe 4: Prüfwerkzeug

Setze Rückgabecodes bewusst.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung05 && cd ~/uebung05
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung05`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Befehle sicher starten

Die Funktion `starte` führt einen Befehl **ohne Shell** aus und gibt immer ein Tupel `(code, stdout, stderr)` zurück, auch bei Startfehlern und Zeitüberschreitung.

Speichere als `a1.py`:

```python
import subprocess


def starte(befehl, limit=5):
    try:
        r = subprocess.run(befehl, capture_output=True, text=True, timeout=limit)
    except FileNotFoundError:
        return (127, "", f"Programm nicht gefunden: {befehl[0]}")
    except subprocess.TimeoutExpired:
        return (124, "", f"Zeitlimit von {limit} s überschritten")
    return (r.returncode, r.stdout, r.stderr)


print(starte(["echo", "hallo"]))
print(starte(["ls", "/gibt/es/nicht"])[0])
print(starte(["gibtesnicht"]))
print(starte(["sleep", "3"], limit=1))
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
(0, 'hallo\n', '')
2
(127, '', 'Programm nicht gefunden: gibtesnicht')
(124, '', 'Zeitlimit von 1 s überschritten')
```

*Kontrolle:* Du nennst die drei Wege des Scheiterns (Programm fehlt, Zeitlimit, Rückgabecode ungleich 0) und erklärst, warum man den Befehl als Liste übergibt (keine Shell, keine Einschleusung).

### Aufgabe 2: Ein Kommandozeilenprogramm mit argparse

`zaehle` arbeitet wie ein kleines `wc`: Es zählt Zeilen und/oder Wörter in mehreren Dateien. Fehlende Dateien werden gemeldet, ohne abzubrechen.

Speichere als `a2.py`:

```python
import argparse
import sys

p = argparse.ArgumentParser(prog="zaehle", description="Zählt Zeilen und Wörter.")
p.add_argument("dateien", nargs="+")
p.add_argument("-l", "--zeilen", action="store_true")
p.add_argument("-w", "--woerter", action="store_true")
a = p.parse_args()
beide = not a.zeilen and not a.woerter
for name in a.dateien:
    try:
        with open(name, encoding="utf-8") as f:
            text = f.read()
    except OSError as e:
        print(f"zaehle: {name}: {e.strerror}", file=sys.stderr)
        continue
    teile = []
    if a.zeilen or beide:
        teile.append(f"{len(text.splitlines())} Zeilen")
    if a.woerter or beide:
        teile.append(f"{len(text.split())} Wörter")
    print(f"{name}: " + ", ".join(teile))
```

Starte:

```bash
printf 'eins zwei\ndrei\n' > t1.txt
python3 a2.py t1.txt
python3 a2.py -l t1.txt fehlt.txt
python3 a2.py
echo "Rückgabecode: $?"
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
t1.txt: 2 Zeilen, 3 Wörter
t1.txt: 2 Zeilen
zaehle: fehlt.txt: No such file or directory
usage: zaehle [-h] [-l] [-w] dateien [dateien ...]
zaehle: error: the following arguments are required: dateien
Rückgabecode: 2
```

*Kontrolle:* Du erklärst, was `nargs="+"` und `action="store_true"` bewirken und warum ein Aufruf ohne Datei mit Rückgabecode 2 endet.

### Aufgabe 3: `find` ohne Shell

Eine Funktion ruft das Programm `find` auf und liefert eine sortierte Liste. Der Suchbegriff wird als Argument übergeben, nicht in einen Befehlstext eingebaut.

Speichere als `a3.py`:

```python
import subprocess


def finde(basis, muster):
    r = subprocess.run(["find", basis, "-type", "f", "-name", muster], capture_output=True, text=True, check=True)
    return sorted(r.stdout.splitlines())


print(finde("proben", "*.log"))
print(finde("proben", "*.xyz"))
```

Starte:

```bash
mkdir -p proben/a proben/b && touch proben/a/x.log proben/b/y.log proben/b/z.txt
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
['proben/a/x.log', 'proben/b/y.log']
[]
```

*Kontrolle:* Du erklärst, was bei einem Muster wie `*.log; rm -rf /` mit `shell=True` passieren könnte und warum die Listenform das verhindert.

### Aufgabe 4: Prüfwerkzeug mit Unterbefehl und Rückgabecodes

`altercheck datei PFAD --max-alter TAGE` prüft, ob eine Datei existiert und jung genug ist. Der Rückgabecode sagt dem aufrufenden Skript oder Monitoring, was los ist: 0 ok, 1 zu alt, 2 fehlt.

Speichere als `a4.py`:

```python
import argparse
import sys
import time
from pathlib import Path

p = argparse.ArgumentParser(prog="altercheck")
sub = p.add_subparsers(dest="befehl", required=True)
d = sub.add_parser("datei")
d.add_argument("pfad")
d.add_argument("--max-alter", type=float, required=True, help="erlaubtes Alter in Tagen")
a = p.parse_args()
pfad = Path(a.pfad)
if not pfad.exists():
    print(f"FEHLT: {pfad}")
    sys.exit(2)
alter = (time.time() - pfad.stat().st_mtime) / 86400
if alter > a.max_alter:
    print(f"ZU ALT: {pfad} ({alter:.1f} Tage, erlaubt {a.max_alter:g})")
    sys.exit(1)
print(f"OK: {pfad} ({alter:.1f} Tage)")
```

Starte:

```bash
touch neu.txt
touch -d '3 days ago' alt.txt
for f in neu.txt alt.txt fehlt.txt; do python3 a4.py datei $f --max-alter 1; echo "  Rückgabecode: $?"; done
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
OK: neu.txt (0.0 Tage)
  Rückgabecode: 0
ZU ALT: alt.txt (3.0 Tage, erlaubt 1)
  Rückgabecode: 1
FEHLT: fehlt.txt
  Rückgabecode: 2
```

*Kontrolle:* Du erklärst, wie ein Skript oder ein Monitoring den Rückgabecode auswertet (`$?`, `if python3 … ; then`).

## Hinweise

- Prüfe Rückgabecodes immer, entweder mit `check=True` oder mit einer eigenen Abfrage.
- `sleep` und `find` sind Linux-Programme; auf Windows laufen die Aufgaben 1 und 3 so nicht.
- Fehlermeldungen gehören nach `stderr`, Ergebnisse nach `stdout`.

## Kontrollfragen

1. Warum übergibt man den Befehl als Liste?
2. Welche drei Wege des Scheiterns hat `subprocess.run`?
3. Welchen Rückgabecode liefert `argparse` bei falscher Bedienung?
4. Wann ist `shell=True` gefährlich?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `(0, 'hallo\n', '')`, danach `2` für den fehlenden Pfad, `(127, …)` für das fehlende Programm und `(124, …)` bei der Zeitüberschreitung.

**Aufgabe 2:** `t1.txt: 2 Zeilen, 3 Wörter`; mit `-l` nur Zeilen und eine Fehlermeldung für `fehlt.txt`; ohne Argument Hilfe und Rückgabecode 2.

**Aufgabe 3:** `['proben/a/x.log', 'proben/b/y.log']` und eine leere Liste.

**Aufgabe 4:** `neu.txt` ok (0), `alt.txt` zu alt (1), `fehlt.txt` fehlt (2).

**Kontrollfragen:** (1) Keine Shell, keine Einschleusung. (2) Programm fehlt, Zeitlimit, Rückgabecode ungleich 0. (3) 2. (4) Wenn fremde Eingaben im Befehlstext landen.

</details>

## Erweiterungen

- Ergänze `altercheck` um den Unterbefehl `verzeichnis`, der die jüngste Datei eines Ordners prüft.
- Schreibe Tests für `starte` mit Attrappen (siehe Modul 14).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 05.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
