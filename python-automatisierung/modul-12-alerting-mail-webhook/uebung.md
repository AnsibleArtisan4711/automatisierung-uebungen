# Übung Modul 12: Alerting, Mail und Webhook

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Eine Mail mit Text-, HTML-Teil und Anhang bauen und prüfen.
- Nachrichten für Webhooks bündeln und senden.
- Alarmierung mit Schwelle, Entwarnung und Wartungsfenster entwerfen.
- Alerting ohne echte Empfänger testen.

## Voraussetzungen

Module 03 bis 10; `requests`. Skript Modul 12.

## Hintergrund

Alarme sind nur nützlich, wenn sie **selten, richtig und lesbar** sind. Dazu gehören Schwellen (kein Alarm bei einem einzelnen Fehlschlag), Entwarnungen, Wartungsfenster und Bündelung. Mails baut man mit `EmailMessage`, Webhooks sendet man als JSON über HTTP. Getestet wird gegen Attrappen und lokale Server, nie gegen echte Empfänger.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **`EmailMessage`** | Python-Klasse zum Bauen von Mails |
| **Webhook** | HTTP-Adresse, an die Nachrichten gesendet werden |
| **Schwelle** | Zahl aufeinanderfolgender Fehler bis zum Alarm |
| **Entwarnung** | Meldung, dass ein Fehler vorbei ist |
| **Wartungsfenster** | Zeitraum, in dem Alarme unterdrückt werden |

## Material

Wie in Modul 01. Es werden keine Mails versendet und keine echten Webhooks benutzt.

## Aufgabe

### Aufgabe 1: Mail bauen

Baue eine Mail mit Anhang.

### Aufgabe 2: Webhook bündeln

Fasse Meldungen zusammen und sende sie an einen Testserver.

### Aufgabe 3: Schwelle und Entwarnung

Melde erst nach mehreren Fehlern.

### Aufgabe 4: Wartungsfenster

Unterdrücke Alarme im Fenster.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Aufgaben 1 bis 4 liefen mit dem Python-Standard und einem lokalen Testserver. Es wurde keine echte Mail verschickt, kein SMTP-Server und kein Slack- oder Teams-Webhook benutzt.*

### Vorbereitung

```bash
mkdir -p ~/uebung12 && cd ~/uebung12
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung12`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Mail mit Text, HTML und Anhang bauen

Die Funktion baut eine Nachricht, ohne sie zu senden. Der Betreff nennt die Zahl der Meldungen, der HTML-Teil maskiert Sonderzeichen. So lässt sie sich ohne Mailserver prüfen.

Speichere als `a1.py`:

```python
from email.message import EmailMessage
from html import escape


def tagesbericht_mail(absender, empfaenger, zeilen, anhang):
    m = EmailMessage()
    m["From"] = absender
    m["To"] = ", ".join(empfaenger)
    m["Subject"] = f"Tagesbericht: {len(zeilen)} Meldungen"
    m.set_content("\n".join("- " + z for z in zeilen))
    m.add_alternative("<ul>" + "".join(f"<li>{escape(z)}</li>" for z in zeilen) + "</ul>", subtype="html")
    m.add_attachment(anhang.encode("utf-8"), maintype="text", subtype="plain", filename="bericht.txt")
    return m


m = tagesbericht_mail("monitor@example.invalid", ["admin@example.invalid"], ["Platte 91 %", "Dienst <web> neu gestartet"], "Details\n")
print(m["Subject"])
print([p.get_content_type() for p in m.walk()])
print(m.get_body(preferencelist=("html",)).get_content(), end="")
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Tagesbericht: 2 Meldungen
['multipart/mixed', 'multipart/alternative', 'text/plain', 'text/html', 'text/plain']
<ul><li>Platte 91 %</li><li>Dienst &lt;web&gt; neu gestartet</li></ul>
```

*Kontrolle:* Du erklärst den Aufbau (`multipart/mixed` mit `multipart/alternative` und Anhang) und warum `escape` nötig ist (sonst würde `<web>` als HTML-Tag gelesen).

### Aufgabe 2: Webhook-Nachrichten bündeln

Slack und Teams begrenzen die Größe einer Nachricht. `sende_gesammelt` fasst viele Meldungen zu möglichst wenigen Nachrichten zusammen. Ein lokaler Testserver nimmt die Nachrichten entgegen; es wird kein echter Webhook benutzt.

Speichere als `a2.py`:

```python
import json
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

import requests

EMPFANGEN = []


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        laenge = int(self.headers["Content-Length"])
        EMPFANGEN.append(json.loads(self.rfile.read(laenge))["text"])
        self.send_response(200)
        self.end_headers()

    def log_message(self, *args):
        pass


def sende_gesammelt(url, meldungen, max_zeichen):
    pakete, aktuell = [], ""
    for m in meldungen:
        if aktuell and len(aktuell) + 1 + len(m) > max_zeichen:
            pakete.append(aktuell)
            aktuell = m
        else:
            aktuell = aktuell + "\n" + m if aktuell else m
    if aktuell:
        pakete.append(aktuell)
    for p in pakete:
        requests.post(url, json={"text": p}, timeout=5).raise_for_status()
    return len(pakete)


srv = HTTPServer(("127.0.0.1", 0), Handler)
threading.Thread(target=srv.serve_forever, daemon=True).start()
url = f"http://127.0.0.1:{srv.server_port}/hook"
meldungen = [f"Meldung {i}: Platte voll" for i in range(1, 8)]
print("gesendet:", sende_gesammelt(url, meldungen, 60), "Nachrichten")
print("Längen:", [len(t) for t in EMPFANGEN])
print(EMPFANGEN[0])
srv.shutdown()
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
gesendet: 4 Nachrichten
Längen: [45, 45, 45, 22]
Meldung 1: Platte voll
Meldung 2: Platte voll
```

