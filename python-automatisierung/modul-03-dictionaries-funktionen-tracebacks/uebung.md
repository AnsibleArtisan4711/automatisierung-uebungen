# Übung Modul 03: Dictionaries, Funktionen, Tracebacks

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Dictionaries und Mengen zum Suchen und Vergleichen einsetzen.
- Funktionen mit Vorgabewerten und Fehlerfall schreiben.
- Zwei typische Fallen (veränderlicher Vorgabewert, lokaler Name) erkennen.
- Einen Traceback von unten nach oben lesen.

## Voraussetzungen

Modul 02. Skript Modul 03.

## Hintergrund

Ein **Dictionary** speichert Paare aus Schlüssel und Wert und findet Werte schnell. **Mengen** vergleichen Sammlungen (Schnitt, Differenz). Eine **Funktion** kapselt Logik; Vorgabewerte machen Parameter optional, aber veränderliche Vorgabewerte (Listen) sind eine Falle. Ein **Traceback** zeigt oben den Weg in den Fehler und ganz unten die Fehlerart mit Meldung.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Dictionary** | Zuordnung von Schlüsseln zu Werten |
| **Vorgabewert** | Wert eines Parameters, wenn der Aufrufer ihn weglässt |
| **`raise`** | löst eine Ausnahme aus |
| **`Counter`** | Dictionary zum Zählen von Elementen |
| **Gültigkeitsbereich** | Bereich, in dem ein Name sichtbar ist |

## Material

Wie in Modul 01.

## Aufgabe

### Aufgabe 1: Dictionary und Mengen

Suche Dienste nach Namen und vergleiche Paketlisten.

### Aufgabe 2: Funktion mit Fehlerfall

Bewerte eine Auslastung und melde Ungültiges.

### Aufgabe 3: Stolperfallen

Sage die Ausgabe vorher und prüfe sie.

### Aufgabe 4: Häufigkeiten

Zähle Logmeldungen und gib die häufigsten aus.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung03 && cd ~/uebung03
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung03`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Dictionary und Mengen

Ein Dictionary ordnet Namen Werte zu; Mengen vergleichen Sammlungen.

Speichere als `a1.py`:

```python
import sys
dienste = {"ssh": 22, "http": 80, "https": 443, "dns": 53, "smtp": 25}
name = sys.argv[1]
print(name, "->", dienste.get(name, "unbekannt"))

server_a = {"nginx", "curl", "vim", "git"}
server_b = {"curl", "vim", "postgresql", "git", "htop"}
print("gemeinsam:", sorted(server_a & server_b))
print("nur auf A:", sorted(server_a - server_b))
print("nur auf B:", sorted(server_b - server_a))
```

Starte:

```bash
python3 a1.py https
python3 a1.py ftp
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
https -> 443
gemeinsam: ['curl', 'git', 'vim']
nur auf A: ['nginx']
nur auf B: ['htop', 'postgresql']
ftp -> unbekannt
gemeinsam: ['curl', 'git', 'vim']
nur auf A: ['nginx']
nur auf B: ['htop', 'postgresql']
```

*Kontrolle:* Du erklärst den Unterschied von `dienste["ftp"]` (Fehler `KeyError`) und `dienste.get("ftp")` (liefert `None` oder den Vorgabewert).

### Aufgabe 2: Funktion mit Vorgabewerten und Fehlerfall

Eine Funktion bewertet die Auslastung. Ungültige Werte lösen einen `ValueError` aus statt eine falsche Antwort zu geben.

Speichere als `a2.py`:

```python
def auslastung_status(prozent, warn=85, krit=95):
    if not 0 <= prozent <= 100:
        raise ValueError(f"Prozentwert außerhalb von 0 bis 100: {prozent}")
    if prozent >= krit:
        return "KRITISCH"
    if prozent >= warn:
        return "WARNUNG"
    return "OK"


print(auslastung_status(50), auslastung_status(90), auslastung_status(97))
print(auslastung_status(90, warn=95, krit=99))
auslastung_status(120)
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
OK WARNUNG KRITISCH
OK
Traceback (most recent call last):
  File "~/uebung03/a2.py", line 13, in <module>
    auslastung_status(120)
    ~~~~~~~~~~~~~~~~~^^^^^
  File "~/uebung03/a2.py", line 3, in auslastung_status
    raise ValueError(f"Prozentwert außerhalb von 0 bis 100: {prozent}")
