# Übung Modul 01: Grundlagen, Shell und Architektur

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Shell, Terminal und TTY unterscheiden und am laufenden System nachweisen.
- Bash-Version und Umgebung feststellen.
- Den Weg eines Befehls von der Eingabe bis zur Ausführung (Command Lookup) nachvollziehen.

## Voraussetzungen

Linux-Terminal mit Bash 4 oder neuer. Skript Modul 01.

## Hintergrund

Das **Terminal** ist das Fenster, die **Shell** das Programm darin, das deine Eingaben versteht. Bash ist eine von mehreren Shells. Gibst du einen Befehl ein, sucht die Shell der Reihe nach: Alias, Funktion, eingebauter Befehl (Builtin), Datei im `PATH`. Wer das weiß, versteht, warum derselbe Name auf zwei Rechnern etwas anderes tun kann.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Shell** | Programm, das Befehle liest und ausführt |
| **Builtin** | Befehl, der in der Shell selbst steckt |
| **PATH** | Liste der Ordner, in denen Programme gesucht werden |
| **TTY** | Terminal-Gerät |

## Material

Ein Terminal. Keine Dateien.

## Aufgabe

### Aufgabe 1: Shell und Terminal

Stelle fest, welche Shell läuft, welche Version, und an welchem Terminal-Gerät du sitzt.

### Aufgabe 2: Command Lookup

Finde heraus, was `echo`, `ls`, `cd` und `type` jeweils sind (Builtin, Datei, Alias).

### Aufgabe 3: PATH

Lege ein eigenes Programm in einen eigenen Ordner und mache es über den `PATH` auffindbar.

### Aufgabe 4: Hilfe

Lies die Hilfe zu einem Builtin und einem externen Befehl.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Aufgabe 1: Shell und Terminal

```bash
echo "$SHELL"
echo "$BASH_VERSION"
ps -p $$ -o comm=
tty
```
Erwartet: `$BASH_VERSION` nennt eine Versionsnummer, `ps` den Namen `bash`, `tty` ein Gerät wie `/dev/pts/0` (in manchen Umgebungen „not a tty“).

### Aufgabe 2: Command Lookup

```bash
type echo ls cd type
type -a echo
command -v ls cd
```
Erwartet: `cd` und `type` sind Builtins, `ls` ist eine Datei (oder ein Alias, falls so eingerichtet), `echo` gibt es sowohl als Builtin als auch als Datei `/usr/bin/echo`.

### Aufgabe 3: PATH

```bash
mkdir -p ~/uebung01/bin
cat > ~/uebung01/bin/hallo <<'EOF'
#!/bin/bash
echo "Hallo aus dem eigenen PATH-Ordner"
EOF
chmod +x ~/uebung01/bin/hallo
hallo
PATH="$HOME/uebung01/bin:$PATH"
hallo
type hallo
```
Erwartet: Der erste Aufruf meldet „command not found“, nach der `PATH`-Änderung funktioniert er. Die Änderung gilt nur in dieser Sitzung.

### Aufgabe 4: Hilfe

```bash
help cd | head -5
man ls | head -10
ls --help | head -5
```
Fehlen die Handbuchseiten (minimale Systeme), melde das als Beobachtung und nutze `--help`.

## Hinweise

- Eine Änderung am `PATH` gilt nur in der aktuellen Shell. Dauerhaft wird sie in `~/.bashrc` gesetzt.
- Den aktuellen Ordner (`.`) gehört nicht in den `PATH`.
- `$SHELL` zeigt die Login-Shell, nicht unbedingt die laufende.

## Kontrollfragen

1. Warum kann `echo` zugleich ein Builtin und eine Datei sein?
2. Was passiert, wenn zwei Ordner im `PATH` ein Programm gleichen Namens enthalten?
3. Worin unterscheidet sich `$SHELL` von `ps -p $$`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Systemabhängig; richtig ist, wenn Shell, Version und Gerät aus den Befehlen stammen.

**Aufgabe 2:** `cd` und `type` sind Builtins (`cd` muss es sein, weil der Wechsel des Ordners die laufende Shell betreffen muss); `ls` ist eine Datei.

**Aufgabe 3:** Nach der `PATH`-Änderung findet die Shell `hallo` im neuen Ordner.

**Kontrollfragen:** (1) Die Shell bietet `echo` selbst an (schneller), die Datei gibt es zusätzlich für andere Programme. (2) Es gewinnt der Ordner, der im `PATH` zuerst steht. (3) `$SHELL` ist die Login-Shell aus der Benutzerverwaltung, `ps -p $$` nennt den Prozess, der gerade läuft.

</details>

## Erweiterungen

- Prüfe mit `shopt login_shell` und `echo $0`, ob deine Sitzung eine Login-Shell ist.
- Lege in `~/.bashrc` einen Alias an und überlege, warum er in einem Skript nicht gilt.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 01.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
