# Übung Modul 08: Regex, datetime, Textparsing

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Logzeilen mit regulären Ausdrücken und benannten Gruppen zerlegen.
- Zeiten lesen, vergleichen und mit Zeitzonen sicher rechnen.
- Spracheinstellungsabhängige Formate vermeiden.
- Lücken in Zeitreihen finden.

## Voraussetzungen

Module 03 bis 07. Skript Modul 08.

## Hintergrund

Ein **regulärer Ausdruck** beschreibt ein Textmuster; **Gruppen** schneiden Teile heraus. Zeiten sind tückisch: Ohne Zeitzone sind sie mehrdeutig, und Namen wie `Dec` hängen von der Sprache ab. Gute Programme lesen Zeiten sofort in ein `datetime`-Objekt, rechnen in UTC und formatieren erst bei der Ausgabe.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Raw-String** | String mit `r` davor, in dem `\` wörtlich bleibt |
| **Gruppe** | Teil eines Musters in Klammern |
| **naives `datetime`** | Zeit ohne Zeitzone |
| **`timedelta`** | Zeitspanne |
| **UTC** | koordinierte Weltzeit ohne Sommerzeit |

## Material

Wie in Modul 01.

## Aufgabe

### Aufgabe 1: Zugriffszeile zerlegen

Zerlege eine Logzeile.

### Aufgabe 2: Syslog-Zeit

Lies Zeiten ohne Jahr und ohne `%b`.

### Aufgabe 3: Zeitzonen

Vergleiche Zeiten richtig.

### Aufgabe 4: Lücken finden

Finde Pausen im Protokoll.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung08 && cd ~/uebung08
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung08`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Zugriffszeile mit regulärem Ausdruck zerlegen

Eine Zeile im Combined Log Format wird mit benannten Gruppen zerlegt; die Zeit wird zeitzonenbewusst gelesen. `%b` (Monatsname) hängt von der Spracheinstellung ab; der Test lief mit `C.UTF-8`.

Speichere als `a1.py`:

```python
import re
from datetime import datetime

MUSTER = re.compile(
    r'(?P<ip>\S+) \S+ \S+ \[(?P<zeit>[^\]]+)\] "(?P<methode>\S+) (?P<pfad>\S+) [^"]*" (?P<status>\d{3}) (?P<bytes>\d+|-)'
)


def parse_zugriff(zeile):
    m = MUSTER.match(zeile)
    if not m:
        return None
    d = m.groupdict()
    d["zeit"] = datetime.strptime(d["zeit"], "%d/%b/%Y:%H:%M:%S %z")
    d["status"] = int(d["status"])
    d["bytes"] = 0 if d["bytes"] == "-" else int(d["bytes"])
    return d


zeile = '203.0.113.7 - - [17/Dec/2026:03:12:45 +0100] "GET /index.html HTTP/1.1" 200 5120 "-" "curl/8"'
print(parse_zugriff(zeile))
print(parse_zugriff("kaputt"))
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
{'ip': '203.0.113.7', 'zeit': datetime.datetime(2026, 12, 17, 3, 12, 45, tzinfo=datetime.timezone(datetime.timedelta(seconds=3600))), 'methode': 'GET', 'pfad': '/index.html', 'status': 200, 'bytes': 5120}
None
```

*Kontrolle:* Du erklärst, warum das Muster als Raw-String (`r'…'`) geschrieben wird und was `(?P<name>…)` bringt.

### Aufgabe 2: Syslog-Zeit ohne `%b`

Syslog-Zeilen haben keinen Jahrgang und manchmal einen einstelligen Tag mit zwei Leerzeichen. Die Funktion arbeitet ohne Spracheinstellung.

Speichere als `a2.py`:

```python
from datetime import datetime

MONATE = {m: i for i, m in enumerate("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(), 1)}


def lies_syslog_zeit(text, jahr):
    monat, tag, zeit = text.split()
    h, mi, s = map(int, zeit.split(":"))
    return datetime(jahr, MONATE[monat], int(tag), h, mi, s)


print(lies_syslog_zeit("Dec 17 03:12:45", 2026))
print(lies_syslog_zeit("Mar  5 07:00:01", 2026))
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
2026-12-17 03:12:45
2026-03-05 07:00:01
```

