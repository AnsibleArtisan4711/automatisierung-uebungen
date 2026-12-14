# Übung Modul 14: pytest, Mocking, Type Hints, ruff

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Funktionen mit parametrisierten Tests an ihren Grenzen prüfen.
- Dateien und Umgebung in Tests sauber kapseln (`tmp_path`, `monkeypatch`).
- Typangaben mit mypy prüfen.
- Stil und tote Importe mit ruff finden.

## Voraussetzungen

Module 03 bis 13; `pytest`, `mypy` und `ruff` (`python3 -m pytest --version`). Skript Modul 14.

## Hintergrund

**Tests** halten das Verhalten fest, damit Änderungen es nicht unbemerkt brechen. `pytest` findet Funktionen `test_*`, **Fixtures** liefern Ausgangszustand, **Attrappen** ersetzen Abfragen des Systems. **Typangaben** dokumentieren Schnittstellen, und `mypy` findet Widersprüche, ohne den Code auszuführen. `ruff` prüft Stil und häufige Fehler schnell.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Fixture** | Funktion, die Testvoraussetzungen bereitstellt |
| **`parametrize`** | führt einen Test mit mehreren Eingaben aus |
| **Attrappe (Mock)** | Ersatz für eine echte Abhängigkeit |
| **Typangabe** | Hinweis wie `x: int`, nicht zur Laufzeit geprüft |
| **Linter** | Werkzeug, das Quelltext auf Stil und Fehler prüft |

## Material

Wie in Modul 01.

## Aufgabe

### Aufgabe 1: Grenzwerttests

Teste Grenzen mit `parametrize`.

### Aufgabe 2: Eingaben und Dateien

Teste mit `tmp_path`.

### Aufgabe 3: Attrappen

Ersetze Systemabfragen.

### Aufgabe 4: mypy und ruff

Lies die Meldungen der Werkzeuge.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen mit pytest, mypy und ruff aus dem Container. Wortlaut und Zahl der Meldungen können bei anderen Versionen abweichen.*

### Vorbereitung

```bash
mkdir -p ~/uebung14 && cd ~/uebung14
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung14`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Tests mit Grenzwerten

`core.py` enthält die Funktionen der Übung. `@pytest.mark.parametrize` führt denselben Test mit mehreren Werten aus, besonders an den Grenzen (84,9 / 85 / 94,9 / 95). Zum Vergleich gibt es einen absichtlich falschen Test.

Speichere als `core.py`:

```python
import shutil


def bewerte(prozent, warnung=85, kritisch=95):
    if not 0 <= prozent <= 100:
        raise ValueError(f"Prozent außerhalb von 0 bis 100: {prozent}")
    if prozent >= kritisch:
        return "KRITISCH"
    if prozent >= warnung:
        return "WARNUNG"
    return "OK"


def prozent_aus_text(text):
    roh = text.strip().rstrip("%").strip().replace(",", ".")
    try:
        return float(roh)
    except ValueError:
        raise ValueError(f"Keine Prozentangabe: {text!r}") from None


def lies_schwellen(pfad):
    ergebnis = {}
    with open(pfad, encoding="utf-8") as f:
        for zeile in f:
            zeile = zeile.strip()
            if not zeile or zeile.startswith("#"):
                continue
            schluessel, wert = zeile.split("=", 1)
            ergebnis[schluessel.strip()] = float(wert.replace(",", "."))
    return ergebnis


def platte_voll(pfad, grenze=90):
    u = shutil.disk_usage(pfad)
    return u.used / u.total * 100 >= grenze
```

Speichere als `test_grenzen.py`:

```python
import pytest

from core import bewerte


@pytest.mark.parametrize("wert, erwartet", [(0, "OK"), (84.9, "OK"), (85, "WARNUNG"), (94.9, "WARNUNG"), (95, "KRITISCH"), (100, "KRITISCH")])
def test_grenzen(wert, erwartet):
    assert bewerte(wert) == erwartet


@pytest.mark.parametrize("wert", [-1, 100.1])
def test_ungueltig(wert):
    with pytest.raises(ValueError):
        bewerte(wert)
```

Speichere als `test_falsch.py`:

```python
from core import bewerte


def test_falsch():
    assert bewerte(85) == "OK"
```

Starte:

```bash
python3 -m pytest -q -p no:cacheprovider test_grenzen.py 2>&1 | sed 's/ in [0-9.]*s//'
echo '--- absichtlich falsch:'
python3 -m pytest -q -p no:cacheprovider test_falsch.py 2>&1 | sed 's/ in [0-9.]*s//'
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
........                                                                 [100%]
8 passed
--- absichtlich falsch:
F                                                                        [100%]
=================================== FAILURES ===================================
_________________________________ test_falsch __________________________________

    def test_falsch():
>       assert bewerte(85) == "OK"
E       AssertionError: assert 'WARNUNG' == 'OK'
E         
E         - OK
E         + WARNUNG

test_falsch.py:5: AssertionError
=========================== short test summary info ============================
FAILED test_falsch.py::test_falsch - AssertionError: assert 'WARNUNG' == 'OK'
1 failed
```

*Kontrolle:* Du liest die Fehlermeldung des falschen Tests (`assert 'WARNUNG' == 'OK'`) und nennst, welche Grenzwerte ein Test mindestens abdecken sollte.

### Aufgabe 2: Eingaben, Dateien und `tmp_path`

Tests dürfen keine echten Dateien im Projekt hinterlassen. Die Fixture `tmp_path` liefert einen frischen, temporären Ordner; `pytest.raises(..., match=...)` prüft Fehlermeldungen.

Speichere als `test_eingaben.py`:

