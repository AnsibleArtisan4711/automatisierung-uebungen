# Übung Modul 09: Produktiv: cron, systemd-Timer, Locking

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Cron-Ausdrücke lesen und prüfen.
- Zeitgesteuerte Läufe mit systemd-Units beschreiben.
- Parallele Läufe mit `flock` verhindern.
- Dateiänderungen idempotent und atomar durchführen.

## Voraussetzungen

Module 03 bis 08, Linux (für `fcntl`). Skript Modul 09.

## Hintergrund

Ein Skript wird produktiv, wenn es **ohne dich** läuft: zeitgesteuert (cron oder systemd-Timer), ohne Doppelstart (**Locking**) und so, dass ein zweiter Lauf nichts verdirbt (**Idempotenz**). Schreibzugriffe ersetzen Dateien **atomar**, damit ein Abbruch keine halbe Datei hinterlässt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **cron** | klassischer Zeitplaner mit fünf Zeitfeldern |
| **systemd-Timer** | Zeitplan als Unit-Datei mit `OnCalendar` |
| **`flock`** | Dateisperre, die mit dem Prozess endet |
| **Idempotenz** | mehrfaches Ausführen ergibt dasselbe Ergebnis |
| **atomar** | ganz oder gar nicht, ohne Zwischenzustand |

## Material

Wie in Modul 01. Es wird kein Cron-Dienst und kein systemd benutzt.

## Aufgabe

### Aufgabe 1: cron prüfen

Entscheide, ob ein Ausdruck zu einem Zeitpunkt auslöst.

### Aufgabe 2: Units erzeugen

Erzeuge Service- und Timer-Text.

### Aufgabe 3: Locking

Verhindere Doppelstarts.

### Aufgabe 4: Atomar und idempotent

Ändere eine Datei sicher.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Die Python-Teile liefen. **Nicht ausgeführt:** `cron` und `systemd` (Timer und Dienste); die Unit-Dateien sind nicht mit `systemd-analyze verify` geprüft.*

### Vorbereitung

```bash
mkdir -p ~/uebung09 && cd ~/uebung09
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung09`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: cron-Ausdrücke prüfen

Fünf Felder (Minute, Stunde, Tag, Monat, Wochentag) mit `*`, Listen, Bereichen und Schritten. Die Funktion bestimmt, ob ein Ausdruck zu einem Zeitpunkt auslöst. **Vereinfachung:** Sie verknüpft Tag und Wochentag immer mit „und“; echtes cron verknüpft sie mit „oder“, wenn beide Felder eingeschränkt sind.

Speichere als `a1.py`:

```python
from datetime import datetime

GRENZEN = [(0, 59), (0, 23), (1, 31), (1, 12), (0, 6)]


def werte(feld, grenzen):
    erg = set()
    for teil in feld.split(","):
        schritt = 1
        if "/" in teil:
            teil, s = teil.split("/")
            schritt = int(s)
        if teil == "*":
            a, b = grenzen
        elif "-" in teil:
            a, b = map(int, teil.split("-"))
        else:
            a = b = int(teil)
        erg.update(range(a, b + 1, schritt))
    return erg


def ist_faellig(ausdruck, t):
    felder = ausdruck.split()
    wochentag = (t.weekday() + 1) % 7  # Sonntag = 0
    vergleich = [t.minute, t.hour, t.day, t.month, wochentag]
    return all(v in werte(f, g) for f, g, v in zip(felder, GRENZEN, vergleich))


t = datetime(2027, 1, 11, 9, 17)  # Montag
for a in ["15 */6 * * *", "*/17 9 * * 1-5", "17 9 * * 1", "30 2 * * 1-5", "0 0 1 * *"]:
    print(f"{a:<16} {ist_faellig(a, t)}")
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
15 */6 * * *     False
*/17 9 * * 1-5   True
17 9 * * 1       True
30 2 * * 1-5     False
0 0 1 * *        False
```

*Kontrolle:* Du liest jeden Ausdruck in einem Satz und erklärst, warum `*/17` in der Minute 17 trifft (0, 17, 34, 51).

### Aufgabe 2: systemd-Units erzeugen

Aus Name, Beschreibung, Befehl und Zeitplan entstehen die Texte einer `.service`- und einer `.timer`-Datei. Es wird nichts installiert und kein Dienst gestartet.

Speichere als `a2.py`:

```python
from pathlib import Path


def erzeuge_units(name, beschreibung, befehl, kalender):
    service = {"Unit": {"Description": beschreibung},
               "Service": {"Type": "oneshot", "ExecStart": befehl}}
    timer = {"Unit": {"Description": f"Timer für {beschreibung}"},
             "Timer": {"OnCalendar": kalender, "Persistent": "true"},
             "Install": {"WantedBy": "timers.target"}}
    return {f"{name}.service": service, f"{name}.timer": timer}


def als_text(abschnitte):
    teile = []
    for abschnitt, werte in abschnitte.items():
        teile.append(f"[{abschnitt}]")
        teile += [f"{k}={v}" for k, v in werte.items()]
        teile.append("")
    return "\n".join(teile)


ziel = Path("units")
ziel.mkdir(exist_ok=True)
for datei, inhalt in erzeuge_units("sicherung", "Nächtliche Sicherung", "/usr/local/bin/sichern.sh", "*-*-* 02:30:00").items():
    (ziel / datei).write_text(als_text(inhalt), encoding="utf-8")
    print(f"--- {datei}")
    print((ziel / datei).read_text(encoding="utf-8"), end="")
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
--- sicherung.service
[Unit]
Description=Nächtliche Sicherung

[Service]
Type=oneshot
ExecStart=/usr/local/bin/sichern.sh
--- sicherung.timer
[Unit]
Description=Timer für Nächtliche Sicherung

[Timer]
OnCalendar=*-*-* 02:30:00
Persistent=true

[Install]
WantedBy=timers.target
```

