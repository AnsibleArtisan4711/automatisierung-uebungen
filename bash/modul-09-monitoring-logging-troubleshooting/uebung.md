# Übung Modul 09: Monitoring, Logging und Troubleshooting

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Skripte mit Zeitstempel und Loglevel protokollieren.
- Healthchecks mit Exit Codes bauen.
- Fehler mit Journal und Logs eingrenzen.

## Voraussetzungen

Bash, `logger` verfügbar. Für das Journal: ein System mit systemd (VM). Skript Modul 09.

## Hintergrund

Ohne Protokoll bleibt ein Fehler ein Rätsel. Ein Skript sollte Meldungen mit Zeitstempel und Stufe (INFO, WARN, ERROR) schreiben, Fehler auf den Standardfehlerstrom und sinnvolle Exit Codes zurückgeben. **Healthchecks** prüfen einen Zustand und melden ihn über den Exit Code, damit Überwachungswerkzeuge ihn auswerten können. Das Journal sammelt Meldungen von Diensten.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Loglevel** | Wichtigkeit einer Meldung |
| **Healthcheck** | kleine Prüfung mit Exit Code |
| **journalctl** | Leser des systemd-Journals |
| **logger** | schreibt in das System-Log |

## Material

Übungsordner `~/uebung09`.

## Aufgabe

### Aufgabe 1: Logfunktion

Baue eine Funktion `log`, die Zeitstempel und Level ausgibt.

### Aufgabe 2: Healthcheck

Prüfe Speicherplatz gegen eine Schwelle.

### Aufgabe 3: Auswertung

Zähle Meldungen je Level.

### Aufgabe 4: System-Log

Schreibe mit `logger` und lies im Journal nach.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Aufgabe 1 bis 3 liefen. Aufgabe 4 (Journal): nicht ausgeführt, weil im Container kein systemd läuft.*

### Aufgabe 1: Logfunktion

```bash
mkdir -p ~/uebung09 && cd ~/uebung09
cat > logging.sh <<'EOF'
#!/bin/bash
set -euo pipefail
logdatei="${LOGDATEI:-app.log}"
log() {
  local level="$1"; shift
  printf '%s %-5s %s\n' "$(date '+%F %T')" "$level" "$*" | tee -a "$logdatei" >&2
}
log INFO "Start"
log WARN "Platz wird knapp"
log ERROR "Verbindung abgelehnt"
EOF
bash logging.sh
cat app.log
```
Erwartet: Drei Zeilen mit Zeitstempel und Level, auch in `app.log`.

### Aufgabe 2: Healthcheck

```bash
cd ~/uebung09
cat > disk.sh <<'EOF'
#!/bin/bash
schwelle="${1:-90}"
belegt=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if [ "$belegt" -ge "$schwelle" ]; then
  echo "CRITICAL: / zu ${belegt} % belegt (Schwelle $schwelle)"; exit 2
fi
echo "OK: / zu ${belegt} % belegt"; exit 0
EOF
bash disk.sh 99; echo "Exit: $?"
bash disk.sh 1;  echo "Exit: $?"
```
Erwartet: Bei Schwelle 99 `OK` und Exit 0, bei Schwelle 1 `CRITICAL` und Exit 2. Die Belegung hängt von deinem System ab.

### Aufgabe 3: Auswertung

```bash
cd ~/uebung09
awk '{print $3}' app.log | sort | uniq -c | sort -rn
grep -c ERROR app.log
tail -n 2 app.log
```
Erwartet: je eine Zeile INFO, WARN und ERROR (bei einem Lauf von `logging.sh`).

### Aufgabe 4: System-Log

```bash
logger -t uebung09 "Testmeldung aus der Übung"
journalctl -t uebung09 -n 3 --no-pager
journalctl -p warning -b --no-pager | tail -3
```
Erwartet: Die Testmeldung steht im Journal. Ohne systemd (Container) gibt es kein Journal; dann bleibt die Ausgabe leer oder `journalctl` fehlt.

## Hinweise

- Logs auf `stderr` schreiben, wenn `stdout` für Daten gebraucht wird.
- Keine Geheimnisse in Logs schreiben.
- Exit-Code-Konvention bei Nagios-artigen Checks: 0 OK, 1 WARNING, 2 CRITICAL, 3 UNKNOWN.

## Kontrollfragen

1. Warum schreibt `log` auf `stderr`?
2. Was bedeutet Exit 2 im Healthcheck?
3. Wie filterst du das Journal nach Zeit und Priorität?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Drei Zeilen im Format `2026-12-14 10:00:00 INFO  Start`.

**Aufgabe 2:** Siehe Erwartung.

**Aufgabe 3:** Je ein Eintrag je Level (aus dem einen Lauf).

**Aufgabe 4:** `journalctl -t uebung09` zeigt die Meldung (mit systemd).

**Kontrollfragen:** (1) Damit Standardausgabe für Daten frei bleibt. (2) Kritisch, nach der Konvention. (3) `journalctl --since "1 hour ago" -p warning`.

</details>

## Erweiterungen

- Rotiere `app.log` mit `logrotate` oder einem eigenen Skript.
- Sende die Meldung zusätzlich an ein Überwachungstool (nur Konzept).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 09.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
