# Übung Modul 08: Security und Hardening für Skripte

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Eingaben prüfen und Command Injection vermeiden.
- Geheimnisse sicher an Skripte übergeben.
- Downloads prüfen und Rechte minimal halten.

## Voraussetzungen

Bash; Testsystem. Skript Modul 08.

## Hintergrund

Skripte laufen oft mit hohen Rechten und verarbeiten fremde Eingaben. Wer eine Eingabe ungeprüft in einen Befehl einsetzt, lässt Fremde Befehle ausführen (**Command Injection**). Geheimnisse gehören nicht in die Befehlszeile (sichtbar in `ps` und History) und nicht in Skriptdateien mit weiten Rechten. Heruntergeladene Dateien prüft man mit Prüfsumme oder Signatur, bevor man sie ausführt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Command Injection** | fremder Befehl über Eingabe |
| **Whitelist** | nur bekannte Werte zulassen |
| **umask** | Standardrechte neuer Dateien |
| **Secret** | Kennwort, Schlüssel, Token |

## Material

Erfundene Testdaten. Keine echten Geheimnisse.

## Aufgabe

### Aufgabe 1: Injection zeigen und beheben

Zeige, wie unsichere Eingabe einen Befehl einschleust, und baue eine sichere Fassung.

### Aufgabe 2: Eingabe prüfen

Prüfe Eingaben mit einer Whitelist.

### Aufgabe 3: Geheimnisse

Übergib ein Geheimnis über eine Datei mit `600` statt über die Befehlszeile.

### Aufgabe 4: Download prüfen

Prüfe eine Datei gegen ihre Prüfsumme, bevor du sie ausführst.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Skripte liefen wie beschrieben.*

### Aufgabe 1: Injection zeigen und beheben

```bash
mkdir -p ~/uebung08 && cd ~/uebung08
cat > unsicher.sh <<'EOF'
#!/bin/bash
# UNSICHER: nur zum Zeigen des Problems
eval "echo Hallo $1"
EOF
cat > sicher.sh <<'EOF'
#!/bin/bash
set -euo pipefail
printf 'Hallo %s\n' "${1:-}"
EOF
bash unsicher.sh 'Welt; echo EINGESCHLEUST'
bash sicher.sh 'Welt; echo EINGESCHLEUST'
```
Erwartet: Beim unsicheren Skript erscheint zusätzlich `EINGESCHLEUST` (ein zweiter Befehl lief). Das sichere gibt den ganzen Text nur aus.

### Aufgabe 2: Eingabe prüfen

```bash
cd ~/uebung08
cat > pruefen.sh <<'EOF'
#!/bin/bash
set -euo pipefail
name="${1:-}"
if [[ ! "$name" =~ ^[a-z][a-z0-9_-]{2,15}$ ]]; then
  echo "ungültiger Name" >&2; exit 2
fi
echo "Name ok: $name"
EOF
for n in anna "a b" 'x;rm' ab ../etc; do bash pruefen.sh "$n" || echo "  abgelehnt: '$n'"; done
```
Erwartet: Nur `anna` wird akzeptiert; alle anderen werden abgelehnt.

### Aufgabe 3: Geheimnisse

```bash
cd ~/uebung08
umask 077
printf 'Testgeheimnis\n' > geheim.txt
stat -c '%a %n' geheim.txt
cat > nutze.sh <<'EOF'
#!/bin/bash
set -euo pipefail
dat="${1:?Datei mit Geheimnis fehlt}"
[ "$(stat -c %a "$dat")" = "600" ] || { echo "Rechte zu weit" >&2; exit 1; }
geheimnis=$(<"$dat")
echo "Länge des Geheimnisses: ${#geheimnis}"
EOF
bash nutze.sh geheim.txt
chmod 644 geheim.txt
bash nutze.sh geheim.txt; echo "Exit: $?"
chmod 600 geheim.txt
```
Erwartet: Rechte `600`, `Länge des Geheimnisses: 13`; bei `644` die Meldung „Rechte zu weit“, Exit 1. Das Geheimnis erscheint nie in einer Befehlszeile.

### Aufgabe 4: Download prüfen

```bash
cd ~/uebung08
printf '#!/bin/bash\necho "Ich bin das heruntergeladene Skript"\n' > installer.sh
sha256sum installer.sh > installer.sha256
sha256sum -c installer.sha256 && bash installer.sh
echo "# manipuliert" >> installer.sh
sha256sum -c installer.sha256 && bash installer.sh || echo "Prüfsumme falsch, nicht ausgeführt"
```
Erwartet: Beim ersten Mal `OK` und die Ausgabe des Skripts; nach der Änderung `FAILED` und die Meldung. Im echten Einsatz stammt die Prüfsumme aus einer **anderen Quelle** als die Datei.

## Hinweise

- `eval` mit Benutzereingaben vermeiden. Das Beispiel dient nur der Warnung.
- Geheimnisse nie als Argument übergeben: `ps` zeigt sie anderen Benutzern.
- `umask 077` wirkt nur in der aktuellen Shell.

## Kontrollfragen

1. Warum ist `eval` gefährlich?
2. Warum prüft man mit einer Whitelist statt einer Blacklist?
3. Wo darf eine Prüfsumme nicht liegen, damit sie schützt?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `eval` setzt den Text zusammen und führt ihn dann erneut aus; das Semikolon trennt Befehle. `printf '%s'` behandelt die Eingabe nur als Daten.

**Aufgabe 2:** Nur Namen, die zum Muster passen, werden angenommen.

**Aufgabe 3:** 13 Zeichen (`Testgeheimnis`).

**Aufgabe 4:** Die geänderte Datei fällt durch.

**Kontrollfragen:** (1) Es führt zusammengesetzten Text als Befehl aus, auch fremden. (2) Eine Blacklist vergisst gefährliche Fälle, eine Whitelist erlaubt nur das Bekannte. (3) Nicht neben der Datei auf derselben Quelle; wer die Datei fälscht, fälscht auch die Summe.

</details>

## Erweiterungen

- Prüfe mit `shellcheck` die Skripte aus diesem Modul.
- Setze `umask 027` und beobachte die Rechte neuer Dateien.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 08.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
