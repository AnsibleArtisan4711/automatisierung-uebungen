# Übung Modul 06: Exceptions, logging, Exit-Codes

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Ausnahmen gezielt abfangen und in eigene Ausnahmen übersetzen.
- Die Reihenfolge von `try`, `except`, `else` und `finally` sicher anwenden.
- Logging mit Stufen und mehreren Zielen einrichten.
- Rückgabecodes für Monitoring und Skripte festlegen.

## Voraussetzungen

Module 03 bis 05. Skript Modul 06.

## Hintergrund

Eine **Ausnahme** unterbricht den normalen Ablauf, bis jemand sie abfängt. Gute Programme fangen nur das ab, was sie behandeln können, und melden den Rest mit Ursache. **Logging** trennt Meldungen nach Stufe (`DEBUG` bis `CRITICAL`) und Ziel (Konsole, Datei). Der **Rückgabecode** ist die Schnittstelle zu Shell, Cron und Monitoring: 0 heißt Erfolg.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Ausnahme** | Fehlerobjekt, das den Ablauf unterbricht |
| **`finally`** | Block, der immer läuft |
| **Handler** | Ziel eines Loggers (Konsole, Datei) |
| **Logstufe** | Wichtigkeit einer Meldung, `DEBUG` bis `CRITICAL` |
| **Exit-Code** | Zahl, die ein Prozess beim Ende meldet |

## Material

Wie in Modul 01.

## Aufgabe

### Aufgabe 1: Eigene Ausnahme

Übersetze Dateifehler in eine verständliche Ausnahme.

### Aufgabe 2: Ablauf von try/except

Sage die Reihenfolge der Blöcke voraus.

### Aufgabe 3: Logging

Protokolliere auf Konsole und in eine Datei.

### Aufgabe 4: Rückgabecodes

Melde Zustände über den Exit-Code.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung06 && cd ~/uebung06
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung06`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Eigene Ausnahme

`lies_zahl` übersetzt zwei technische Fehler in eine eigene Ausnahme mit verständlicher Meldung. `from e` bewahrt die Ursache.

Speichere als `a1.py`:

```python
class DateiFehler(Exception):
    pass


def lies_zahl(pfad):
    try:
        with open(pfad, encoding="utf-8") as f:
            return int(f.read().strip())
    except FileNotFoundError as e:
        raise DateiFehler(f"Datei fehlt: {pfad}") from e
    except ValueError as e:
        raise DateiFehler(f"Keine ganze Zahl in {pfad}") from e


for pfad in ["zahl.txt", "text.txt", "fehlt.txt"]:
    try:
        print(pfad, "->", lies_zahl(pfad))
    except DateiFehler as e:
        print(pfad, "-> DateiFehler:", e, "| Ursache:", type(e.__cause__).__name__)
```

Starte:

```bash
echo 42 > zahl.txt
echo abc > text.txt
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
zahl.txt -> 42
text.txt -> DateiFehler: Keine ganze Zahl in text.txt | Ursache: ValueError
fehlt.txt -> DateiFehler: Datei fehlt: fehlt.txt | Ursache: FileNotFoundError
```

*Kontrolle:* Du erklärst, warum ein nacktes `except:` schlecht ist (es fängt auch `KeyboardInterrupt` und versteckt Fehler).

### Aufgabe 2: Reihenfolge von try, except, else, finally

Sage voraus, was bei Erfolg, bei einem passenden Fehler und bei einem nicht passenden Fehler ausgegeben wird.

Speichere als `a2.py`:

```python
def versuch(wert):
    try:
        ergebnis = 10 / wert
    except ZeroDivisionError:
        print("  except")
    else:
        print("  else:", ergebnis)
    finally:
        print("  finally")


for w in (2, 0):
    print("Wert", w)
    versuch(w)
print("Wert 'x'")
try:
    versuch("x")
except TypeError as e:
    print("TypeError außen:", e)
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Wert 2
  else: 5.0
  finally
Wert 0
  except
  finally
Wert 'x'
  finally
TypeError außen: unsupported operand type(s) for /: 'int' and 'str'
```

*Kontrolle:* Du nennst: `finally` läuft immer, `else` nur ohne Fehler, und ein nicht passender Fehler wandert nach außen.

### Aufgabe 3: Logging mit zwei Zielen

Die Konsole zeigt je nach Schalter ab `INFO` oder ab `DEBUG`, die Datei immer alles. Das Format enthält hier keine Uhrzeit, damit die Ausgabe vergleichbar bleibt; im Alltag nimmst du `%(asctime)s` dazu.

Speichere als `a3.py`:

```python
import logging
import sys


