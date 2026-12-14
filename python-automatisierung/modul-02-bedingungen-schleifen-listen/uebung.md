# Übung Modul 02: Bedingungen, Schleifen, Listen

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Mehrstufige Bedingungen in der richtigen Reihenfolge formulieren.
- Listen mit Schleifen und Listen-Abkürzungen (Comprehensions) auswerten.
- `for … else` und `break` richtig einsetzen.
- Kopie und zweite Bezeichnung einer Liste unterscheiden.

## Voraussetzungen

Modul 01. Skript Modul 02.

## Hintergrund

Bedingungen (`if`, `elif`, `else`) wählen einen Zweig; der erste passende gewinnt. Schleifen (`for`, `while`) wiederholen Anweisungen, `break` beendet sie vorzeitig. **Listen** sind veränderlich: Wer zwei Namen für dieselbe Liste hat, ändert beide gemeinsam. Mengen (`{…}`) entfernen Dubletten, ordnen aber nicht.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **`elif`** | weitere Bedingung, geprüft nur wenn die vorigen nicht zutrafen |
| **Comprehension** | Kurzschreibweise zum Bauen einer Liste oder Menge |
| **`break`** | beendet die Schleife sofort |
| **Menge (`set`)** | Sammlung ohne Dubletten und ohne feste Reihenfolge |
| **Kopie** | unabhängige Liste mit gleichem Inhalt (`list.copy()`) |

## Material

Wie in Modul 01.

## Aufgabe

### Aufgabe 1: Bedingungen

Ordne Prozentwerte den Stufen OK bis KRITISCH zu.

### Aufgabe 2: Schleifen und Listen

Werte eine Portliste aus.

### Aufgabe 3: `for … else`

Begrenze Passwortversuche.

### Aufgabe 4: Mengen und Kopien

Entferne Dubletten und prüfe Kopien.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung02 && cd ~/uebung02
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung02`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Bedingungen

Die Reihenfolge der Prüfungen entscheidet: Python nimmt den ersten passenden Zweig. Deshalb prüfst du von oben nach unten vom Strengsten zum Mildesten.

Speichere als `a1.py`:

```python
def status(p):
    if p < 0 or p > 100:
        return "UNGÜLTIG"
    if p >= 95:
        return "KRITISCH"
    if p >= 85:
        return "WARNUNG"
    if p >= 70:
        return "BEOBACHTEN"
    return "OK"


for wert in [10, 70, 84.9, 85, 95, 100, 101, -1]:
    print(f"{wert:>6}: {status(wert)}")
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
    10: OK
    70: BEOBACHTEN
  84.9: BEOBACHTEN
    85: WARNUNG
    95: KRITISCH
   100: KRITISCH
   101: UNGÜLTIG
    -1: UNGÜLTIG
```

*Kontrolle:* Du erklärst, was passiert, wenn du `p >= 70` vor `p >= 95` prüfst (alle Werte ab 70 würden `BEOBACHTEN` melden).

### Aufgabe 2: Schleifen und Listen

Aus einer Portliste sollen die System-Ports (bis 1023) ausgegeben, die User-Ports (1024 bis 49151) gezählt und der größte Port genannt werden.

Speichere als `a2.py`:

```python
ports = [22, 80, 443, 3306, 8080, 49200, 5432]
system = [p for p in ports if p <= 1023]
user = [p for p in ports if 1024 <= p <= 49151]
print("System-Ports:", system)
print("Zahl der User-Ports:", len(user))
print("Größter Port:", max(ports))
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
System-Ports: [22, 80, 443]
Zahl der User-Ports: 3
Größter Port: 49200
```

*Kontrolle:* Du erklärst, warum `49200` weder System- noch User-Port ist.

### Aufgabe 3: `for … else` und Abbruch

Ein Skript erlaubt drei Passwortversuche. Der `else`-Zweig der Schleife läuft nur, wenn kein `break` erfolgte.

Speichere als `a3.py`:

```python
for versuch in range(1, 4):
    eingabe = input(f"Passwort ({versuch}/3): ")
    if eingabe == "geheim":
        print("Zugang gewährt")
        break
else:
    print("Gesperrt")
```

Starte:

```bash
printf 'a\ngeheim\n' | python3 a3.py
echo
printf 'a\nb\nc\n' | python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Passwort (1/3): Passwort (2/3): Zugang gewährt

Passwort (1/3): Passwort (2/3): Passwort (3/3): Gesperrt
```

*Kontrolle:* Du nennst, wann `else` bei einer Schleife läuft (nur wenn sie ohne `break` endet).

### Aufgabe 4: Sortieren ohne Dubletten und Kopien

Hostnamen mit Dubletten und gemischter Schreibweise werden vereinheitlicht. Danach siehst du den Unterschied zwischen einer zweiten Bezeichnung und einer Kopie.

Speichere als `a4.py`:

```python
hosts = ["SRV01", "web01", "srv01", "DB01", "web01", "db01"]
print(sorted({h.lower() for h in hosts}))

a = [1, 2, 3]
b = a
c = a.copy()
b.append(4)
print("a:", a, "b:", b, "c:", c)
print("a.sort() liefert:", a.sort())
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
['db01', 'srv01', 'web01']
a: [1, 2, 3, 4] b: [1, 2, 3, 4] c: [1, 2, 3]
a.sort() liefert: None
```

*Kontrolle:* Du erklärst, dass `b = a` keine Kopie ist (beide Namen zeigen auf dieselbe Liste) und warum `sort()` `None` liefert (es ändert die Liste an Ort und Stelle).

## Hinweise

- In `status` ist die Reihenfolge entscheidend; teste immer die Grenzen (70, 85, 95) und Werte knapp daneben.
- `a.sort()` ändert die Liste und liefert `None`; `sorted(a)` liefert eine neue Liste.
- Die Eingaben des Passwortprogramms werden hier per `printf` simuliert; die Eingabeaufforderungen stehen deshalb ohne Zeilenumbruch hintereinander.

## Kontrollfragen

1. Warum steht in `status` die Prüfung auf 95 vor der auf 85?
2. Was ergibt `list(range(5, 0, -2))`?
3. Wann läuft der `else`-Zweig einer `for`-Schleife?
4. Was ändert sich bei `a`, wenn du `b = a` und dann `b.append(4)` schreibst?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** 70 ist `BEOBACHTEN`, 84.9 noch `BEOBACHTEN`, 85 `WARNUNG`, 95 `KRITISCH`, 101 und -1 `UNGÜLTIG`.

**Aufgabe 2:** System-Ports `[22, 80, 443]`, drei User-Ports (3306, 8080, 5432), größter Port 49200.

**Aufgabe 3:** Richtiges Passwort beim zweiten Versuch: `Zugang gewährt`; drei Fehlversuche: `Gesperrt`.

**Aufgabe 4:** Die bereinigte Liste ist `['db01', 'srv01', 'web01']`; `a` und `b` sind gleich, `c` bleibt unverändert.

**Kontrollfragen:** (1) Sonst würde jeder Wert ab 70 schon beim ersten Zweig hängen bleiben. (2) `[5, 3, 1]`. (3) Wenn die Schleife ohne `break` endet. (4) `a` ändert sich mit, weil beide Namen dieselbe Liste bezeichnen.

</details>

## Erweiterungen

- Erweitere `status` um Parameter für die Schwellen mit Vorgabewerten.
- Lies die Ports aus einer Datei ein statt aus einer festen Liste (siehe Modul 04).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 02.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
