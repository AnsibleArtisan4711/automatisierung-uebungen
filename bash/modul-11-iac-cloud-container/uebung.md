# Übung Modul 11: IaC, Cloud und Container

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Cloud-CLI- und Container-Befehle in Skripten sicher verwenden.
- Secrets in Umgebungsvariablen und CI getrennt vom Code halten.
- Ein Bootstrap-Skript portabel gestalten.

## Voraussetzungen

Bash. Cloud-Konto, Docker und Kubernetes sind **nicht** nötig; die Übungen arbeiten mit Attrappen. Skript Modul 11.

## Hintergrund

Skripte sind der Klebstoff zwischen Werkzeugen: Sie rufen Cloud-CLIs, Container-Werkzeuge und IaC-Programme auf und werten Ausgaben aus (meist JSON). Wichtige Regeln: Zugangsdaten nie ins Skript schreiben, Ausgaben maschinenlesbar anfordern und mit `jq` auswerten, Befehle auf Fehler prüfen und Skripte so schreiben, dass sie auf verschiedenen Runnern laufen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **CLI** | Kommandozeilenwerkzeug eines Dienstes |
| **Secret** | Zugangsdaten |
| **Idempotenz** | wiederholbar ohne Nebenwirkung |
| **Runner** | Rechner, der CI-Schritte ausführt |

## Material

Eine Attrappe `cloudcli`, die du selbst anlegst und die JSON ausgibt. Kein echtes Cloud-Konto.

## Aufgabe

### Aufgabe 1: Attrappen-CLI

Lege ein Skript an, das eine Cloud-CLI mit JSON-Ausgabe nachahmt.

### Aufgabe 2: Ausgabe auswerten

Lies mit `jq` Werte aus und baue daraus Schleifen.

### Aufgabe 3: Secrets trennen

Lies Zugangsdaten aus der Umgebung und brich ohne sie ab.

### Aufgabe 4: Bootstrap

Schreibe ein Skript, das Voraussetzungen prüft, bevor es etwas tut.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Die Attrappen-CLI und die Skripte liefen. Echte Cloud-, Docker- und Kubernetes-Befehle wurden nicht ausgeführt.*

### Aufgabe 1: Attrappen-CLI

```bash
mkdir -p ~/uebung11/bin && cd ~/uebung11
cat > bin/cloudcli <<'EOF'
#!/bin/bash
# Attrappe: gibt feste JSON-Daten aus, wenn CLOUD_TOKEN gesetzt ist
[ -n "${CLOUD_TOKEN:-}" ] || { echo "nicht angemeldet" >&2; exit 1; }
case "$1" in
  list) echo '[{"name":"web-1","status":"running"},{"name":"db-1","status":"stopped"}]' ;;
  *) echo "unbekannt: $1" >&2; exit 2 ;;
esac
EOF
chmod +x bin/cloudcli
PATH="$PWD/bin:$PATH"
cloudcli list; echo "Exit: $?"
CLOUD_TOKEN=testtoken cloudcli list
```
Erwartet: Ohne Token „nicht angemeldet“ und Exit 1, mit Token das JSON.

### Aufgabe 2: Ausgabe auswerten

```bash
cd ~/uebung11
export PATH="$PWD/bin:$PATH"
export CLOUD_TOKEN=testtoken
cloudcli list | jq -r '.[] | select(.status=="running") | .name'
for name in $(cloudcli list | jq -r '.[].name'); do echo "Prüfe $name"; done
cloudcli list | jq 'map(select(.status=="stopped")) | length'
```
Erwartet: `web-1`; zwei Zeilen „Prüfe …“; die Zahl 1. `jq` muss installiert sein.

### Aufgabe 3: Secrets trennen

```bash
cd ~/uebung11
cat > mit-token.sh <<'EOF'
#!/bin/bash
set -euo pipefail
: "${CLOUD_TOKEN:?Umgebungsvariable CLOUD_TOKEN fehlt}"
echo "Token gesetzt, Länge ${#CLOUD_TOKEN}"
EOF
env -u CLOUD_TOKEN bash mit-token.sh; echo "Exit: $?"
CLOUD_TOKEN=testtoken bash mit-token.sh
```
Erwartet: Ohne Token Abbruch mit Meldung und Exit 1; mit Token die Länge 9. Das Token erscheint nie im Skript.

### Aufgabe 4: Bootstrap

```bash
cd ~/uebung11
cat > bootstrap.sh <<'EOF'
#!/bin/bash
set -euo pipefail
fehlt=0
for werkzeug in bash jq curl git; do
  if command -v "$werkzeug" >/dev/null; then echo "ok:    $werkzeug"
  else echo "fehlt: $werkzeug" >&2; fehlt=1; fi
done
[ "$fehlt" -eq 0 ] || { echo "Voraussetzungen nicht erfüllt" >&2; exit 1; }
echo "Bootstrap kann starten"
EOF
bash bootstrap.sh; echo "Exit: $?"
```
Erwartet: Je Werkzeug eine Zeile; fehlt eines, Abbruch mit Exit 1.

## Hinweise

- Nie `set -x` mit Geheimnissen verwenden: `-x` schreibt Variablen ins Log.
- Befehle für Docker, `kubectl` und Cloud-CLIs sind in diesem Modul nicht ausgeführt; sie stehen im Skript.
- In CI-Systemen Geheimnisse über die geschützte Secret-Verwaltung des Systems setzen.

## Kontrollfragen

1. Warum gibt man `--output json` an und wertet mit `jq` aus?
2. Was ist ein Runner?
3. Warum prüft ein Bootstrap-Skript Voraussetzungen zuerst?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Siehe Erwartung.

**Aufgabe 2:** `web-1`; zwei Namen; ein gestoppter Eintrag.

**Aufgabe 3:** `${#CLOUD_TOKEN}` ist 9 für `testtoken`.

**Aufgabe 4:** Fehlt `jq`, meldet das Skript es und bricht ab.

**Kontrollfragen:** (1) JSON ist stabil und maschinenlesbar, Text ändert sich mit der Version. (2) Der Rechner, der CI-Schritte ausführt. (3) Damit es nicht halbfertig abbricht und einen unklaren Zustand hinterlässt.

</details>

## Erweiterungen

- Ersetze die Attrappe durch ein echtes CLI deines Cloud-Anbieters in einer Testumgebung.
- Erweitere `bootstrap.sh` um Mindestversionen (`bash --version`).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 11.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
