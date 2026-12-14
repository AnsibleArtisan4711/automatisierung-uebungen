# Übung Modul 11: psutil, SSH mit paramiko und fabric

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Prozesse und Auslastung mit `psutil` auswerten.
- Die Ausgabe von Systemwerkzeugen robust zerlegen.
- SSH-Optionen und Hostschlüssel-Richtlinien sicher einordnen.
- Mehrserver-Aufrufe so bauen, dass ein Fehler nicht alles stoppt.

## Voraussetzungen

Module 03 bis 10; `psutil`. Für Aufgabe 3 zusätzlich `paramiko` (nicht ausgeführt). Skript Modul 11.

## Hintergrund

`psutil` liefert Prozess- und Systemdaten ohne Textparsing. Wo man Ausgaben von Werkzeugen (`df`) auswertet, nimmt man ein festes Format. **SSH** mit `paramiko` oder `fabric` automatisiert Server; Sicherheit hängt an der Prüfung des **Hostschlüssels** und an Schlüsseln statt Passwörtern. Mehrserver-Programme behandeln jeden Server einzeln und melden Ergebnisse je Server.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **`psutil`** | Bibliothek für Prozess- und Systeminformationen |
| **Hostschlüssel** | Schlüssel, mit dem sich ein Server ausweist |
| **`AutoAddPolicy`** | akzeptiert unbekannte Hostschlüssel automatisch (unsicher) |
| **`known_hosts`** | Liste bekannter Hostschlüssel |
| **Attrappe** | Ersatzobjekt für Tests ohne echte Verbindung |

## Material

Wie in Modul 01. Es werden keine echten Server kontaktiert.

## Aufgabe

### Aufgabe 1: Prozesse

Liste die größten Prozesse.

### Aufgabe 2: `df` auswerten

Zerlege eine `df -P`-Ausgabe.

### Aufgabe 3: SSH-Konfiguration

Lies Verbindungsoptionen (nicht ausgeführt).

### Aufgabe 4: Mehrere Server

Führe einen Befehl auf einer Gruppe aus (Attrappe).

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Aufgaben 1, 2 und 4 liefen. Aufgabe 3 (`paramiko.SSHConfig`) wurde **nicht ausgeführt**, weil `paramiko` im Container fehlt; `fabric` und echte SSH-Verbindungen wurden nicht benutzt.*

### Vorbereitung

```bash
mkdir -p ~/uebung11 && cd ~/uebung11
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung11`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Prozesse mit psutil

`psutil` liest Prozesse und Auslastung. Die Werte hängen von deinem Rechner ab; deshalb prüft die Aufgabe die **Form** des Ergebnisses. Der erste Aufruf von `cpu_percent()` ohne Intervall liefert immer `0.0`.

Speichere als `a1.py`:

```python
import psutil


def top_prozesse(anzahl, nach="speicher"):
    if nach == "speicher":
        schluessel = lambda p: p.info["memory_info"].rss
    else:
        schluessel = lambda p: sum(p.info["cpu_times"][:2])
    liste = [p for p in psutil.process_iter(["pid", "name", "memory_info", "cpu_times"])
             if p.info["memory_info"] is not None and p.info["cpu_times"] is not None]
    liste.sort(key=schluessel, reverse=True)
    return [(p.info["pid"], p.info["name"]) for p in liste[:anzahl]]


print("erster Aufruf cpu_percent():", psutil.cpu_percent())
for nach in ("speicher", "cpu"):
    erg = top_prozesse(3, nach)
    print(nach, "-> Anzahl:", len(erg), "| Form:", type(erg[0]).__name__, type(erg[0][0]).__name__, type(erg[0][1]).__name__)
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
erster Aufruf cpu_percent(): 0.0
speicher -> Anzahl: 3 | Form: tuple int str
cpu -> Anzahl: 3 | Form: tuple int str
```

*Kontrolle:* Du erklärst, warum `process_iter` mit Attributliste robuster ist als einzelne Abfragen (Prozesse können zwischen zwei Abfragen verschwinden).

### Aufgabe 2: `df -P` auswerten

Die Ausgabe von `df -P` wird in eine Liste von Dictionaries verwandelt. Die Beispielausgabe ist eingebaut, damit das Ergebnis auf jedem Rechner gleich ist; sie enthält einen Einhängepunkt mit Leerzeichen.

Speichere als `a2.py`:

```python
BEISPIEL = """Filesystem     1024-blocks      Used Available Capacity Mounted on
/dev/sda1         20511312  16409049   3037423      85% /
/dev/sdb1         51200000  51200000         0     100% /mnt/Meine Daten
"""


def parse_df(text):
    ergebnis = []
    for zeile in text.strip().splitlines()[1:]:
        t = zeile.split()
        ergebnis.append({"dateisystem": t[0], "groesse": int(t[1]), "belegt": int(t[2]),
                         "frei": int(t[3]), "prozent": int(t[4].rstrip("%")),
                         "einhaengepunkt": " ".join(t[5:])})
    return ergebnis


for d in parse_df(BEISPIEL):
    print(d)
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
{'dateisystem': '/dev/sda1', 'groesse': 20511312, 'belegt': 16409049, 'frei': 3037423, 'prozent': 85, 'einhaengepunkt': '/'}
{'dateisystem': '/dev/sdb1', 'groesse': 51200000, 'belegt': 51200000, 'frei': 0, 'prozent': 100, 'einhaengepunkt': '/mnt/Meine Daten'}
```