*Kontrolle:* Du erklärst, warum die URL eines eingehenden Webhooks wie ein Passwort behandelt wird (wer sie kennt, kann senden) und bei welchen Statuscodes man wiederholt (zum Beispiel 429 und 503).

### Aufgabe 3: Alarm erst nach mehreren Fehlern, Entwarnung bei Erholung

Ein einzelner Fehlschlag soll keinen Alarm auslösen. Erst die dritte Prüfung in Folge meldet, und nur einmal; die erste gelungene Prüfung danach meldet die Entwarnung.

Speichere als `a3.py`:

```python
def verarbeite(ergebnisse, schwelle):
    fehler = 0
    gemeldet = False
    ereignisse = []
    for i, ok in enumerate(ergebnisse, 1):
        if ok:
            if gemeldet:
                ereignisse.append(f"Prüfung {i}: ENTWARNUNG")
            fehler = 0
            gemeldet = False
        else:
            fehler += 1
            if fehler >= schwelle and not gemeldet:
                ereignisse.append(f"Prüfung {i}: ALARM nach {fehler} Fehlern")
                gemeldet = True
    return ereignisse


verlauf = [True, False, True, False, False, False, False, True, True]
for e in verarbeite(verlauf, 3):
    print(e)
```

Starte:

```bash
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Prüfung 6: ALARM nach 3 Fehlern
Prüfung 8: ENTWARNUNG
```

*Kontrolle:* Du rechnest für einen Check alle 5 Minuten mit Schwelle 3: Ein Dauerausfall wird nach 10 bis 15 Minuten gemeldet.

### Aufgabe 4: Wartungsfenster

In einem Wartungsfenster werden Alarme unterdrückt, Entwarnungen nie. Das Fenster ist hier Samstag 02:00 bis 04:00 Uhr (Wochentag 5 mit Montag = 0).

Speichere als `a4.py`:

```python
from datetime import datetime, time

FENSTER = [(5, time(2, 0), time(4, 0))]


def in_wartung(jetzt, fenster):
    return any(jetzt.weekday() == tag and von <= jetzt.time() < bis for tag, von, bis in fenster)


def filtere(ereignisse, fenster):
    return [e for e in ereignisse if e[1] == "ENTWARNUNG" or not in_wartung(e[0], fenster)]


ereignisse = [
    (datetime(2026, 12, 19, 2, 30), "ALARM", "Platte voll"),
    (datetime(2026, 12, 19, 2, 45), "ENTWARNUNG", "Platte ok"),
    (datetime(2026, 12, 19, 4, 10), "ALARM", "Dienst down"),
    (datetime(2026, 12, 18, 2, 30), "ALARM", "Platte voll"),
]
for t, art, text in filtere(ereignisse, FENSTER):
    print(t.strftime("%a %d.%m. %H:%M"), art, text)
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
Sat 19.12. 02:45 ENTWARNUNG Platte ok
Sat 19.12. 04:10 ALARM Dienst down
Fri 18.12. 02:30 ALARM Platte voll
```

*Kontrolle:* Du erklärst, warum Entwarnungen nie unterdrückt werden (sonst bleibt ein Alarm beim Empfänger offen).

## Hinweise

- Der Versand über SMTP (STARTTLS oder implizites TLS) und die Prüfung von Zertifikaten wurden nicht ausgeführt.
- Der Wochentag in `weekday()` zählt Montag als 0; die Ausgabe von `%a` hängt von der Spracheinstellung ab (hier Englisch).
- Webhook-URLs gehören nicht in Quelltext und Logs (siehe Modul 10).

## Kontrollfragen

1. Wo steht ein `Bcc`-Empfänger?
2. Welche Statuscodes lohnt ein Wiederholen beim Webhook-Versand?
3. Wie lange dauert es bei 5-Minuten-Check und Schwelle 3 bis zur Meldung?
4. Warum werden Entwarnungen nicht unterdrückt?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Betreff `Tagesbericht: 2 Meldungen`; Teile `multipart/mixed`, `multipart/alternative`, `text/plain`, `text/html`, `text/plain`; im HTML steht `&lt;web&gt;`.

**Aufgabe 2:** Sieben Meldungen werden zu vier Nachrichten gebündelt (2, 2, 2 und 1 Meldung) mit den Längen 45, 45, 45 und 22 Zeichen; keine ist länger als 60.

**Aufgabe 3:** `Prüfung 6: ALARM nach 3 Fehlern`, `Prüfung 8: ENTWARNUNG`.

**Aufgabe 4:** Der erste Alarm im Fenster entfällt, die Entwarnung, der Alarm nach 04:00 und der Alarm am Freitag bleiben.

**Kontrollfragen:** (1) Nur im Umschlag, nicht in den Kopfzeilen. (2) 429 und 503; 400 und 404 nicht. (3) 10 bis 15 Minuten (die dritte fehlgeschlagene Prüfung löst aus; der Ausfall begann bis zu fünf Minuten vor der ersten). (4) Sonst bleibt der Alarm offen.

</details>

## Erweiterungen

- Sende die Mail an einen Testserver mit `aiosmtpd` (nicht ausgeführt).
- Prüfe mit `ssl` die Restlaufzeit eines Zertifikats und melde in Stufen.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 12.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
