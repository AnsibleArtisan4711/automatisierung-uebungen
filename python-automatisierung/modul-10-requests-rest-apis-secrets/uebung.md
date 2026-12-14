# Übung Modul 10: requests, REST-APIs, Secrets

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in einem Testordner unter `~/uebungNN` und ändern nur diesen.

## Lernziele

- Wiederholungen mit Wartezeit planen.
- Geheimnisse aus URLs und Logs fernhalten.
- Seitenweise APIs mit einem Generator auslesen.
- Adressen mit Zeitlimit prüfen und Fehler einzeln behandeln.

## Voraussetzungen

Module 03 bis 09; `requests` (`python3 -c "import requests"`). Skript Modul 10.

## Hintergrund

Eine **REST-API** liefert Daten über HTTP, meist als JSON. Gute Clients setzen immer ein **Zeitlimit**, prüfen den Statuscode, wiederholen nur bei vorübergehenden Fehlern und behandeln **Geheimnisse** (Token, Passwörter) mit Sorgfalt: nicht im Code, nicht in URLs, nicht im Log. Die Aufgaben nutzen einen lokalen Testserver; es gibt keinen Zugriff auf echte Dienste.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Statuscode** | Antwortzahl: 2xx Erfolg, 4xx Fehler des Clients, 5xx Fehler des Servers |
| **Backoff** | wachsende Wartezeit zwischen Wiederholungen |
| **Timeout** | Zeitlimit für Verbindung und Antwort |
| **Generator** | Funktion mit `yield`, die Werte nach Bedarf liefert |
| **Token** | Zugangsschlüssel für eine API |

## Material

Wie in Modul 01. Der Testserver `server.py` wird in Aufgabe 3 angelegt und läuft nur auf `127.0.0.1`.

## Aufgabe

### Aufgabe 1: Backoff

Berechne Wartezeiten.

### Aufgabe 2: URLs maskieren

Entferne Geheimnisse aus URLs.

### Aufgabe 3: Seitenweise API

Lies alle Seiten mit einem Generator.

### Aufgabe 4: Adressen prüfen

Prüfe Adressen mit Zeitlimit.

## Schritt für Schritt

*Erstellt am 14.12.2026. Programme im Container (Ubuntu 24.04, Python 3.13.18) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Zeiten und Pfade können auf deinem System abweichen. Alle Aufgaben liefen gegen einen **lokalen Testserver**; echte Dienste und Netzwerkzugriffe wurden nicht benutzt. Zeiten sind gerundet.*

### Vorbereitung

```bash
mkdir -p ~/uebung10 && cd ~/uebung10
python3 --version
```

*Erwartet:* `Python 3.13.x` (getestet mit 3.13.18; ab Python 3.10 laufen die meisten Aufgaben). Alle Dateien dieser Übung liegen in `~/uebung10`; die Aufgaben bauen aufeinander auf.

### Aufgabe 1: Wartezeiten bei Wiederholungen

Bei vorübergehenden Fehlern (zum Beispiel 429 oder 503) wartet man vor jedem neuen Versuch länger (exponentielles Backoff), aber nicht beliebig lange.

Speichere als `a1.py`:

```python
def backoff_plan(wiederholungen, faktor, maximum):
    return [min(maximum, faktor * 2 ** (n - 1)) for n in range(1, wiederholungen + 1)]


print(backoff_plan(6, 0.5, 8.0))
```

Starte:

```bash
python3 a1.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
[0.5, 1.0, 2.0, 4.0, 8.0, 8.0]
```

*Kontrolle:* Du erklärst, warum man bei `400` oder `404` nicht wiederholt (der Fehler liegt in der Anfrage) und bei `429` und `503` schon.

### Aufgabe 2: Geheimnisse in URLs maskieren

URLs landen in Logs. Passwörter im Benutzerteil und Werte von Parametern wie `token`, `key` oder `password` werden durch `***` ersetzt. Alle Namen und Werte sind erfunden.

Speichere als `a2.py`:

```python
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

GEHEIM = {"token", "key", "password"}


def maskiere_url(url):
    t = urlsplit(url)
    netloc = t.netloc
    if "@" in netloc:
        userinfo, host = netloc.rsplit("@", 1)
        if ":" in userinfo:
            userinfo = userinfo.split(":", 1)[0] + ":***"
        netloc = userinfo + "@" + host
    paare = [(k, "***" if k.lower() in GEHEIM else v) for k, v in parse_qsl(t.query, keep_blank_values=True)]
    return urlunsplit((t.scheme, netloc, t.path, urlencode(paare, safe="*"), t.fragment))


print(maskiere_url("https://admin:geheim@api.example.invalid/x?token=abc123&name=web01"))
print(maskiere_url("https://api.example.invalid/x?name=web01"))
```

Starte:

```bash
python3 a2.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
https://admin:***@api.example.invalid/x?token=***&name=web01
https://api.example.invalid/x?name=web01
```

*Kontrolle:* Du erklärst, warum ein Token nie in der URL stehen sollte (landet in Logs, Verläufen und Proxys) und was stattdessen hilft (Header, Umgebungsvariable).

### Aufgabe 3: Seitenweise API als Generator

Ein kleiner lokaler Testserver (`server.py`) liefert eine seitenweise API mit `items` und `next`. Der Generator holt die nächste Seite erst, wenn sie gebraucht wird.

Speichere als `server.py`:

