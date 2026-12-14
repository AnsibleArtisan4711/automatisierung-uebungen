# Übung Modul 15: Abschlussprojekt, Review, Refactoring

| | |
|---|---|
| **Geschätzte Zeit** | 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Ein vorhandenes Skript kritisch lesen und Befunde ordnen.
- Ein Skript in Funktionen mit Kommandozeile und Rückgabecodes umbauen und das Verhalten vergleichen.
- Das Neue mit Tests absichern.
- Qualitätsprüfungen zu einer Schranke bündeln.

## Voraussetzungen

Module 03 bis 14; `ruff`, `mypy`, `pytest`. Skript Modul 15.

## Hintergrund

Ein Abschlussprojekt zeigt, was du gelernt hast: Es ist **lesbar**, **getestet** und **bedienbar**. Beim **Refactoring** änderst du die Struktur, nicht das Verhalten; dazu vergleichst du vorher und nachher. Bewusste Verhaltensänderungen (zum Beispiel ein Fehler, der nun behoben ist) benennst du ausdrücklich.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Review** | kritisches Lesen von Code durch dich oder andere |
| **Refactoring** | Umbau der Struktur ohne Änderung des Verhaltens |
| **`dataclass`** | Klasse für Daten mit wenig Schreibarbeit |
| **Qualitätsschranke** | Prüfungen, die vor einem Commit bestanden sein müssen |
| **Rückgabecode** | Zahl, mit der ein Programm Erfolg oder Fehler meldet |

## Material

Wie in Modul 01. Die Beispieldatei `df.txt` legt Aufgabe 1 an.

## Aufgabe

### Aufgabe 1: Review

Lies das alte Skript und führe es aus.

### Aufgabe 2: Refactoring

Baue es um und vergleiche.

### Aufgabe 3: Tests

Sichere das Verhalten ab.

### Aufgabe 4: Schranke

Bündle die Prüfungen.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen mit pytest, mypy und ruff aus dem Container.*

### Vorbereitung

```bash
mkdir -p ~/uebung15 && cd ~/uebung15
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung15`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Das alte Skript prüfen (Review)

Ein gewachsenes Skript prüft die Ausgabe von `df -P` auf volle Dateisysteme. Lies es kritisch, bevor du es anfasst: Was funktioniert, was ist riskant? Führe es mit der Beispieldatei aus.

Speichere als `df.txt`:

```text
Filesystem     1024-blocks      Used Available Capacity Mounted on
/dev/sda1         20511312  16409049   3037423      85% /
/dev/sda2        102400000  96000000   6400000      94% /daten
tmpfs              1024000         0   1024000       0% /dev/shm
/dev/sdb1         51200000  51200000         0     100% /mnt/Meine Daten
```

Speichere als `alt.py`:

```python
import sys
d = open("df.txt").read().split("\n")
for i in range(1, len(d)):
    x = d[i].split()
    if len(x) > 4:
        p = int(x[4][:-1])
        if p > 80:
            if p > 90:
                print("KRITISCH " + x[5] + " " + str(p))
            else:
                print("WARNUNG " + x[5] + " " + str(p))
```

Starte:

```bash
python3 alt.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
WARNUNG / 85
KRITISCH /daten 94
KRITISCH /mnt/Meine 100
```

Befunde beim Lesen: feste Dateiname im Code, ein Quelltext ohne Funktionen und ohne Tests, verschachtelte Bedingungen mit Zahlen im Code, keine Fehlerbehandlung (fehlende Datei), Rückgabecode immer 0. In der Ausgabe fällt außerdem ein **Fehler** auf: Der Einhängepunkt `/mnt/Meine Daten` erscheint nur als `/mnt/Meine`, weil der Name an Leerzeichen zerlegt wird.

*Kontrolle:* Du fasst die Befunde in einer Liste zusammen und ordnest sie nach Wichtigkeit (Fehler vor Stil).

### Aufgabe 2: Refactoring mit Funktionen und Kommandozeile

Das Programm wird in kleine Funktionen zerlegt (`parse_df`, `stufe`, `main`), bekommt Optionen, Fehlermeldungen und Rückgabecodes. **Refactoring heißt: gleiches Verhalten.** Deshalb vergleichst du die Ausgabe beider Fassungen.

Speichere als `diskwatch.py`:

```python
"""Prüft die Ausgabe von `df -P` auf volle Dateisysteme."""
import argparse
import sys
from dataclasses import dataclass


@dataclass
class Dateisystem:
    name: str
    prozent: int
    einhaengepunkt: str


def parse_df(text: str) -> list[Dateisystem]:
    ergebnis = []
    for zeile in text.strip().splitlines()[1:]:
        t = zeile.split()
        if len(t) < 6:
            continue
        ergebnis.append(Dateisystem(t[0], int(t[4].rstrip("%")), " ".join(t[5:])))
    return ergebnis


def stufe(prozent: int, warn: int = 80, krit: int = 90) -> str | None:
    if prozent > krit:
        return "KRITISCH"
    if prozent > warn:
        return "WARNUNG"
    return None


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(prog="diskwatch", description=__doc__)
    p.add_argument("datei", help="Datei mit der Ausgabe von df -P")
    p.add_argument("--warn", type=int, default=80)
    p.add_argument("--krit", type=int, default=90)
    a = p.parse_args(argv)
    try:
        with open(a.datei, encoding="utf-8") as f:
            text = f.read()
    except OSError as e:
        print(f"diskwatch: {a.datei}: {e.strerror}", file=sys.stderr)
        return 3
    code = 0
    for fs in parse_df(text):
        s = stufe(fs.prozent, a.warn, a.krit)
        if s:
            print(f"{s} {fs.einhaengepunkt} {fs.prozent}")
            code = max(code, 2 if s == "KRITISCH" else 1)
    return code


if __name__ == "__main__":
    sys.exit(main())
```

