# Übung Modul 02: Dateisystem, Navigation und Textwerkzeuge

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Im Dateisystem navigieren, suchen, kopieren und Rechte setzen.
- Texte mit `cat`, `head`, `tail` und `less` ansehen.
- Archive und Prüfsummen erzeugen und prüfen.

## Voraussetzungen

Linux-Terminal. Skript Modul 02.

## Hintergrund

Das Dateisystem ist ein einziger Baum ab `/`. Befehle zum Suchen und Kopieren arbeiten mit Pfaden, Rechten und Zeitstempeln. **Prüfsummen** zeigen, ob eine Datei unverändert ist; Archive bündeln und komprimieren viele Dateien. Wer diese Werkzeuge beherrscht, kann Daten sicher bewegen und prüfen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Absoluter Pfad** | beginnt bei `/` |
| **Relativer Pfad** | bezieht sich auf den aktuellen Ordner |
| **Prüfsumme** | Fingerabdruck einer Datei |
| **Inode** | Verwaltungseintrag einer Datei |

## Material

Übungsordner `~/uebung02` mit Beispieldateien, die du anlegst.

## Aufgabe

### Aufgabe 1: Struktur anlegen

Lege einen Ordnerbaum mit Beispieldateien an und navigiere darin.

### Aufgabe 2: Suchen

Finde Dateien nach Name, Größe und Alter.

### Aufgabe 3: Rechte

Setze Rechte so, dass nur der Eigentümer schreiben darf.

### Aufgabe 4: Archiv und Prüfsumme

Packe den Ordner, bilde eine Prüfsumme und weise eine Veränderung nach.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Aufgabe 1: Struktur anlegen

```bash
mkdir -p ~/uebung02/{doku,daten/2026,tmp}
cd ~/uebung02
printf 'Zeile %s\n' 1 2 3 4 5 6 7 8 9 10 > daten/zahlen.txt
echo "Notiz" > doku/notiz.txt
echo "Bericht" > daten/2026/bericht.txt
ls -R
head -n 3 daten/zahlen.txt
tail -n 2 daten/zahlen.txt
wc -l daten/zahlen.txt
```
Erwartet: `head` zeigt `Zeile 1` bis `Zeile 3`, `tail` `Zeile 9` und `Zeile 10`, `wc -l` den Wert 10.

### Aufgabe 2: Suchen

```bash
cd ~/uebung02
find . -name '*.txt'
find . -type f -size -2k
find . -type f -mmin -5
find . -type d
```
Erwartet: Alle Beispieldateien sind `.txt`, kleiner als 2 KiB und frisch angelegt. (`-size -1k` würde nur leere Dateien treffen, weil `find` auf ganze Blöcke aufrundet.)

### Aufgabe 3: Rechte

```bash
cd ~/uebung02
chmod 644 doku/notiz.txt
chmod go-w daten/zahlen.txt
chmod 600 daten/2026/bericht.txt
stat -c '%a %A %n' doku/notiz.txt daten/zahlen.txt daten/2026/bericht.txt
```
Erwartet: `644`, `644` und `600` mit den passenden Zeichenfolgen.

### Aufgabe 4: Archiv und Prüfsumme

```bash
cd ~/uebung02
tar -czf ../uebung02.tar.gz -C ~ uebung02
sha256sum ../uebung02.tar.gz | tee ../uebung02.sha256
sha256sum -c ../uebung02.sha256
echo "x" >> daten/zahlen.txt
tar -czf ../uebung02-neu.tar.gz -C ~ uebung02
sha256sum ../uebung02-neu.tar.gz
```
Erwartet: Die Prüfung meldet `OK`. Die neue Prüfsumme ist eine andere. Der erste Befehl mit `-C ~` packt den Ordner ohne den absoluten Pfad.

## Hinweise

- `find ... -delete` oder `-exec rm` erst nach einer Probe mit `-print` verwenden.
- Eine Prüfsumme beweist Unverändertheit, nicht Herkunft. Herkunft belegt nur eine Signatur.
- `tar` mit `-C` wechselt vor dem Packen den Ordner.

## Kontrollfragen

1. Warum gibt `find . -name *.txt` ohne Anführungszeichen manchmal falsche Ergebnisse?
2. Wozu dient `sha256sum -c`?
3. Was bedeutet `chmod 600`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Siehe Erwartung.

**Aufgabe 2:** Die `find`-Aufrufe liefern die drei `.txt`-Dateien, bzw. alle drei als klein/frisch.

**Aufgabe 3:** `stat` zeigt `644`, `644`, `600`.

**Aufgabe 4:** `uebung02.tar.gz: OK`; nach der Änderung weicht die Prüfsumme des neuen Archivs ab. (Ein Archiv derselben Daten kann sich auch wegen Zeitstempeln unterscheiden, ein Vergleich nach dem Ändern ist also keine Beweisführung über den Inhalt, sondern zeigt nur, dass sich etwas geändert hat.)

**Kontrollfragen:** (1) Die Shell würde `*.txt` im aktuellen Ordner selbst auflösen, bevor `find` es sieht. (2) Es prüft eine Datei gegen die in der Prüfsummendatei gespeicherte Summe. (3) Eigentümer darf lesen und schreiben, sonst niemand.

</details>

## Erweiterungen

- Ersetze `gzip` durch `xz` und vergleiche Größe und Dauer.
- Berechne die Prüfsumme aller Dateien eines Ordners mit `find ... -exec sha256sum {} +`.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 02.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