Die Units wurden **nicht** mit `systemd-analyze verify` geprüft und nicht installiert (im Container läuft kein systemd). Auf einem Testsystem kopierst du sie nach `/etc/systemd/system/`, lädst mit `systemctl daemon-reload` neu und aktivierst den Timer mit `systemctl enable --now sicherung.timer`.

*Kontrolle:* Du erklärst `Persistent=true` (verpasste Läufe werden nachgeholt) und `Type=oneshot`.

### Aufgabe 3: Parallele Läufe aussperren

Ein Dekorator holt vor dem Start eine `flock`-Sperre. Gelingt das nicht, läuft die Funktion nicht. Die verschachtelte Funktion simuliert einen zweiten, gleichzeitigen Lauf.

Speichere als `a3.py`:

```python
import fcntl
import functools


def nur_einmal_gleichzeitig(sperrdatei):
    def deko(f):
        @functools.wraps(f)
        def innen(*a, **k):
            with open(sperrdatei, "w") as lock:
                try:
                    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                except BlockingIOError:
                    print("läuft schon, überspringe")
                    return None
                return f(*a, **k)
        return innen
    return deko


@nur_einmal_gleichzeitig("test.lock")
def arbeit(tief=False):
    print("arbeite")
    if tief:
        print("verschachtelt:", arbeit())
    return "fertig"


print(arbeit(tief=True))
print(arbeit())
```

Starte:

```bash
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
arbeite
läuft schon, überspringe
verschachtelt: None
fertig
arbeite
fertig
```

*Kontrolle:* Du erklärst, warum `flock` einer PID-Datei überlegen ist (die Sperre verschwindet mit dem Prozess, auch nach einem Absturz).

### Aufgabe 4: Idempotent und atomar schreiben

`stelle_zeile_sicher` fügt eine Zeile nur hinzu, wenn sie fehlt, ergänzt ein fehlendes Zeilenende und ersetzt die Datei atomar (erst in eine Hilfsdatei schreiben, dann `os.replace`). Ein zweiter Aufruf ändert nichts.

Speichere als `a4.py`:

```python
import os
import tempfile
from pathlib import Path


def stelle_zeile_sicher(datei, zeile):
    p = Path(datei)
    text = p.read_text(encoding="utf-8") if p.exists() else ""
    if zeile in text.splitlines():
        return False
    if text and not text.endswith("\n"):
        text += "\n"
    text += zeile + "\n"
    fd, tmp = tempfile.mkstemp(dir=p.parent, prefix=p.name + ".")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)
    os.replace(tmp, p)
    return True


Path("hosts").write_text("web01\ndb01", encoding="utf-8")  # ohne Zeilenende
print(stelle_zeile_sicher("hosts", "srv01"))
print(stelle_zeile_sicher("hosts", "srv01"))
print(repr(Path("hosts").read_text(encoding="utf-8")))
print(sorted(p.name for p in Path(".").glob("hosts*")))
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
True
False
'web01\ndb01\nsrv01\n'
['hosts']
```

*Kontrolle:* Du erklärst, warum die Hilfsdatei im selben Ordner liegen muss (`os.replace` ist nur innerhalb eines Dateisystems atomar).

## Hinweise

- Die Prüffunktion ist eine Vereinfachung des cron-Verhaltens (Tag und Wochentag werden mit „und“ verknüpft); prüfe echte Ausdrücke mit den Werkzeugen deines Systems.
- cron und systemd wurden hier nicht gestartet; die Beispiele zeigen nur die Texte und die Logik.
- Cron startet Programme mit einer sehr kleinen Umgebung: Nutze absolute Pfade und leite Ausgaben um.

## Kontrollfragen

1. Was bewirkt `#!/usr/bin/env python3`?
2. Wann löst `15 */6 * * *` aus?
3. Warum ist `flock` einer PID-Datei überlegen?
4. Was heißt idempotent?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Für Montag, 11.01.2027, 09:17: `15 */6 * * *` nein, `*/17 9 * * 1-5` ja, `17 9 * * 1` ja, `30 2 * * 1-5` nein, `0 0 1 * *` nein.

**Aufgabe 2:** Zwei Dateien mit den Abschnitten `[Unit]`, `[Service]` und `[Timer]`, `[Install]`.

**Aufgabe 3:** Der verschachtelte Aufruf meldet `läuft schon, überspringe`, der äußere läuft durch; der zweite normale Aufruf klappt wieder.

**Aufgabe 4:** Erster Aufruf `True`, zweiter `False`; die Datei endet mit `srv01\n`, es bleibt keine Hilfsdatei übrig.

**Kontrollfragen:** (1) Es sucht `python3` im `PATH`. (2) Zu Minute 15 um 0, 6, 12 und 18 Uhr. (3) Die Sperre endet mit dem Prozess. (4) Mehrfaches Ausführen ergibt dasselbe Ergebnis.

</details>

## Erweiterungen

- Ergänze `ist_faellig` um das „oder“-Verhalten von Tag und Wochentag.
- Schreibe eine Funktion, die die nächste Fälligkeit eines Ausdrucks berechnet.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 09.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
