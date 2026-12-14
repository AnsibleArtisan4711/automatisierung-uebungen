# Übung Modul 05: Textverarbeitung mit grep, sed, awk und jq

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 5 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Text mit `grep`, `sed` und `awk` filtern und umformen.
- CSV-Daten mit Standardwerkzeugen auswerten.
- JSON mit `jq` lesen.

## Voraussetzungen

Bash, `jq` installiert (`sudo apt install jq`). Skript Modul 05.

## Hintergrund

Die Werkzeuge `grep` (suchen), `sed` (ersetzen) und `awk` (Spalten, Rechnen) sind die Standardfilter der Shell. Sie lesen Zeilen und geben Zeilen aus und lassen sich per Pipe verketten. Strukturierte Daten wie JSON sollte man nicht mit `grep` zerlegen, sondern mit einem passenden Werkzeug (`jq`).

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Regex** | Muster zur Textsuche |
| **Feldtrenner** | Zeichen zwischen Spalten |
| **jq** | Filter für JSON |
| **CSV** | Tabelle als Text mit Trennzeichen |

## Material

Erfundene Testdaten (CSV, Log und JSON), die du anlegst.

## Aufgabe

### Aufgabe 1: Testdaten

Lege eine CSV-Datei, ein Logfile und eine JSON-Datei an.

### Aufgabe 2: grep und sed

Finde Fehlerzeilen und ersetze Text.

### Aufgabe 3: awk

Summiere und gruppiere Spalten der CSV.

### Aufgabe 4: jq

Lies Werte aus der JSON-Datei und baue eine neue Ausgabe.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben (`jq` nachinstalliert).*

### Aufgabe 1: Testdaten

```bash
mkdir -p ~/uebung05 && cd ~/uebung05
cat > umsatz.csv <<'EOF'
region,produkt,menge,preis
Nord,Tisch,2,120.50
Süd,Stuhl,10,45.00
Nord,Stuhl,4,45.00
West,Tisch,1,120.50
EOF
cat > app.log <<'EOF'
2026-12-01 10:00:01 INFO  Start
2026-12-01 10:00:05 ERROR Datenbank nicht erreichbar
2026-12-01 10:01:00 WARN  Wiederholung 1
2026-12-01 10:01:30 ERROR Zeitüberschreitung
EOF
cat > nutzer.json <<'EOF'
{"nutzer":[{"name":"Anna","rolle":"admin","aktiv":true},{"name":"Ben","rolle":"gast","aktiv":false}]}
EOF
ls
```

### Aufgabe 2: grep und sed

```bash
cd ~/uebung05
grep -c ERROR app.log
grep -n 'ERROR' app.log
grep -E 'ERROR|WARN' app.log | wc -l
grep -v INFO app.log | head -2
sed 's/ERROR/FEHLER/' app.log
sed -n '2,3p' app.log
sed 's/^[0-9-]* //' app.log | head -2
```
Erwartet: 2 ERROR-Zeilen; `grep -n` zeigt die Zeilennummern 2 und 4; drei Zeilen mit ERROR oder WARN.

### Aufgabe 3: awk

```bash
cd ~/uebung05
awk -F, 'NR>1 {summe += $3*$4} END {printf "Gesamt: %.2f\n", summe}' umsatz.csv
awk -F, 'NR>1 {u[$1] += $3*$4} END {for (r in u) printf "%s %.2f\n", r, u[r]}' umsatz.csv | sort
awk -F, 'NR>1 && $3>=4 {print $2}' umsatz.csv
cut -d, -f2 umsatz.csv | tail -n +2 | sort | uniq -c
```
Erwartet: Gesamt 2*120,50 + 10*45 + 4*45 + 120,50 = 241,00 + 450,00 + 180,00 + 120,50 = 991,50; je Region Nord 421,00, Süd 450,00, West 120,50.

### Aufgabe 4: jq

```bash
cd ~/uebung05
jq '.nutzer[].name' nutzer.json
jq -r '.nutzer[] | select(.aktiv) | .name' nutzer.json
jq '.nutzer | length' nutzer.json
jq -r '.nutzer[] | "\(.name): \(.rolle)"' nutzer.json
```
Erwartet: zwei Namen mit Anführungszeichen; mit `-r` ohne; nur `Anna` ist aktiv; Länge 2; Zeilen `Anna: admin` und `Ben: gast`.

## Hinweise

- Kommazahlen mit Dezimalkomma verarbeitet `awk` je nach Locale unterschiedlich. Die Übung nutzt Dezimalpunkte.
- `sed -i` ändert die Datei; zuerst ohne `-i` testen.
- JSON nie mit `grep` oder `sed` zerlegen.

## Kontrollfragen

1. Was bedeutet `NR>1` in `awk`?
2. Wann nimmst du `grep -E`, wann `grep -F`?
3. Warum `jq -r`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** `grep -c ERROR` → 2; `grep -n` → `2:` und `4:`; `grep -E 'ERROR|WARN' | wc -l` → 3.

**Aufgabe 3:** Gesamt 991,50 (`Gesamt: 991.50`); Nord 421.00, Süd 450.00, West 120.50; `Stuhl` (menge ≥ 4: Süd 10, Nord 4) wird zweimal ausgegeben; Der Zähler (`cut … | uniq -c`) zeigt `Stuhl` 2 und `Tisch` 2; die Kopfzeile entfällt durch `tail -n +2`.

**Aufgabe 4:** Siehe Erwartung.

**Kontrollfragen:** (1) Zeilennummer größer 1, überspringt die Kopfzeile. (2) `-F` sucht einen festen Text ohne Regex, `-E` erweiterte Muster. (3) `-r` gibt rohen Text ohne Anführungszeichen aus.

</details>

## Erweiterungen

- Zähle mit `awk` die Zeilen je Loglevel.
- Wandle die CSV mit `jq -R` in JSON.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 05.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
