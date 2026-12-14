# Übung Modul 04: Pipelines, Redirection und Prozesse

| | |
|---|---|
| **Geschätzte Zeit** | 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Streams umleiten und Pipelines bauen.
- Exit Codes in Pipelines auswerten (`pipefail`).
- Hintergrundjobs, Subshells, `trap` und Signale einsetzen.

## Voraussetzungen

Bash. Skript Modul 04.

## Hintergrund

Die drei Standardströme lassen sich in Dateien oder andere Programme umleiten. In einer Pipeline zählt ohne weitere Einstellung nur der Exit Code des **letzten** Befehls; mit `set -o pipefail` bemerkt man Fehler früher. **Subshells** sind Kindprozesse, deren Variablen die Elternshell nicht sieht. Mit `trap` reagiert ein Skript auf Signale und räumt beim Beenden auf.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **pipefail** | Pipeline schlägt fehl, sobald ein Teil fehlschlägt |
| **Subshell** | Kind-Shell mit eigener Variablenkopie |
| **Signal** | Nachricht an einen Prozess |
| **trap** | Handler für Signale und Beenden |

## Material

Übungsordner `~/uebung04`.

## Aufgabe

### Aufgabe 1: Umleitung

Trenne Standardausgabe und Fehlerausgabe.

### Aufgabe 2: Pipeline und Exit Code

Zeige, wie `pipefail` den Exit Code verändert.

### Aufgabe 3: Subshell und Substitution

Zeige, dass eine Subshell die Variable der Eltern nicht verändert.

### Aufgabe 4: trap

Räume mit `trap` eine temporäre Datei auf, auch beim Abbruch.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Aufgabe 1: Umleitung

```bash
mkdir -p ~/uebung04 && cd ~/uebung04
ls /etc/hostname /gibt/es/nicht > aus.txt 2> fehler.txt
cat aus.txt
cat fehler.txt
ls /etc/hostname /gibt/es/nicht > beides.txt 2>&1
wc -l beides.txt
echo "log1" >> log.txt; echo "log2" >> log.txt
cat log.txt
```
Erwartet: `aus.txt` enthält `/etc/hostname`, `fehler.txt` eine Fehlermeldung, `beides.txt` zwei Zeilen, `log.txt` beide Einträge (angehängt).

### Aufgabe 2: Pipeline und Exit Code

```bash
cd ~/uebung04
false | true; echo "ohne pipefail: $?"
set -o pipefail
false | true; echo "mit pipefail:  $?"
set +o pipefail
echo "a b c" | tr ' ' '\n' | sort -r
```
Erwartet: ohne `pipefail` Exit 0, mit `pipefail` Exit 1; dann `c`, `b`, `a`.

### Aufgabe 3: Subshell und Substitution

```bash
x=1
( x=2; echo "in der Subshell: $x" )
echo "danach:          $x"
heute=$(date +%F)
echo "Datum: $heute"
n=$(ls /etc | wc -l)
echo "Einträge in /etc: $n"
```
Erwartet: In der Subshell `2`, danach wieder `1`.

### Aufgabe 4: trap

```bash
cd ~/uebung04
cat > aufraeumen.sh <<'EOF'
#!/bin/bash
tmp=$(mktemp)
trap 'rm -f "$tmp"; echo "aufgeräumt: $tmp"' EXIT
trap 'echo "Signal erhalten"; exit 130' INT TERM
echo "Arbeit in $tmp"
echo "daten" > "$tmp"
sleep 1
EOF
bash aufraeumen.sh
```
Erwartet: Das Skript meldet die temporäre Datei und beim Beenden `aufgeräumt: ...`. Die Datei existiert danach nicht mehr (`ls` auf den Pfad meldet einen Fehler).

## Hinweise

- `trap ... EXIT` läuft auch bei Fehlern und `exit`, aber nicht bei `kill -9`.
- `set -o pipefail` ist ein Bash-Feature und nicht POSIX.
- `2>&1` muss **hinter** der Umleitung der Standardausgabe stehen.

## Kontrollfragen

1. Warum ändert eine Subshell die Variable der Elternshell nicht?
2. Was ist der Unterschied zwischen `>` und `>>`?
3. Welche Signale lassen sich nicht abfangen?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** Ohne `pipefail` zählt der letzte Befehl (`true` → 0), mit `pipefail` der erste fehlgeschlagene (`false` → 1).

**Aufgabe 3:** `( ... )` startet eine Kindshell mit einer Kopie der Variablen.

**Aufgabe 4:** `mktemp` legt eine Datei an, `trap EXIT` löscht sie beim Beenden.

**Kontrollfragen:** (1) Die Subshell ist ein eigener Prozess mit einer Kopie der Umgebung. (2) `>` überschreibt, `>>` hängt an. (3) `SIGKILL` und `SIGSTOP`.

</details>

## Erweiterungen

- Lege eine Named Pipe an (`mkfifo`) und lasse zwei Terminals darüber kommunizieren.
- Teste `trap` mit `kill -TERM` auf das laufende Skript.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 04.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