```python
import pytest

from core import lies_schwellen, prozent_aus_text


@pytest.mark.parametrize("text, erwartet", [("42", 42.0), ("42%", 42.0), (" 42 % ", 42.0), ("7,5 %", 7.5)])
def test_prozent_aus_text(text, erwartet):
    assert prozent_aus_text(text) == erwartet


def test_prozent_aus_text_fehler():
    with pytest.raises(ValueError, match="Keine Prozentangabe"):
        prozent_aus_text("viel")


def test_lies_schwellen(tmp_path):
    datei = tmp_path / "schwellen.txt"
    datei.write_text("# Kommentar\n\nwarnung=80\nkritisch = 92,5\n", encoding="utf-8")
    assert lies_schwellen(datei) == {"warnung": 80.0, "kritisch": 92.5}
```

Starte:

```bash
python3 -m pytest -q -p no:cacheprovider test_eingaben.py 2>&1 | sed 's/ in [0-9.]*s//'
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
......                                                                   [100%]
6 passed
```

*Kontrolle:* Du erklärst, warum `tmp_path` besser ist als eine feste Datei im Projekt (Tests bleiben unabhängig und hinterlassen nichts).

### Aufgabe 3: Attrappen mit `monkeypatch`

`platte_voll` fragt das System ab. Im Test ersetzt `monkeypatch` die Abfrage durch eine Attrappe mit festen Werten; nach dem Test ist alles wieder zurückgesetzt.

Speichere als `test_platte.py`:

```python
import collections

import core

Nutzung = collections.namedtuple("Nutzung", "total used free")


def test_platte_voll(monkeypatch):
    monkeypatch.setattr(core.shutil, "disk_usage", lambda pfad: Nutzung(100, 95, 5))
    assert core.platte_voll("/") is True
    assert core.platte_voll("/", grenze=99) is False


def test_umgebung(monkeypatch):
    monkeypatch.setenv("PLATTENWACHT_WARNUNG", "10")
    import os
    assert os.environ["PLATTENWACHT_WARNUNG"] == "10"
```

Starte:

```bash
python3 -m pytest -q -p no:cacheprovider test_platte.py 2>&1 | sed 's/ in [0-9.]*s//'
echo '--- alles zusammen:'
python3 -m pytest -q -p no:cacheprovider test_grenzen.py test_eingaben.py test_platte.py 2>&1 | sed 's/ in [0-9.]*s//'
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
..                                                                       [100%]
2 passed
--- alles zusammen:
................                                                         [100%]
16 passed
```

*Kontrolle:* Du erklärst, warum `monkeypatch` Umgebungsvariablen besser setzt als `os.environ[...] = ...` im Test (es stellt den Zustand zurück).

### Aufgabe 4: Typangaben und ruff

`mypy` prüft Typangaben, ohne das Programm zu starten; `ruff` findet Stilfehler und tote Importe. Die Datei enthält drei Probleme: einen Importfehler im Sinne von ruff, ein falsches Argument und einen möglichen `None`-Wert.

Speichere als `typen.py`:

```python
import os


def verdopple(zahl: int) -> int:
    return zahl * 2


def lies_port(text: str) -> int | None:
    if text.isdigit():
        return int(text)
    return None


print(verdopple("4"))
print(lies_port("22") + 1)
```

Starte:

```bash
python3 -m mypy typen.py
ruff check --output-format=concise typen.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
typen.py:14: error: Argument 1 to "verdopple" has incompatible type "str"; expected "int"  [arg-type]
typen.py:15: error: Unsupported operand types for + ("None" and "int")  [operator]
typen.py:15: note: Left operand is of type "int | None"
Found 2 errors in 1 file (checked 1 source file)
typen.py:1:8: F401 [*] `os` imported but unused
Found 1 error.
[*] 1 fixable with the `--fix` option.
```

*Kontrolle:* Du erklärst `int | None` für den Aufrufer (er muss den Fall `None` behandeln) und nennst, was `ruff` anders prüft als `mypy`.

## Hinweise

- Die Ausgabe von pytest wurde hier ohne die Laufzeit abgedruckt (`sed` entfernt `in 0.01s`), damit sie vergleichbar bleibt.
- Wortlaut und Zahl der Meldungen von mypy und ruff hängen von der Version ab.
- Typangaben werden zur Laufzeit nicht geprüft; ohne mypy bleibt `verdopple("4")` unbemerkt, bis es zu einem Fehler kommt.

## Kontrollfragen

1. Nach welchen Regeln findet pytest Tests?
2. Wofür sind `tmp_path`, `capsys` und `monkeypatch` gedacht?
3. Werden Typangaben zur Laufzeit geprüft?
4. Was meldet `ruff`, was `mypy` nicht meldet?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Acht bestandene Tests; der falsche Test schlägt mit `assert 'WARNUNG' == 'OK'` fehl.

**Aufgabe 2:** Sechs Tests bestehen.

**Aufgabe 3:** Zwei Tests bestehen, zusammen sind es sechzehn.

**Aufgabe 4:** mypy meldet das falsche Argument und den möglichen `None`-Wert, ruff den ungenutzten Import `os`.

**Kontrollfragen:** (1) Dateien `test_*.py`, Funktionen `test_*`. (2) Temporärer Ordner, Abfangen von Ausgaben, Ersetzen von Werten und Umgebung. (3) Nein; mypy prüft sie vorab. (4) Stil und tote Importe.

</details>

## Erweiterungen

- Teste `lies_schwellen` mit einer fehlerhaften Zeile (ohne `=`) und lege das Verhalten fest.
- Miss die Testabdeckung mit `coverage` (nicht ausgeführt).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 14.
- Dokumentation von pytest, mypy und ruff sowie docs.python.org; Versionen im Test: pytest, mypy und ruff aus dem Container (Versionen stehen in der Ausgabe von `--version`).
