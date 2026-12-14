# Übung Modul 07: Systemadministration mit Bash

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Wiederkehrende Verwaltungsaufgaben (Benutzer, Dienste, Netz, Backup) als Skript ausdrücken.
- Skripte idempotent schreiben, damit mehrfacher Lauf nichts kaputt macht.
- Ein Backup-Skript mit Prüfung bauen.

## Voraussetzungen

Eine VM oder ein Container mit `sudo`. Skript Modul 07. Nur auf Testsystemen.

## Hintergrund

Administrationsskripte sollen vorhersehbar sein. Wichtigste Eigenschaft ist **Idempotenz**: Läuft das Skript ein zweites Mal, ändert es nichts, wenn der Sollzustand schon erreicht ist. Dazu prüft man erst den Zustand und ändert nur bei Abweichung. Backup-Skripte sichern nicht nur, sondern prüfen das Ergebnis.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Idempotenz** | mehrfacher Lauf, gleiches Ergebnis |
| **Sollzustand** | gewünschter Endzustand |
| **Dry-Run** | Probelauf ohne Änderungen |
| **rsync** | Werkzeug für Abgleich und Backup |

## Material

Testkonto `ue-skript` und Ordner `~/uebung07`.

## Aufgabe

### Aufgabe 1: Idempotent anlegen

Schreibe ein Skript, das einen Benutzer nur anlegt, wenn er fehlt.

### Aufgabe 2: Zustand prüfen

Schreibe ein Skript, das Dienst und Port prüft und Exit Codes liefert.

### Aufgabe 3: Backup

Sichere einen Ordner und prüfe das Ergebnis.

### Aufgabe 4: Aufräumen

Entferne das Testkonto wieder.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Die Skripte liefen; Anlegen und Löschen des Testkontos als Root im Container.*

### Aufgabe 1: Idempotent anlegen

```bash
mkdir -p ~/uebung07 && cd ~/uebung07
cat > nutzer.sh <<'EOF'
#!/bin/bash
set -euo pipefail
name="${1:?Aufruf: nutzer.sh NAME}"
if id "$name" >/dev/null 2>&1; then
  echo "unverändert: $name existiert"
else
  sudo useradd -m -s /bin/bash "$name"
  echo "angelegt: $name"
fi
EOF
chmod +x nutzer.sh
./nutzer.sh ue-skript
./nutzer.sh ue-skript
```
Erwartet: Beim ersten Lauf `angelegt`, beim zweiten `unverändert`.

### Aufgabe 2: Zustand prüfen

```bash
cd ~/uebung07
cat > pruefen.sh <<'EOF'
#!/bin/bash
# Aufruf: pruefen.sh HOST PORT
host="${1:-127.0.0.1}"; port="${2:-22}"
if timeout 2 bash -c "exec 3<>/dev/tcp/$host/$port" 2>/dev/null; then
  echo "OK: $host:$port erreichbar"; exit 0
else
  echo "FEHLER: $host:$port nicht erreichbar" >&2; exit 1
fi
EOF
chmod +x pruefen.sh
python3 -m http.server 8077 --bind 127.0.0.1 >/dev/null 2>&1 &
sleep 1
./pruefen.sh 127.0.0.1 8077; echo "Exit: $?"
kill %1
./pruefen.sh 127.0.0.1 8077; echo "Exit: $?"
```
Erwartet: Erst `OK`, Exit 0; nach `kill` `FEHLER`, Exit 1. (`/dev/tcp` ist eine Bash-Funktion, nicht jede Shell hat sie.)

### Aufgabe 3: Backup

```bash
cd ~/uebung07
mkdir -p quelle backup
printf 'a\nb\n' > quelle/a.txt; echo c > quelle/c.txt
cat > sichern.sh <<'EOF'
#!/bin/bash
set -euo pipefail
quelle="${1:?QUELLE fehlt}"; ziel="${2:?ZIEL fehlt}"
stempel=$(date +%Y%m%d-%H%M%S)
zielordner="$ziel/$stempel"
mkdir -p "$zielordner"
rsync -a "$quelle"/ "$zielordner"/
if diff -r "$quelle" "$zielordner" >/dev/null; then
  echo "Backup geprüft: $zielordner"
else
  echo "FEHLER: Backup weicht ab" >&2; exit 1
fi
EOF
chmod +x sichern.sh
./sichern.sh quelle backup
ls backup
```
Erwartet: `Backup geprüft: backup/…`; unter `backup` liegt ein Ordner mit Zeitstempel. `rsync` muss installiert sein.

### Aufgabe 4: Aufräumen

```bash
sudo userdel -r ue-skript
id ue-skript 2>&1 | head -1
rm -rf ~/uebung07
```
Erwartet: `id` meldet, dass der Benutzer nicht existiert.

## Hinweise

- `sudo` im Skript nur dort, wo es nötig ist; besser das ganze Skript als Administrator starten und das dokumentieren.
- `rsync -a` ohne `--delete` löscht nichts im Ziel.
- Zeitstempel im Namen verhindert, dass ein Lauf den vorigen überschreibt.
- Die Warnung „mail spool not found“ von `userdel -r` ist harmlos.

## Kontrollfragen

1. Was macht ein Skript idempotent?
2. Warum prüft das Backup-Skript sein Ergebnis?
3. Was ist der Unterschied zwischen `rsync -a` mit und ohne abschließenden `/`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Der zweite Lauf ändert nichts.

**Aufgabe 2:** Exit 0 bei erreichbarem Port, 1 sonst.

**Aufgabe 3:** `diff -r` ohne Unterschiede, Ordner mit Zeitstempel.

**Kontrollfragen:** (1) Es prüft den Zustand vor der Änderung. (2) Ein Backup, das nicht geprüft ist, kann leer oder unvollständig sein. (3) Mit `/` am Ende der Quelle wird der **Inhalt** kopiert, ohne `/` der Ordner selbst.

</details>

## Erweiterungen

- Ergänze `--dry-run` als Option, die nur anzeigt, was passieren würde.
- Rotiere Backups: lösche Ordner, die älter als sieben Tage sind (erst mit `-print`).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 07.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