def richte_logging_ein(logdatei, ausfuehrlich):
    log = logging.getLogger("tool")
    log.setLevel(logging.DEBUG)
    konsole = logging.StreamHandler(sys.stdout)
    konsole.setLevel(logging.DEBUG if ausfuehrlich else logging.INFO)
    konsole.setFormatter(logging.Formatter("%(levelname)s: %(message)s"))
    datei = logging.FileHandler(logdatei, encoding="utf-8")
    datei.setLevel(logging.DEBUG)
    datei.setFormatter(logging.Formatter("%(levelname)-8s %(name)s %(message)s"))
    log.addHandler(konsole)
    log.addHandler(datei)
    return log


log = richte_logging_ein("tool.log", ausfuehrlich=False)
log.debug("Detail %s", 1)
log.info("Start")
log.warning("Platte %d %% voll", 91)
print("--- Logdatei:")
print(open("tool.log", encoding="utf-8").read(), end="")
```

Starte:

```bash
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
INFO: Start
WARNING: Platte 91 % voll
--- Logdatei:
DEBUG    tool Detail 1
INFO     tool Start
WARNING  tool Platte 91 % voll
```

*Kontrolle:* Du erklärst, warum man `log.info("Datei %s", name)` schreibt statt eines f-Strings (der Text wird nur gebaut, wenn die Stufe aktiv ist) und was die Stufe `DEBUG` in der Datei, aber nicht auf der Konsole bewirkt.

### Aufgabe 4: Rückgabecodes

Ein Prüfprogramm meldet seinen Zustand über den Rückgabecode (0 ok, 1 Warnung, 2 kritisch, 3 unbekannt), wie es viele Monitoring-Werkzeuge erwarten.

Speichere als `a4.py`:

```python
import sys


def main():
    try:
        wert = int(sys.argv[1])
    except (IndexError, ValueError):
        print("UNBEKANNT: Aufruf a4.py PROZENT", file=sys.stderr)
        return 3
    if wert >= 90:
        print(f"KRITISCH: {wert} %")
        return 2
    if wert >= 80:
        print(f"WARNUNG: {wert} %")
        return 1
    print(f"OK: {wert} %")
    return 0


sys.exit(main())
```

Starte:

```bash
for a in 50 85 95 abc; do python3 a4.py $a; echo "  Code: $?"; done
python3 -c "import sys; sys.exit('Fehlertext')"; echo "  sys.exit(Text): $?"
python3 -c "import sys; sys.exit(256)"; echo "  sys.exit(256): $?"
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
OK: 50 %
  Code: 0
WARNUNG: 85 %
  Code: 1
KRITISCH: 95 %
  Code: 2
UNBEKANNT: Aufruf a4.py PROZENT
  Code: 3
Fehlertext
  sys.exit(Text): 1
  sys.exit(256): 0
```

*Kontrolle:* Du erklärst, warum `sys.exit(256)` den Code 0 ergibt (der Code hat nur 8 Bit) und was `sys.exit("Text")` tut (Text nach `stderr`, Code 1).

## Hinweise

- Fange so wenig wie möglich ab und so spezifisch wie möglich.
- Die Logdatei der dritten Aufgabe bleibt liegen; die Datei wird bei jedem Lauf angehängt.
- Monitoring-Werkzeuge erwarten oft genau die Codes 0 bis 3; prüfe, was dein Werkzeug will.

## Kontrollfragen

1. In welcher Reihenfolge laufen `try`, `except`, `else`, `finally` bei Erfolg?
2. Welche Stufen kennt `logging`, und welche gilt voreingestellt?
3. Was bewirkt `raise … from e`?
4. Welchen Code liefert eine nicht abgefangene Ausnahme?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `zahl.txt -> 42`; für `text.txt` und `fehlt.txt` je eine `DateiFehler`-Meldung mit der Ursache `ValueError` beziehungsweise `FileNotFoundError`.

**Aufgabe 2:** Bei 2: `else`, `finally`; bei 0: `except`, `finally`; bei `'x'`: `finally`, dann `TypeError` außen.

**Aufgabe 3:** Konsole ab `INFO`; die Datei zeigt auch die `DEBUG`-Zeile.

**Aufgabe 4:** Codes 0, 1, 2, 3; `sys.exit('Fehlertext')` ergibt 1, `sys.exit(256)` ergibt 0.

**Kontrollfragen:** (1) `try`, dann `else`, dann `finally`. (2) `DEBUG`, `INFO`, `WARNING`, `ERROR`, `CRITICAL`; voreingestellt `WARNING`. (3) Es setzt die ursprüngliche Ausnahme als Ursache. (4) 1.

</details>

## Erweiterungen

- Rotiere die Logdatei mit `logging.handlers.RotatingFileHandler`.
- Gib im Prüfprogramm Schwellen als Optionen vor (Modul 05).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 06.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