```python
import json
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SEITEN = {1: [1, 2], 2: [3, 4], 3: [5]}


class Handler(BaseHTTPRequestHandler):
    aufrufe = 0

    def do_GET(self):
        Handler.aufrufe += 1
        if self.path.startswith("/items"):
            n = int(self.path.split("=")[1]) if "=" in self.path else 1
            body = {"items": SEITEN.get(n, []), "next": f"/items?seite={n + 1}" if n + 1 in SEITEN else None}
            code, daten = 200, json.dumps(body).encode()
        elif self.path == "/langsam":
            time.sleep(2)
            code, daten = 200, b"{}"
        elif self.path == "/fehler":
            code, daten = 500, b"{}"
        else:
            code, daten = 200, b"{}"
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(daten)

    def log_message(self, *args):
        pass


def starte_server():
    srv = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv, f"http://127.0.0.1:{srv.server_port}"
```

Speichere als `a3.py`:

```python
import requests

from server import Handler, starte_server


def alle_eintraege(sitzung, basis, pfad):
    while pfad:
        r = sitzung.get(basis + pfad, timeout=5)
        r.raise_for_status()
        daten = r.json()
        yield from daten["items"]
        pfad = daten["next"]


srv, basis = starte_server()
with requests.Session() as s:
    gen = alle_eintraege(s, basis, "/items?seite=1")
    print("erstes:", next(gen), "| Seitenaufrufe:", Handler.aufrufe)
    print("Rest:", list(gen), "| Seitenaufrufe:", Handler.aufrufe)
srv.shutdown()
```

Starte:

```bash
python3 a3.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
erstes: 1 | Seitenaufrufe: 1
Rest: [2, 3, 4, 5] | Seitenaufrufe: 3
```

*Kontrolle:* Du erklärst, warum nach dem ersten Eintrag erst eine Seite geholt wurde (Generatoren arbeiten träge).

### Aufgabe 4: Adressen prüfen mit Zeitlimit

`pruefe_urls` ruft jede Adresse mit Zeitlimit ab und meldet Status, Kurztext und Dauer. Ein Fehler bei einer Adresse bricht die Prüfung der anderen nicht ab. Der Testserver liefert drei Fälle, dazu kommt ein Port, auf dem niemand lauscht.

Speichere als `a4.py`:

```python
import socket
import time

import requests

from server import starte_server


def pruefe_urls(urls, timeout):
    ergebnis = []
    for url in urls:
        start = time.monotonic()
        try:
            r = requests.get(url, timeout=timeout)
            status, text = ("OK", f"HTTP {r.status_code}") if r.ok else ("FEHLER", f"HTTP {r.status_code}")
        except requests.Timeout:
            status, text = "FEHLER", "Zeitlimit"
        except requests.ConnectionError:
            status, text = "FEHLER", "keine Verbindung"
        ergebnis.append((url.rsplit("/", 1)[-1] or url, status, text, round(time.monotonic() - start, 1)))
    return ergebnis


srv, basis = starte_server()
s = socket.socket()
s.bind(("127.0.0.1", 0))
toter_port = s.getsockname()[1]
s.close()
urls = [basis + "/ok", basis + "/fehler", basis + "/langsam", f"http://127.0.0.1:{toter_port}/x"]
for name, status, text, dauer in pruefe_urls(urls, timeout=1):
    print(f"{name:<8}{status:<8}{text:<18}{dauer} s")
srv.shutdown()
```

Starte:

```bash
python3 a4.py
```

*Erwartet (Ausgabe aus dem Testlauf im Container):*

```text
ok      OK      HTTP 200          0.0 s
fehler  FEHLER  HTTP 500          0.0 s
langsam FEHLER  Zeitlimit         1.0 s
x       FEHLER  keine Verbindung  0.0 s
```

*Kontrolle:* Du erklärst den Unterschied von `response.ok` und `raise_for_status()` und warum jeder Aufruf ein `timeout` braucht (ohne Zeitlimit wartet `requests` unbegrenzt).

## Hinweise

- Echte APIs, Token und Konten wurden nicht benutzt; alle Adressen sind lokal oder erfunden (`example.invalid`).
- Hat dein Rechner einen Proxy konfiguriert, kann dieser lokale Aufrufe stören; setze dann `NO_PROXY=127.0.0.1`.
- Ein Token, das einmal im Repository oder Log stand, gilt als kompromittiert und wird erneuert (siehe Git-Skript, Modul 08).

## Kontrollfragen

1. Welche Statuscodes sind sinnvoll zu wiederholen?
2. Was geschieht bei `requests.get` ohne `timeout`?
3. Warum reicht `response.ok` nicht?
4. Wohin gehört ein Token statt in den Quelltext?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `[0.5, 1.0, 2.0, 4.0, 8.0, 8.0]`.

**Aufgabe 2:** Passwort und Token erscheinen als `***`; die zweite URL bleibt unverändert.

**Aufgabe 3:** Nach dem ersten Eintrag ist eine Seite geholt, am Ende drei; die Einträge sind 1 bis 5.

**Aufgabe 4:** `ok` OK, `fehler` FEHLER (HTTP 500), `langsam` FEHLER (Zeitlimit, etwa 1 s), die letzte Adresse FEHLER (keine Verbindung).

**Kontrollfragen:** (1) 429 und 503 (und weitere vorübergehende 5xx); nicht 400 oder 404. (2) Der Aufruf kann unbegrenzt warten. (3) Es sagt nur, ob der Status unter 400 liegt, nicht, ob der Inhalt stimmt. (4) In eine Umgebungsvariable oder einen Geheimnisspeicher.

</details>

## Erweiterungen

- Baue `backoff_plan` in eine Wiederholungsschleife für `requests` ein (Probelauf mit dem Testserver).
- Lies das Token aus einer Umgebungsvariable und gib eine klare Fehlermeldung, wenn sie fehlt.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 10.
- Python-Dokumentation (docs.python.org) zu den verwendeten Modulen; Python 3.13.18 im Test.
