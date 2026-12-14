# Übung Modul 10: Automation, Scheduling und CI/CD

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Wiederkehrende Aufgaben mit Cron und systemd-Timern einplanen.
- Skripte parallelisieren und in einer Git-Hook-Kette einsetzen.
- Ein Skript als CI/CD-Schritt (Exit Code, Ausgabe) gestalten.

## Voraussetzungen

Bash, Git; für Timer ein System mit systemd (VM). Skript Modul 10.

## Hintergrund

Automatisierung heißt, dass etwas **ohne Eingreifen** läuft. Dazu braucht ein Skript eine klare Umgebung (kein Terminal, kein `PATH` wie in der Sitzung), eindeutige Exit Codes und Logs. **Cron** und **systemd-Timer** starten Aufgaben zeitgesteuert, **Git-Hooks** bei Ereignissen im Repository, CI/CD-Systeme bei Commits. Wiederholungen müssen sicher sein, nicht zwei Läufe gleichzeitig starten.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Cron** | klassischer Zeitplaner |
| **Timer** | Zeitsteuerung durch systemd |
| **Hook** | Skript bei Git-Ereignis |
| **Lock** | Sperre gegen Doppelstart |

## Material

Übungsordner `~/uebung10`; ein leeres Git-Repository für Aufgabe 3.

## Aufgabe

### Aufgabe 1: Cron-Eintrag

Plane ein Skript alle fünf Minuten ein und entferne es wieder.

### Aufgabe 2: Parallel und mit Sperre

Starte Aufgaben parallel und verhindere Doppelstarts.

### Aufgabe 3: Git-Hook

Lasse einen Pre-Commit-Hook Skripte prüfen.

### Aufgabe 4: CI-Schritt

Gestalte ein Skript als Schritt mit sauberem Exit Code.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. `flock`, Parallelisierung und Git-Hook liefen. Der Cron-Eintrag wurde nicht über einen laufenden Cron-Dienst geprüft.*

### Aufgabe 1: Cron-Eintrag

```bash
mkdir -p ~/uebung10 && cd ~/uebung10
cat > job.sh <<'EOF'
#!/bin/bash
echo "$(date '+%F %T') Job lief" >> "$HOME/uebung10/job.log"
EOF
chmod +x job.sh
( crontab -l 2>/dev/null; echo "*/5 * * * * $HOME/uebung10/job.sh" ) | crontab -
crontab -l
crontab -l | grep -v 'uebung10/job.sh' | crontab -
crontab -l
```
Der Eintrag läuft erst, wenn der Cron-Dienst aktiv ist. In einem Container fehlt oft der Dienst. Entferne den Eintrag am Ende wieder, wie im letzten Befehl.

### Aufgabe 2: Parallel und mit Sperre

```bash
cd ~/uebung10
cat > parallel.sh <<'EOF'
#!/bin/bash
set -euo pipefail
exec 9>"/tmp/uebung10.lock"
flock -n 9 || { echo "läuft schon" >&2; exit 1; }
arbeit() { sleep 1; echo "fertig: $1"; }
for i in 1 2 3; do arbeit "$i" & done
wait
echo "alle fertig"
EOF
time bash parallel.sh
( bash parallel.sh & sleep 0.2; bash parallel.sh; wait )
```
Erwartet: Drei Aufgaben laufen gleichzeitig (Gesamtzeit etwa 1 s statt 3 s). Beim zweiten Aufruf, während der erste läuft, erscheint „läuft schon“ (Exit 1).

### Aufgabe 3: Git-Hook

```bash
cd ~/uebung10
rm -rf repo && git init -q repo && cd repo
git config user.email "uebung@example.invalid"; git config user.name "Uebung"
cat > .git/hooks/pre-commit <<'EOF'
#!/bin/bash
for f in $(git diff --cached --name-only --diff-filter=AM | grep '\.sh$' || true); do
  bash -n "$f" || { echo "Syntaxfehler in $f" >&2; exit 1; }
done
EOF
chmod +x .git/hooks/pre-commit
printf '#!/bin/bash\necho ok\n' > gut.sh
git add gut.sh && git commit -q -m "gut" && echo "Commit 1 ok"
printf '#!/bin/bash\nif then\n' > schlecht.sh
git add schlecht.sh && git commit -q -m "schlecht" || echo "Commit 2 abgelehnt"
```
Erwartet: Der erste Commit klappt, der zweite wird wegen des Syntaxfehlers abgelehnt.

### Aufgabe 4: CI-Schritt

```bash
cd ~/uebung10
cat > ci-schritt.sh <<'EOF'
#!/bin/bash
set -euo pipefail
echo "::group::Prüfung"
for f in "$@"; do
  bash -n "$f"
  echo "OK $f"
done
echo "::endgroup::"
EOF
bash ci-schritt.sh job.sh parallel.sh; echo "Exit: $?"
bash ci-schritt.sh repo/schlecht.sh; echo "Exit: $?"
```
Erwartet: Bei guten Skripten Exit 0; bei einem Syntaxfehler Exit ungleich 0. CI-Systeme bewerten den Schritt am Exit Code.

## Hinweise

- Cron läuft mit minimalem `PATH`; im Skript volle Pfade oder `PATH` setzen.
- `flock` verhindert Doppelstarts, ist aber nicht überall installiert.
- Wäre `bash -n "$f" && echo OK` geschrieben, würde `set -e` den Fehler **nicht** bemerken: Fehler auf der linken Seite von `&&` zählen nicht.
- Hooks liegen in `.git/hooks` und werden nicht mit dem Repository verteilt; für Teams eigenen Hook-Ordner mit `core.hooksPath` verwenden.

## Kontrollfragen

1. Warum läuft ein Skript in Cron anders als im Terminal?
2. Wozu dient `wait`?
3. Wie ist ein Git-Hook von einem CI-Schritt zu unterscheiden?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `crontab -l` zeigt den Eintrag und danach den alten Stand.

**Aufgabe 2:** Gesamtzeit etwa 1 s; zweiter Lauf meldet „läuft schon“.

**Aufgabe 3:** `bash -n` prüft nur die Syntax; der zweite Commit scheitert.

**Aufgabe 4:** Exit 0 bzw. ungleich 0.

**Kontrollfragen:** (1) Keine Sitzung, kein Terminal, kleinere Umgebung (`PATH`). (2) Es wartet auf alle Hintergrundprozesse. (3) Ein Hook läuft lokal bei einem Ereignis im Repository, ein CI-Schritt auf einem Server nach dem Push.

</details>

## Erweiterungen

- Richte einen systemd-Timer mit `systemd-run --user --on-calendar` ein (nur auf einem System mit systemd).
- Setze `core.hooksPath` auf einen versionierten Ordner.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 10.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
