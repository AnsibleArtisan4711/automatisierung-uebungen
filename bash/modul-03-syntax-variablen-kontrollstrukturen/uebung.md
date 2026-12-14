# Übung Modul 03: Syntax, Variablen und Kontrollstrukturen

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 5 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Skripte mit Shebang, Variablen, Arrays und Parameter Expansion schreiben.
- Tests, Schleifen und Funktionen einsetzen.
- Argumente mit `getopts` verarbeiten.

## Voraussetzungen

Bash 4 oder neuer und ein Texteditor. Skript Modul 03.

## Hintergrund

Ein Skript ist eine Textdatei mit einem Shebang in der ersten Zeile. Variablen speichern Werte, Arrays mehrere. Die Shell führt vor jeder Zeile **Expansionen** aus; wer Variablen nicht in Anführungszeichen setzt, riskiert, dass Leerzeichen und Sonderzeichen Werte zerreißen. Bedingungen (`[[ ]]`), Schleifen und Funktionen geben dem Skript Struktur.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Shebang** | `#!/bin/bash` am Anfang |
| **Parameter Expansion** | Muster wie `${var:-x}`, `${var#prefix}` |
| **Array** | Liste von Werten |
| **getopts** | Standardwerkzeug für Optionen |

## Material

Übungsordner `~/uebung03`.

## Aufgabe

### Aufgabe 1: Variablen und Quoting

Schreibe ein Skript, das Variablen mit und ohne Anführungszeichen vergleicht.

### Aufgabe 2: Parameter Expansion und Arrays

Verarbeite einen Dateipfad und eine Liste.

### Aufgabe 3: Tests, Schleifen, Funktionen

Baue eine Funktion mit Bedingung und Schleife.

### Aufgabe 4: Optionen

Verarbeite die Optionen `-n NAME` und `-v` mit `getopts`.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Skripte liefen wie beschrieben.*

### Aufgabe 1: Variablen und Quoting

```bash
mkdir -p ~/uebung03 && cd ~/uebung03
cat > quoting.sh <<'EOF'
#!/bin/bash
name="mein Bericht.txt"
touch "$name"
echo "ohne Quotes:"
printf '[%s]\n' $name
echo "mit Quotes:"
printf '[%s]\n' "$name"
rm -f -- "$name"
EOF
chmod +x quoting.sh
./quoting.sh
```
Erwartet: Ohne Anführungszeichen entstehen zwei Argumente (`[mein]`, `[Bericht.txt]`), mit Anführungszeichen eines.

### Aufgabe 2: Parameter Expansion und Arrays

```bash
cd ~/uebung03
cat > expansion.sh <<'EOF'
#!/bin/bash
pfad="/var/log/app/server.log"
echo "Datei:   ${pfad##*/}"
echo "Ordner:  ${pfad%/*}"
echo "Ohne .log: ${pfad%.log}"
echo "Vorgabe: ${NICHT_GESETZT:-Standardwert}"
liste=(eins zwei "drei vier")
echo "Anzahl:  ${#liste[@]}"
for e in "${liste[@]}"; do echo "- $e"; done
EOF
bash expansion.sh
```
Erwartet: `server.log`, `/var/log/app`, `/var/log/app/server`, `Standardwert`, Anzahl 3, drei Zeilen (die dritte `drei vier`).

### Aufgabe 3: Tests, Schleifen, Funktionen

```bash
cd ~/uebung03
cat > funktion.sh <<'EOF'
#!/bin/bash
ist_zahl() { [[ "$1" =~ ^[0-9]+$ ]]; }
for wert in 7 abc 42 ""; do
  if ist_zahl "$wert"; then echo "'$wert' ist eine Zahl"; else echo "'$wert' ist keine Zahl"; fi
done
i=0
while [ "$i" -lt 3 ]; do echo "Durchlauf $i"; i=$((i+1)); done
EOF
bash funktion.sh
```
Erwartet: `7` und `42` Zahl, `abc` und leer nicht; danach drei Durchläufe.

### Aufgabe 4: Optionen

```bash
cd ~/uebung03
cat > optionen.sh <<'EOF'
#!/bin/bash
name="Welt"; ausfuehrlich=0
while getopts "n:v" opt; do
  case "$opt" in
    n) name="$OPTARG" ;;
    v) ausfuehrlich=1 ;;
    *) echo "Aufruf: $0 [-n NAME] [-v]" >&2; exit 2 ;;
  esac
done
[ "$ausfuehrlich" -eq 1 ] && echo "Modus: ausführlich"
echo "Hallo, $name!"
EOF
bash optionen.sh
bash optionen.sh -n Anna -v
bash optionen.sh -x; echo "Exit: $?"
```
Erwartet: `Hallo, Welt!`; dann `Modus: ausführlich` und `Hallo, Anna!`; bei `-x` eine Fehlermeldung, Exit 2.

## Hinweise

- `printf '%s\n'` ist `echo` vorzuziehen, wenn der Inhalt mit `-` beginnen kann.
- `[[ ]]` ist ein Bash-Feature; in reinem POSIX-`sh` gibt es nur `[ ]`.
- `rm -f -- "$name"`: das `--` beendet die Optionen.

## Kontrollfragen

1. Was liefert `${pfad##*/}`?
2. Warum `"${liste[@]}"` und nicht `${liste[*]}`?
3. Was macht `getopts` mit `OPTARG`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Zwei bzw. ein Argument, siehe Erwartung.

**Aufgabe 2:** `${pfad##*/}` entfernt den längsten Präfix bis `/` (Dateiname), `${pfad%/*}` den kürzesten Suffix ab `/` (Ordner).

**Aufgabe 3:** `[[ "$1" =~ ^[0-9]+$ ]]` ist für leere Eingabe falsch.

**Aufgabe 4:** `getopts` setzt `OPTARG` auf das Argument der Option `-n`.

**Kontrollfragen:** (1) Der Dateiname ohne Pfad. (2) `"${liste[@]}"` hält jedes Element als eigenes Wort, auch mit Leerzeichen. (3) Es enthält das Argument der gerade verarbeiteten Option.

</details>

## Erweiterungen

- Ergänze `-h` für eine Hilfe.
- Schreibe eine Funktion mit `local` Variablen und zeige, dass sie das Original nicht verändert.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 03.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
