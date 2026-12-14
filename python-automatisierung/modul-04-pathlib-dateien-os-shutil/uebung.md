# Übung Modul 04: pathlib, Dateien lesen und schreiben, os und shutil

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Pfade mit `pathlib` zerlegen und zusammensetzen.
- Dateien lesen, schreiben und anhängen und die Modi unterscheiden.
- Ein Verzeichnis rekursiv auswerten.
- Dateien mit Zeitstempel kopieren und nach Alter filtern.

## Voraussetzungen

Modul 03. Skript Modul 04.

## Hintergrund

Mit `pathlib.Path` baust du Pfade betriebssystemunabhängig zusammen und fragst Eigenschaften ab. Dateien öffnest du mit `open()` in einem `with`-Block, der sie sicher schließt; der **Modus** (`r`, `w`, `a`, `x`) legt fest, was erlaubt ist. `shutil` kopiert und verschiebt Dateien und Verzeichnisse, `os.utime` setzt Zeitstempel. Wer Verzeichnisse löscht oder überschreibt, braucht Schutzmaßnahmen (Probelauf, Bestätigung, Sicherung).

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **`Path`** | Objekt für einen Dateipfad |
| **`with open(…)`** | öffnet eine Datei und schließt sie sicher wieder |
| **Modus** | `r` lesen, `w` überschreiben, `a` anhängen, `x` nur neu anlegen |
| **`rglob`** | sucht rekursiv nach Mustern |
| **`copy2`** | kopiert Inhalt samt Zeitstempeln |

## Material

Wie in Modul 01. Die Beispieldateien legen die Aufgaben selbst an.

## Aufgabe

### Aufgabe 1: Pfade zerlegen

Zeige Namen, Endungen und Elternordner.

### Aufgabe 2: Schreiben und lesen

Schreibe, lese und erweitere eine Datei.

### Aufgabe 3: Verzeichnis auswerten

Zähle Endungen und finde die größten Dateien.

### Aufgabe 4: Sicherung

Kopiere nur junge Dateien.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung04 && cd ~/uebung04
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung04`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Pfade zerlegen

`pathlib` behandelt Pfade als Objekte. Prüfe, was `Path` aus einem Namen mit mehreren Endungen macht.

Speichere als `a1.py`:

```python
from pathlib import Path

p = Path("/var/log/nginx/access.log.1.gz")
print("name:    ", p.name)
print("stem:    ", p.stem)
print("suffix:  ", p.suffix)
print("suffixes:", p.suffixes)
print("parent:  ", p.parent)
print(Path("/var/log") / "/etc/hosts")
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
name:     access.log.1.gz
stem:     access.log.1
suffix:   .gz
suffixes: ['.log', '.1', '.gz']
parent:   /var/log/nginx
/etc/hosts
```

*Kontrolle:* Du erklärst die letzte Zeile: Ein absoluter Pfad rechts vom `/` ersetzt alles links davon, was bei ungeprüften Eingaben gefährlich ist.

### Aufgabe 2: Schreiben, lesen, anhängen

Eine Liste von Hostnamen wird in eine Datei geschrieben, wieder gelesen und erweitert. Der Modus `x` legt nur neue Dateien an.

Speichere als `a2.py`:

```python
from pathlib import Path

hosts = ["web01", "db01", "srv01"]
datei = Path("hosts.txt")
datei.write_text("\n".join(hosts) + "\n", encoding="utf-8")
gelesen = datei.read_text(encoding="utf-8").splitlines()
print(gelesen, len(gelesen))

with open("hosts.txt", "a", encoding="utf-8") as f:
    f.write("neu01\n")
print(datei.read_text(encoding="utf-8").splitlines()[-1])

try:
    with open("hosts.txt", "x", encoding="utf-8"):
        pass
except FileExistsError as e:
    print("Modus x:", type(e).__name__)
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
['web01', 'db01', 'srv01'] 3
neu01
Modus x: FileExistsError
```

*Kontrolle:* Du nennst den Unterschied von `w` (überschreibt), `a` (hängt an) und `x` (nur neu anlegen).

### Aufgabe 3: Verzeichnis auswerten

Zuerst legt ein Skript einen kleinen Beispielbaum mit Dateien unterschiedlicher Größe an. Danach zählst du die Endungen und suchst die größten Dateien.

Speichere als `baue.py`:

```python
from pathlib import Path

basis = Path("daten")
inhalte = {"a/app.log": 300, "a/app.log.1": 120, "b/notiz.txt": 50, "b/c/server.conf": 700,
           "b/c/db.conf": 90, "LIESMICH": 10, "a/zwei.log": 2000}
