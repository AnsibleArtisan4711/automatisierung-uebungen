# Übung Modul 01: Variablen, Datentypen, Strings

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Eine Fehlermeldung lesen und die Ursache benennen.
- Eingaben in Zahlen umwandeln und formatiert ausgeben.
- Strings zerlegen (`split`) und Sekunden in Tage, Stunden, Minuten umrechnen (`divmod`).
- Binär- und Dezimaleinheiten sauber auseinanderhalten.

## Voraussetzungen

Python 3 (getestet mit 3.13), ein Terminal. Skript Modul 01.

## Hintergrund

Eine **Variable** ist ein Name für einen Wert. Jeder Wert hat einen **Typ** (`str`, `int`, `float`, `bool`), und Python rechnet nur mit passenden Typen. `input()` liefert immer Text; erst `int()` oder `float()` macht daraus eine Zahl. Eine **Fehlermeldung** (Traceback) nennt Datei, Zeile und Art des Fehlers und ist der erste Anhaltspunkt bei jedem Fehler.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Variable** | Name für einen Wert |
| **Typ** | Art eines Wertes, zum Beispiel `int` oder `str` |
| **f-String** | String mit Platzhaltern `{ausdruck}`, markiert durch ein `f` davor |
| **Traceback** | Fehlerbericht mit Datei, Zeile und Fehlerart |
| **`divmod`** | liefert Ganzzahlquotient und Rest |

## Material

Ein Editor und ein Terminal. Die Eingaben werden mit `printf … | python3 …` simuliert; im Alltag tippst du sie ein.

## Aufgabe

### Aufgabe 1: Fehler lesen

Lies die Meldung eines fehlerhaften Programms und behebe die Fehler.

### Aufgabe 2: Platzrechner

Rechne freien Platz und Auslastung aus Kommazahlen.

### Aufgabe 3: Dateiname und Uptime

Zerlege einen Dateinamen und formatiere Sekunden.

### Aufgabe 4: Übertragungszeit

Berechne die Dauer einer Übertragung.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung01 && cd ~/uebung01
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung01`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Fehler lesen

Ein kleines Programm soll den freien Platz ausgeben, enthält aber Fehler. Lies die Fehlermeldung, bevor du etwas änderst.

Speichere als `a1.py`:

```python
gesamt = input("Gesamt in GB: ")
belegt = int(input("Belegt in GB: "))
frei = gesamt - belegt
print("Frei: {frei} GB")
```

Starte:

```bash
printf '500\n123\n' | python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Gesamt in GB: Belegt in GB: Traceback (most recent call last):
  File "~/uebung01/a1.py", line 3, in <module>
    frei = gesamt - belegt
           ~~~~~~~^~~~~~~~
