# Übung Modul 06: Robuste Skripte und Debugging

| | |
|---|---|
| **Geschätzte Zeit** | 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- `set -euo pipefail` und seine Grenzen erklären.
- Fehler abfangen, loggen und Temporärdateien sicher verwalten.
- Skripte mit `bash -x` debuggen und mit ShellCheck prüfen.

## Voraussetzungen

Bash; `shellcheck` empfohlen (`sudo apt install shellcheck`). Skript Modul 06.

## Hintergrund

Ein robustes Skript bricht bei Fehlern kontrolliert ab, räumt auf und sagt, was passiert ist. `set -e` beendet bei Fehlern, `set -u` bei nicht gesetzten Variablen, `pipefail` bei Fehlern in Pipelines. Diese Schalter sind eine Hilfe, kein Ersatz für eigene Prüfungen. Zum Suchen von Fehlern dienen `bash -x` und ein Linter wie ShellCheck.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **set -e** | Abbruch beim ersten Fehler |
| **set -u** | Abbruch bei nicht gesetzter Variable |
| **mktemp** | sichere Temporärdatei |
| **ShellCheck** | Linter für Shell-Skripte |

## Material

Übungsordner `~/uebung06`.

## Aufgabe

### Aufgabe 1: Strikter Modus

Zeige das Verhalten ohne und mit `set -euo pipefail`.

### Aufgabe 2: Fehlerbehandlung

Schreibe eine Funktion `fehler` und ein Skript mit `trap ... ERR`.

### Aufgabe 3: Temporärdateien

Lege Temporärdaten sicher an und räume sie auf.

### Aufgabe 4: Debugging

Finde einen absichtlichen Fehler mit `bash -x` und ShellCheck.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Skripte liefen wie beschrieben (ShellCheck nachinstalliert).*

### Aufgabe 1: Strikter Modus

```bash
mkdir -p ~/uebung06 && cd ~/uebung06
cat > locker.sh <<'EOF'
#!/bin/bash
cd /gibt/es/nicht
echo "ich laufe trotzdem in $(pwd)"
echo "Variable: $UNGESETZT"
EOF
cat > strikt.sh <<'EOF'
#!/bin/bash
set -euo pipefail
cd /gibt/es/nicht
echo "das sollte nicht erscheinen"
EOF
bash locker.sh; echo "Exit locker: $?"
bash strikt.sh; echo "Exit strikt: $?"
```
Erwartet: Das lockere Skript läuft weiter und gibt trotzdem die Ausgabe; das strikte bricht beim `cd` ab (Exit 1).

### Aufgabe 2: Fehlerbehandlung

```bash
cd ~/uebung06
cat > fehler.sh <<'EOF'
#!/bin/bash
set -euo pipefail
fehler() { echo "FEHLER (Zeile $1): Befehl fehlgeschlagen" >&2; }
trap 'fehler $LINENO' ERR
echo "Schritt 1"
ls /gibt/es/nicht
echo "Schritt 2"
EOF
bash fehler.sh; echo "Exit: $?"
```
Erwartet: `Schritt 1`, die Fehlermeldung von `ls`, danach unsere Meldung mit der Zeilennummer, Exit 2. `Schritt 2` erscheint nicht.

### Aufgabe 3: Temporärdateien

```bash
cd ~/uebung06
cat > temp.sh <<'EOF'
#!/bin/bash
set -euo pipefail
tmpdir=$(mktemp -d)
trap 'rm -rf -- "$tmpdir"' EXIT
echo "Arbeitsordner: $tmpdir"
echo "x" > "$tmpdir/zwischen.txt"
ls "$tmpdir"
echo "$tmpdir" > ../letzter-tmp.txt
EOF
bash temp.sh
ls "$(cat ../letzter-tmp.txt)" 2>&1 | head -1
```
Erwartet: Der Ordner existiert nur während des Skripts; danach meldet `ls`, dass er nicht gefunden wird.

### Aufgabe 4: Debugging

```bash
cd ~/uebung06
cat > buggy.sh <<'EOF'
#!/bin/bash
datei="mein bericht.txt"
touch "$datei"
if [ -f $datei ]; then
  echo "gefunden"
fi
rm -f "$datei"
EOF
bash buggy.sh
bash -x buggy.sh 2>&1 | head -12
shellcheck buggy.sh || true
```
Erwartet: Der Test `[ -f $datei ]` ohne Anführungszeichen zerfällt in zwei Wörter und meldet einen Fehler (`binary operator expected` o. ä.). `bash -x` zeigt die Zeile mit den zerteilten Wörtern, ShellCheck meldet SC2086 (fehlende Anführungszeichen).

## Hinweise

- `set -e` greift nicht in `if`-Bedingungen, `&&`/`||`-Ketten und Subshell-Fällen wie erwartet.
- `trap ERR` wird in Funktionen nur mit `set -E` vererbt.
- `mktemp` und `trap EXIT` immer zusammen verwenden.

## Kontrollfragen

1. Warum ist `set -e` allein keine Fehlerbehandlung?
2. Was macht `set -u` bei `${UNGESETZT}`?
3. Wofür steht SC2086?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Locker läuft weiter (`$(pwd)` zeigt den alten Ordner, `UNGESETZT` bleibt leer); strikt bricht bei `cd` ab. `set -u` würde bei `$UNGESETZT` ebenfalls abbrechen.

**Aufgabe 2:** Der `ERR`-Trap meldet die Zeilennummer.

**Aufgabe 3:** `rm -rf -- "$tmpdir"` räumt beim Beenden auf.

**Aufgabe 4:** Mit `[ -f "$datei" ]` funktioniert die Abfrage.

**Kontrollfragen:** (1) Weil es Ausnahmen gibt (Bedingungen, Pipelines) und es keine Meldung erzeugt. (2) Es bricht mit „unbound variable“ ab. (3) SC2086: Variable ohne Anführungszeichen, Gefahr von Wortzerlegung.

</details>

## Erweiterungen

- Verwende `set -E` und zeige das Verhalten von `trap ERR` in einer Funktion.
- Schreibe ein Logging-Hilfsskript, das mit Zeitstempel und Level ausgibt.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 06.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