Starte:

```bash
python3 alt.py > alt.out
python3 diskwatch.py df.txt > neu.out; echo "Rückgabecode: $?"
diff alt.out neu.out
echo '--- Fehlerfall:'
python3 diskwatch.py fehlt.txt; echo "Rückgabecode: $?"
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Rückgabecode: 2
3c3
< KRITISCH /mnt/Meine 100
---
> KRITISCH /mnt/Meine Daten 100
--- Fehlerfall:
diskwatch: fehlt.txt: No such file or directory
Rückgabecode: 3
```

*Kontrolle:* Du nennst den einzigen Unterschied (`diff` zeigt nur die korrigierte Zeile mit dem Einhängepunkt) und die bewusst neuen Verhalten (Rückgabecode, Fehlermeldung).

### Aufgabe 3: Tests für das Neue

Die Tests halten das gewünschte Verhalten fest: Einhängepunkte mit Leerzeichen, die Grenzen der Stufen (80, 81, 90, 91) und die Rückgabecodes.

Speichere als `test_diskwatch.py`:

```python
import pytest

from diskwatch import main, parse_df, stufe

BEISPIEL = """Filesystem 1024-blocks Used Available Capacity Mounted on
/dev/sda1 100 85 15 85% /
/dev/sdb1 100 100 0 100% /mnt/Meine Daten
"""


def test_parse_df_leerzeichen():
    assert [f.einhaengepunkt for f in parse_df(BEISPIEL)] == ["/", "/mnt/Meine Daten"]


@pytest.mark.parametrize("prozent, erwartet", [(80, None), (81, "WARNUNG"), (90, "WARNUNG"), (91, "KRITISCH")])
def test_stufe(prozent, erwartet):
    assert stufe(prozent) == erwartet


def test_main_rueckgabecodes(tmp_path, capsys):
    datei = tmp_path / "df.txt"
    datei.write_text(BEISPIEL, encoding="utf-8")
    assert main([str(datei)]) == 2
    assert "KRITISCH /mnt/Meine Daten 100" in capsys.readouterr().out
    assert main([str(tmp_path / "fehlt.txt")]) == 3
```

Starte:

```bash
python3 -m pytest -q -p no:cacheprovider test_diskwatch.py 2>&1 | sed 's/ in [0-9.]*s//'
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
......                                                                   [100%]
6 passed
```

*Kontrolle:* Du erklärst, warum die Grenzen 80 und 90 mit getestet werden (die alte Fassung nutzt `>` und nicht `>=`).

### Aufgabe 4: Qualitätsschranke

Ein kleines Skript führt ruff, mypy und pytest nacheinander aus und bricht beim ersten Fehler ab. So prüfst du vor jedem Commit dieselben Dinge.

Speichere als `pruefen.sh`:

```bash
set -e
ruff check diskwatch.py test_diskwatch.py
python3 -m mypy diskwatch.py
python3 -m pytest -q -p no:cacheprovider test_diskwatch.py 2>&1 | sed 's/ in [0-9.]*s//'
```

Starte:

```bash
bash pruefen.sh
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
All checks passed!
Success: no issues found in 1 source file
......                                                                   [100%]
6 passed
```

*Kontrolle:* Du nennst, wann du das Skript einsetzt (vor dem Commit, später in der Pipeline) und was fehlen würde, wenn eine der drei Prüfungen entfällt.

## Hinweise

- Nach dem Umbau gilt das alte Verhalten nur dort, wo es richtig war: Der Fehler beim Einhängepunkt mit Leerzeichen ist bewusst behoben.
- Wortlaut der Meldungen von ruff, mypy und pytest hängt von der Version ab.
- Das Skript nutzt nur Beispieldaten; es liest `df` nicht selbst vom System.

## Kontrollfragen

1. Welche Befunde hat das alte Skript?
2. Was bedeutet „gleiches Verhalten“ beim Refactoring, und wie prüfst du es?
3. Warum testest du die Grenzen der Stufen?
4. Wann läuft die Qualitätsschranke?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Ausgabe: `WARNUNG / 85`, `KRITISCH /daten 94` und `KRITISCH /mnt/Meine 100` (falsch gekürzt).

**Aufgabe 2:** Der `diff` zeigt nur die Zeile mit dem Einhängepunkt (`/mnt/Meine` wird zu `/mnt/Meine Daten`); Rückgabecode 2 bei kritischen Funden, 3 bei fehlender Datei.

**Aufgabe 3:** Drei Testfunktionen mit insgesamt sechs Testfällen bestehen.

**Aufgabe 4:** ruff meldet keine Funde, mypy keine Fehler, pytest besteht.

**Kontrollfragen:** (1) Siehe Aufgabe 1. (2) Gleiche Ausgabe bei gleicher Eingabe; durch den Vergleich mit `diff`. (3) Weil dort Fehler am häufigsten sind (`>` oder `>=`). (4) Vor dem Commit und später in der Pipeline.

</details>

## Erweiterungen

- Lies `df -P` direkt vom System und baue eine Option `--format json` dazu.
- Lege `pruefen.sh` als Git-Hook `pre-commit` an (Git-Skript, Modul 09).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 15.
- Dokumentation von pytest, mypy und ruff sowie docs.python.org; Versionen im Test: pytest, mypy und ruff aus dem Container (Versionen stehen in der Ausgabe von `--version`).