TypeError: unsupported operand type(s) for -: 'str' and 'int'
```

Die Meldung nennt Datei, Zeile und Art des Fehlers: `input()` liefert **immer** einen String, Text lässt sich nicht von einer Zahl abziehen. Ändere Zeile 1 zu `gesamt = int(input("Gesamt in GB: "))` und Zeile 4 zu `print(f"Frei: {frei} GB")` (ohne `f` vor dem String würde `{frei}` wörtlich erscheinen). Starte danach denselben Befehl noch einmal; die Ausgabe lautet dann `Frei: 377 GB`.

*Kontrolle:* Du nennst die drei Fehler (Typ von `gesamt`, fehlendes `f`, keine Dezimalzahl zugelassen).

### Aufgabe 2: Platzrechner

Das Programm liest Gesamt und Belegt als Kommazahl (Punkt oder Komma) und gibt freien Platz und Auslastung aus.

Speichere als `a2.py`:

```python
gesamt = float(input("Gesamt in GB: ").replace(",", "."))
belegt = float(input("Belegt in GB: ").replace(",", "."))
frei = gesamt - belegt
auslastung = belegt / gesamt * 100
print(f"Frei: {frei:.1f} GB")
print(f"Auslastung: {auslastung:.1f} %")
```

Starte:

```bash
printf '500\n123,5\n' | python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Gesamt in GB: Belegt in GB: Frei: 376.5 GB
Auslastung: 24.7 %
```

*Kontrolle:* Du erklärst `:.1f` (eine Nachkommastelle) und warum `replace` das Komma ersetzt.

### Aufgabe 3: Dateiname zerlegen und Uptime formatieren

Zwei kleine Programme: eines zerlegt einen Dateinamen, eines formatiert eine Sekundenzahl.

Speichere als `a3a.py`:

```python
name = "backup_srv01_2026-10-28.tar.gz"
rumpf, endung = name.split(".", 1)
praefix, rechner, datum = rumpf.split("_")
print("Rechner:", rechner)
print("Datum:  ", datum)
print("Endung: ", "." + endung)
```

Speichere als `a3b.py`:

```python
import sys
sekunden = int(sys.argv[1])
tage, rest = divmod(sekunden, 86400)
stunden, rest = divmod(rest, 3600)
minuten, sek = divmod(rest, 60)
print(f"{tage} Tage, {stunden:02d}:{minuten:02d}:{sek:02d}")
```

Starte:

```bash
python3 a3a.py
python3 a3b.py 93784
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Rechner: srv01
Datum:   2026-10-28
Endung:  .tar.gz
1 Tage, 02:03:04
```

*Kontrolle:* Du erklärst `split(".", 1)` (nur am ersten Punkt trennen, sonst zerfällt `.tar.gz`) und `divmod` (Ganzzahl und Rest in einem Schritt).

### Aufgabe 4: Übertragungszeit

Wie lange dauert die Übertragung von 4,7 GiB bei 100 Megabit pro Sekunde? Beachte: 1 GiB sind 1024³ Byte, ein Megabit sind 1 000 000 Bit.

Speichere als `a4.py`:

```python
import sys
groesse_gib = float(sys.argv[1])
mbit_s = float(sys.argv[2])
bits = groesse_gib * 1024**3 * 8
sekunden = bits / (mbit_s * 1_000_000)
print(f"{groesse_gib} GiB bei {mbit_s:g} Mbit/s: {sekunden:.0f} s = {sekunden / 60:.1f} min")
```

Starte:

```bash
python3 a4.py 4.7 100
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
4.7 GiB bei 100 Mbit/s: 404 s = 6.7 min
```

*Kontrolle:* Du erklärst, warum Binär- (GiB) und Dezimaleinheiten (Mbit) getrennt gerechnet werden.

## Hinweise

- `input()` liefert immer einen String. Ohne `int()` oder `float()` rechnet Python nicht mit der Eingabe.
- Gleitkommazahlen sind ungenau (`0.1 + 0.2 != 0.3`); für Geldbeträge nimmt man `decimal`.
- Ein vergessenes `f` vor dem String gibt die Platzhalter wörtlich aus, ohne Fehlermeldung.

## Kontrollfragen

1. Welchen Typ liefert `input()`?
2. Was ergibt `7 // 2`, `-7 // 2` und `7 % 3`?
3. Wozu dient `:.1f` in einem f-String?
4. Warum rechnet man GiB und Megabit getrennt?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `TypeError: unsupported operand type(s) for -: 'str' and 'int'`; behoben durch `int(...)` und das `f` vor dem String.

**Aufgabe 2:** Siehe Ausgabe: 376.5 GB frei, 24.7 % Auslastung.

**Aufgabe 3:** Rechner `srv01`, Datum `2026-10-28`, Endung `.tar.gz`; 93784 s sind `1 Tage, 02:03:04`.

**Aufgabe 4:** Siehe Ausgabe der Übertragungszeit.

**Kontrollfragen:** (1) `str`. (2) `3`, `-4`, `1`. (3) Eine Nachkommastelle bei einer Kommazahl. (4) GiB sind Zweierpotenzen, Megabit Zehnerpotenzen; Byte und Bit unterscheiden sich um den Faktor 8.

</details>

## Erweiterungen

- Erweitere den Platzrechner um eine Warnung ab 90 % Auslastung (Modul 02).
- Lies die Größe mit Einheit (`4.7 GiB`) ein und rechne sie in Byte um.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 01.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