for rel, groesse in inhalte.items():
    p = basis / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_bytes(b"x" * groesse)
print(len(inhalte), "Dateien angelegt")
```

Speichere als `a3.py`:

```python
from collections import Counter
from pathlib import Path

basis = Path("daten")
zaehler = Counter(p.suffix or "(keine)" for p in basis.rglob("*") if p.is_file())
for endung, n in sorted(zaehler.items(), key=lambda x: (-x[1], x[0])):
    print(f"{endung:<8}{n}")


def groesste(basis, n):
    dateien = sorted((p for p in basis.rglob("*") if p.is_file()), key=lambda p: p.stat().st_size, reverse=True)
    return [(str(p.relative_to(basis)), p.stat().st_size) for p in dateien[:n]]


print(groesste(basis, 3))
```

Starte:

```bash
python3 baue.py
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
7 Dateien angelegt
.conf   2
.log    2
(keine) 1
.1      1
.txt    1
[('a/zwei.log', 2000), ('b/c/server.conf', 700), ('a/app.log', 300)]
```

*Kontrolle:* Du erklärst, warum `app.log.1` die Endung `.1` hat (`suffix` ist nur der letzte Teil) und wofür `rglob` steht (rekursiv suchen).

### Aufgabe 4: Sicherung der letzten sieben Tage

Es werden nur Dateien kopiert, die in den letzten 7 Tagen geändert wurden; die Unterverzeichnisse und die Zeitstempel bleiben erhalten (`shutil.copy2`). Eine Datei wird dafür künstlich altern gelassen.

Speichere als `a4.py`:

```python
import os
import shutil
import time
from pathlib import Path

quelle = Path("daten")
ziel = Path("sicherung")
jetzt = time.time()
alt = quelle / "a" / "app.log.1"
os.utime(alt, (jetzt - 10 * 86400, jetzt - 10 * 86400))
grenze = jetzt - 7 * 86400
kopiert = []
for p in sorted(quelle.rglob("*")):
    if p.is_file() and p.stat().st_mtime >= grenze:
        z = ziel / p.relative_to(quelle)
        z.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, z)
        kopiert.append(str(p.relative_to(quelle)))
print(len(kopiert), "kopiert:", kopiert)
print("alte Datei nicht kopiert:", not (ziel / "a" / "app.log.1").exists())
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
6 kopiert: ['LIESMICH', 'a/app.log', 'a/zwei.log', 'b/c/db.conf', 'b/c/server.conf', 'b/notiz.txt']
alte Datei nicht kopiert: True
```

*Kontrolle:* Du erklärst den Unterschied von `shutil.copy` und `shutil.copy2` (Zeitstempel und Rechte bleiben erhalten).

## Hinweise

- Gib bei Textdateien immer `encoding="utf-8"` an; sonst hängt das Ergebnis vom System ab.
- Die Reihenfolge von `rglob` ist nicht festgelegt; sortiere, wenn die Ausgabe stabil sein soll.
- Teste Kopier- und Löschprogramme zuerst in einem Wegwerf-Ordner, nie auf echten Daten.

## Kontrollfragen

1. Was liefern `name`, `stem`, `suffix` und `suffixes` für `access.log.1.gz`?
2. Welcher Modus legt eine Datei nur an, wenn sie noch nicht existiert?
3. Was ergibt `Path("/var/log") / "/etc/hosts"`?
4. Wozu dient `shutil.copy2`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `name` `access.log.1.gz`, `stem` `access.log.1`, `suffix` `.gz`, `suffixes` `['.log', '.1', '.gz']`, `parent` `/var/log/nginx`; der letzte Ausdruck ergibt `/etc/hosts`.

**Aufgabe 2:** Drei Hosts, danach als letzte Zeile `neu01`; der Modus `x` löst `FileExistsError` aus.

**Aufgabe 3:** Sieben Dateien; die Endungen `.conf` und `.log` je zweimal, `.1`, `.txt` und `(keine)` je einmal; die größten Dateien sind `a/zwei.log` (2000), `b/c/server.conf` (700) und `a/app.log` (300).

**Aufgabe 4:** Sechs Dateien werden kopiert, `app.log.1` nicht.

**Kontrollfragen:** Siehe Ausgaben und Hinweise: (1) Siehe Aufgabe 1. (2) `x`. (3) `/etc/hosts`. (4) Es erhält Zeitstempel und Rechte.

</details>

## Erweiterungen

- Ergänze einen Probelauf (`--trocken`), der nur anzeigt, was kopiert würde.
- Lösche Dateien der Sicherung, die älter als 30 Tage sind, mit Probelauf und Zählung.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 04.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