ValueError: Prozentwert außerhalb von 0 bis 100: 120
```

*Kontrolle:* Du liest den Traceback: Welche Zeile hat den Fehler ausgelöst, und in welcher Zeile wurde die Funktion aufgerufen?

### Aufgabe 3: Veränderlicher Vorgabewert und Gültigkeitsbereich

Zwei klassische Stolperfallen. Sage die Ausgabe vorher voraus, bevor du startest.

Speichere als `a3.py`:

```python
def fuege_hinzu(x, ziel=[]):
    ziel.append(x)
    return ziel


print(fuege_hinzu(1))
print(fuege_hinzu(2))


def fuege_hinzu_richtig(x, ziel=None):
    if ziel is None:
        ziel = []
    ziel.append(x)
    return ziel


print(fuege_hinzu_richtig(1))
print(fuege_hinzu_richtig(2))

zaehler = 0


def erhoehe():
    zaehler = zaehler + 1
    return zaehler


print(erhoehe())
```

Starte:

```bash
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
[1]
[1, 2]
[1]
[2]
Traceback (most recent call last):
  File "~/uebung03/a3.py", line 28, in <module>
    print(erhoehe())
          ~~~~~~~^^
  File "~/uebung03/a3.py", line 24, in erhoehe
    zaehler = zaehler + 1
              ^^^^^^^
UnboundLocalError: cannot access local variable 'zaehler' where it is not associated with a value
```

*Kontrolle:* Du erklärst beide Effekte: Der Vorgabewert `[]` wird einmal beim Definieren erzeugt und dann wiederverwendet; `zaehler` in der Funktion ist lokal und existiert vor der Zuweisung noch nicht (`UnboundLocalError`).

### Aufgabe 4: Häufigkeiten zählen

Aus Logzeilen werden die häufigsten Meldungen ermittelt (`Counter`) und als Prozentanteil ausgegeben.

Speichere als `a4.py`:

```python
from collections import Counter

zeilen = ["ERROR disk", "INFO start", "ERROR disk", "WARN cpu", "ERROR net", "INFO stop", "ERROR disk"]
zaehler = Counter(z.split()[0] for z in zeilen)


def top_n(zaehler, n):
    gesamt = sum(zaehler.values())
    return [f"{name}: {anzahl} ({anzahl / gesamt * 100:.0f} %)" for name, anzahl in zaehler.most_common(n)]


for zeile in top_n(zaehler, 2):
    print(zeile)
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
ERROR: 4 (57 %)
INFO: 2 (29 %)
```

*Kontrolle:* Du erklärst, was `most_common(2)` liefert und warum `gesamt` vor der Schleife berechnet wird.

## Hinweise

- `dienste[name]` löst bei unbekanntem Schlüssel einen `KeyError` aus; `get` ist die weiche Variante.
- Mengen haben keine feste Reihenfolge; `sorted(...)` macht die Ausgabe stabil.
- Der Traceback der zweiten Aufgabe endet absichtlich mit einer Fehlermeldung; das ist das gewünschte Verhalten.

## Kontrollfragen

1. Was liefert `d.get("c", 0)`?
2. Was ergibt `a ^ b` bei Mengen?
3. Warum ist `ziel=[]` als Vorgabewert gefährlich?
4. Wo im Traceback steht die Fehlerart?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `https -> 443`, `ftp -> unbekannt`; gemeinsam `curl`, `git`, `vim`; nur A `nginx`; nur B `htop`, `postgresql`.

**Aufgabe 2:** Die ersten Aufrufe liefern `OK WARNUNG KRITISCH` und `OK`; `120` löst `ValueError` aus.

**Aufgabe 3:** Der Vorgabewert wächst über die Aufrufe (`[1]`, dann `[1, 2]`); die richtige Fassung liefert zweimal eine neue Liste; `erhoehe()` löst `UnboundLocalError` aus.

**Aufgabe 4:** `ERROR` mit 4 von 7 Zeilen (57 %), dann `INFO` mit 2 (29 %).

**Kontrollfragen:** (1) Den Wert oder `0`. (2) Elemente, die in genau einer Menge stehen (symmetrische Differenz). (3) Er wird einmal beim Definieren erzeugt und bei jedem Aufruf wiederverwendet. (4) In der letzten Zeile.

</details>

## Erweiterungen

- Lies die Fehlerzeilen aus einer Logdatei statt aus einer Liste.
- Schreibe `top_n` so, dass auch `n` größer als die Zahl der Einträge funktioniert.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 03.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
