# Übung Modul 12: Migration, Kosten, Skalierung und BCDR

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Skripte inventarisieren und bewerten.
- Ein Legacy-Skript schrittweise modernisieren.
- Betriebsübergabe und Wiederanlauf für Skripte dokumentieren.

## Voraussetzungen

Bash. Skript Modul 12.

## Hintergrund

Skripte wachsen oft ungeplant und sind irgendwann Teil des Betriebs. Wer sie übernimmt oder ablöst, braucht ein **Inventar** (Was gibt es, wer nutzt es, was passiert bei Ausfall?), eine Bewertung nach Risiko und Nutzen und für wichtige Skripte eine **Wiederanlaufbeschreibung**. Modernisierung gelingt in kleinen, überprüfbaren Schritten.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Inventar** | Liste aller Skripte mit Zweck und Besitzer |
| **Legacy** | alter, wenig gepflegter Bestand |
| **BCDR** | Business Continuity und Disaster Recovery |
| **Übergabe** | Dokumentation für den Betrieb |

## Material

Ein kleines Legacy-Skript, das du selbst anlegst.

## Aufgabe

### Aufgabe 1: Inventar

Erstelle ein Inventar der Skripte eines Ordners.

### Aufgabe 2: Legacy modernisieren

Verbessere ein altes Skript in drei Schritten und weise jeden Schritt nach.

### Aufgabe 3: Übergabeblatt

Schreibe ein Übergabeblatt für ein Skript.

### Aufgabe 4: Wiederanlauf

Beschreibe den Wiederanlauf nach einem Ausfall.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Aufgabe 1: Inventar

```bash
mkdir -p ~/uebung12/skripte && cd ~/uebung12
printf '#!/bin/bash\necho a\n' > skripte/a.sh
printf '#!/bin/sh\necho b\n' > skripte/b.sh
printf 'echo c\n' > skripte/c.sh
chmod +x skripte/a.sh
echo "Datei;Shebang;ausführbar;Zeilen" > inventar.csv
for f in skripte/*.sh; do
  shebang=$(head -n1 "$f" | grep -o '^#!.*' || echo "keiner")
  [ -x "$f" ] && ex=ja || ex=nein
  printf '%s;%s;%s;%s\n' "$f" "$shebang" "$ex" "$(wc -l < "$f")" >> inventar.csv
done
column -s';' -t inventar.csv
```
Erwartet: Eine Tabelle mit drei Zeilen; `c.sh` hat keinen Shebang und ist nicht ausführbar. Ergänze in einer Tabellenkalkulation Zweck, Besitzer und Risiko.

### Aufgabe 2: Legacy modernisieren

```bash
cd ~/uebung12
cat > alt.sh <<'EOF'
cd $1
rm -f daten.tmp
echo fertig
EOF
cat > neu.sh <<'EOF'
#!/bin/bash
set -euo pipefail
ordner="${1:?Aufruf: neu.sh ORDNER}"
[ -d "$ordner" ] || { echo "kein Ordner: $ordner" >&2; exit 1; }
cd -- "$ordner"
rm -f daten.tmp
echo "fertig"
EOF
mkdir -p wegwerf
touch wegwerf/daten.tmp
( cd wegwerf && bash ../alt.sh /gibt/es/nicht; echo "Exit: $?"; ls )
touch wegwerf/daten.tmp
( cd wegwerf && bash ../neu.sh /gibt/es/nicht; echo "Exit: $?"; ls )
```
Der Test läuft im Ordner `wegwerf`, damit nichts Wichtiges betroffen ist. Erwartet: Das alte Skript meldet den `cd`-Fehler, **löscht `daten.tmp` aber trotzdem im aktuellen Ordner** und meldet „fertig“ mit Exit 0 (danach ist `ls` leer). Das neue Skript bricht mit „kein Ordner“ ab (Exit 1), `daten.tmp` bleibt erhalten. Im Ernstfall stünde dort statt `daten.tmp` ein Platzhalter wie `*`, und der Schaden wäre groß.

### Aufgabe 3: Übergabeblatt

Lege `uebergabe.md` an und beantworte für ein Skript deiner Wahl:

1. Zweck und Auslöser (manuell, Cron, CI)?
2. Eingaben, Ausgaben, Exit Codes?
3. Benötigte Rechte und Geheimnisse?
4. Abhängigkeiten (Werkzeuge, Versionen)?
5. Logs und Alarmierung?
6. Wer ist Ansprechpartner?

### Aufgabe 4: Wiederanlauf

Beschreibe in `wiederanlauf.md`:

1. Was gilt als Ausfall?
2. Wo liegen Skript, Konfiguration und Daten, und wo die Sicherung?
3. Die Schritte zur Wiederherstellung in Reihenfolge, mit Befehlen.
4. Wie prüfst du, dass es wieder läuft?
5. Wann hast du die Wiederherstellung zuletzt geübt?

## Hinweise

- Das Legacy-Beispiel ist absichtlich gefährlich. Nie `rm -rf *` nach einem ungeprüften `cd` verwenden.
- Inventare veralten; ein Datum und ein Verantwortlicher gehören dazu.
- `column` gehört zu `util-linux` bzw. `bsdextrautils`; fehlt es, genügt `cat inventar.csv`.
- Bei Modernisierung jeden Schritt einzeln testen und versionieren.

## Kontrollfragen

1. Warum ist `cd $1; rm ...` ohne Prüfung gefährlich?
2. Was gehört in ein Übergabeblatt?
3. Wie überprüfst du einen Wiederanlauf?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `column` zeigt die Spalten; `c.sh` fällt durch fehlenden Shebang auf.

**Aufgabe 2:** Der Schutz besteht aus Prüfung der Eingabe, `set -euo pipefail` und `cd --` mit Fehlerabbruch.

**Aufgabe 3 und 4:** Keine feste Lösung; geprüft werden Vollständigkeit und Konkretheit.

**Kontrollfragen:** (1) Schlägt `cd` fehl, läuft der `rm`-Befehl im aktuellen Ordner. (2) Zweck, Eingaben, Rechte, Abhängigkeiten, Logs, Ansprechpartner. (3) Indem man ihn in einer Testumgebung tatsächlich durchführt und das Ergebnis prüft.

</details>

## Erweiterungen

- Prüfe mit ShellCheck alle Skripte im Inventar und ergänze die Anzahl der Funde.
- Lege fest, welche Skripte du ablösen würdest und warum.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 12.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