*Kontrolle:* Du erklärst, warum `" ".join(t[5:])` nötig ist (der Einhängepunkt kann Leerzeichen enthalten) und warum man `df -P` nimmt (festes, portables Format).

### Aufgabe 3: SSH-Optionen aus der Konfiguration (nicht ausgeführt)

Mit `paramiko.SSHConfig` liest man den Eintrag eines Servers aus einer SSH-Konfiguration und macht daraus die Argumente für `SSHClient.connect()`. **Diese Aufgabe wurde nicht ausgeführt**: `paramiko` ist im Container nicht installiert, und der Code ist nach der Dokumentation geschrieben, nicht geprüft.

Speichere als `a3.py`:

```python
from io import StringIO

import paramiko


def ssh_optionen(alias, konfigtext):
    konfig = paramiko.SSHConfig()
    konfig.parse(StringIO(konfigtext))
    e = konfig.lookup(alias)
    optionen = {"hostname": e.get("hostname", alias), "port": int(e.get("port", 22))}
    if "user" in e:
        optionen["username"] = e["user"]
    if "identityfile" in e:
        optionen["key_filename"] = e["identityfile"][0]
    return optionen


print(ssh_optionen("web01", "Host web01\n  HostName 192.0.2.10\n  User admin\n  Port 2222\n"))
```

Auf einem Testsystem: `python3 -m venv .venv`, `.venv/bin/python -m pip install paramiko`, dann `.venv/bin/python a3.py`. Verbindest du dich später wirklich, dann mit `client.load_system_host_keys()` und `RejectPolicy` statt `AutoAddPolicy`, mit Schlüsseln statt Passwörtern und nie als `root`.

*Kontrolle:* Du erklärst, warum `AutoAddPolicy` unsicher ist (ein falscher Hostschlüssel wird stillschweigend akzeptiert) und was bei einem geänderten Hostschlüssel zu tun ist (Ursache klären, nicht die Prüfung abschalten).

### Aufgabe 4: Befehl auf mehreren Servern, mit Attrappe

`auf_allen` führt einen Befehl auf allen Servern einer Gruppe aus und liefert je Server Erfolg und Text. Ein Fehler bei einem Server bricht die anderen nicht ab. Die Verbindung wird als Funktion übergeben; der Test benutzt eine Attrappe statt echter SSH-Verbindungen.

Speichere als `a4.py`:

```python
def auf_allen(server, befehl, verbinde):
    ergebnis = {}
    for s in server:
        try:
            code, text = verbinde(s, befehl)
            ergebnis[s] = (code == 0, text)
        except OSError as e:
            ergebnis[s] = (False, f"Verbindungsfehler: {e}")
    return ergebnis


def attrappe(server, befehl):
    if server == "db01":
        raise TimeoutError("Zeitlimit")
    if server == "web02":
        return (1, "Befehl fehlgeschlagen")
    return (0, "ok")


for s, (ok, text) in auf_allen(["web01", "web02", "db01"], "uptime", attrappe).items():
    print(f"{s}: {'OK' if ok else 'FEHLER'} - {text}")
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
web01: OK - ok
web02: FEHLER - Befehl fehlgeschlagen
db01: FEHLER - Verbindungsfehler: Zeitlimit
```

*Kontrolle:* Du erklärst den Vorteil der übergebenen Verbindungsfunktion: Die Logik lässt sich ohne Netz testen (Modul 14).

## Hinweise

- Aufgabe 3 ist nicht ausgeführt; sie ist ein Ausgangspunkt, kein geprüftes Ergebnis.
- SSH-Zugangsdaten gehören nie in Quelltext oder Log (siehe Modul 10).
- Die Werte von `psutil` hängen vom Rechner ab; die Aufgabe prüft deshalb nur die Form.

## Kontrollfragen

1. Was liefert `psutil.cpu_percent()` beim ersten Aufruf ohne Intervall?
2. Was passiert bei `AutoAddPolicy`, wenn ein bekannter Server einen anderen Hostschlüssel zeigt?
3. Warum nimmt man `df -P`?
4. Warum übergibt man die Verbindungsfunktion?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `0.0` beim ersten Aufruf; je drei Einträge als Tupel aus Zahl und Text.

**Aufgabe 2:** Zwei Einträge, der zweite mit dem Einhängepunkt `/mnt/Meine Daten` und 100 Prozent.

**Aufgabe 3:** Nicht ausgeführt; erwartet wird ein Dictionary mit Hostname, Port 2222 und Benutzer `admin`.

**Aufgabe 4:** `web01` OK, `web02` FEHLER, `db01` FEHLER mit Verbindungsfehler.

**Kontrollfragen:** (1) `0.0`, weil der Vergleichspunkt fehlt. (2) Mit `AutoAddPolicy` wird er hingenommen, was Angriffe erleichtert; `RejectPolicy` mit geladener `known_hosts` lehnt ihn ab. (3) Festes, portables Ausgabeformat. (4) Die Logik ist ohne Netz testbar.

</details>

## Erweiterungen

- Ergänze `auf_allen` um parallele Ausführung mit `concurrent.futures`.
- Schreibe Tests für `parse_df` und `auf_allen` (Modul 14).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 11.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