*Kontrolle:* Du erklärst, warum `split()` ohne Argument mehrere Leerzeichen zusammenfasst.

### Aufgabe 3: Zeitzonen und Vergleiche

Naive und zeitzonenbewusste Zeiten lassen sich nicht vergleichen. Zwei bewusste Zeiten dagegen schon, auch in verschiedenen Zonen.

Speichere als `a3.py`:

```python
from datetime import datetime, timedelta, timezone

naiv = datetime(2026, 12, 17, 3, 0)
bewusst = datetime(2026, 12, 17, 3, 0, tzinfo=timezone.utc)
try:
    print(naiv < bewusst)
except TypeError as e:
    print("TypeError:", e)

plus_eins = timezone(timedelta(hours=1))
a = datetime(2026, 12, 17, 4, 0, tzinfo=plus_eins)
b = datetime(2026, 12, 17, 3, 0, tzinfo=timezone.utc)
print(a == b, a.astimezone(timezone.utc))
print(b - a)
```

Starte:

```bash
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
TypeError: can't compare offset-naive and offset-aware datetimes
True 2026-12-17 03:00:00+00:00
0:00:00
```

*Kontrolle:* Du erklärst, warum Zeiten in Logs und Speicher am besten in UTC liegen.

### Aufgabe 4: Lücken in einem Protokoll

Ein Sicherungsprogramm schreibt bei jedem Lauf einen ISO-Zeitstempel. Die Funktion findet Pausen, die länger als erwartet sind.

Speichere als `a4.py`:

```python
from datetime import datetime, timedelta


def luecken(zeitpunkte, pause):
    z = sorted(datetime.fromisoformat(x) for x in zeitpunkte)
    return [(a.isoformat(), b.isoformat()) for a, b in zip(z, z[1:]) if b - a > pause]


protokoll = ["2026-12-14T02:00:00", "2026-12-15T02:00:05", "2026-12-17T02:00:00", "2026-12-18T02:00:00"]
for a, b in luecken(protokoll, timedelta(hours=26)):
    print("Lücke:", a, "->", b)
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Lücke: 2026-12-15T02:00:05 -> 2026-12-17T02:00:00
```

*Kontrolle:* Du erklärst, wofür `zip(z, z[1:])` steht (jeder Zeitpunkt mit seinem Nachfolger).

## Hinweise

- `strptime` mit `%b` hängt von der Spracheinstellung ab; setze `LC_ALL=C.UTF-8`, wenn das Ergebnis abweicht.
- Reguläre Ausdrücke sind schwer zu lesen; bei Mustern über etwa 80 Zeichen helfen `re.VERBOSE` und Kommentare.
- Syslog enthält kein Jahr; um den Jahreswechsel braucht man eine Zusatzregel.

## Kontrollfragen

1. Worin unterscheiden sich `re.search`, `re.match` und `re.fullmatch`?
2. Was liefert `re.findall` mit einer Gruppe im Muster?
3. Warum erlaubt Python den Vergleich eines naiven mit einem bewussten `datetime` nicht?
4. Warum gilt `datetime.utcnow()` als veraltet?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Ein Dictionary mit `ip`, `zeit` (mit Zeitzone +01:00), `methode`, `pfad`, `status`, `bytes`; die Zeile `kaputt` liefert `None`.

**Aufgabe 2:** `2026-12-17 03:12:45` und `2026-03-05 07:00:01`.

**Aufgabe 3:** Der Vergleich löst `TypeError` aus; 04:00 (+01:00) ist gleich 03:00 UTC, die Differenz ist `0:00:00`.

**Aufgabe 4:** Eine Lücke vom 15.12. zum 17.12.

**Kontrollfragen:** (1) `search` sucht irgendwo, `match` am Anfang, `fullmatch` im ganzen Text. (2) Eine Liste der Gruppeninhalte. (3) Weil die Zeitpunkte nicht eindeutig vergleichbar wären. (4) Es liefert eine naive Zeit, die leicht mit Ortszeit verwechselt wird; besser `datetime.now(timezone.utc)`.

</details>

## Erweiterungen

- Zähle Fehlversuche je Adresse in einer Beispiel-`auth.log` mit `Counter`.
- Erkenne in `lies_syslog_zeit` den Jahreswechsel (Dezember-Zeilen im Januar).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 08.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
