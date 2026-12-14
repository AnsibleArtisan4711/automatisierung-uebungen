# Übung Modul 03: Objekte, Pipeline und Datenverarbeitung

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Objekte mit `Select-Object`, `Where-Object`, `Sort-Object`, `Group-Object` bearbeiten.
- `ForEach-Object` einsetzen.
- Daten als CSV und JSON ex- und importieren.

## Voraussetzungen

PowerShell 7. Skript Modul 03.

## Hintergrund

Die Stärke der Pipeline liegt im Bearbeiten von Objekten: Man wählt Eigenschaften (`Select-Object`), filtert (`Where-Object`), sortiert und gruppiert. Erst am Ende formatiert man für die Ansicht (`Format-Table`); formatierte Ausgabe taugt nicht mehr zur Weiterverarbeitung. Zum Speichern dienen CSV und JSON.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Property** | Eigenschaft eines Objekts |
| **Filter** | Auswahl nach Bedingung |
| **Format-*** | nur für die Anzeige |
| **CSV/JSON** | Austauschformate |

## Material

Testdaten, die du in Aufgabe 1 selbst erzeugst.

## Aufgabe

### Aufgabe 1: Testdaten

Erzeuge eine Liste mit Dateiobjekten in einem Übungsordner.

### Aufgabe 2: Filtern, Sortieren, Gruppieren

Wähle große Dateien aus, sortiere und gruppiere nach Erweiterung.

### Aufgabe 3: Rechnen mit ForEach-Object

Berechne die Größen in KB.

### Aufgabe 4: Export und Import

Speichere das Ergebnis als CSV und JSON und lies es zurück.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Testdaten

```powershell
$ordner = Join-Path ([System.IO.Path]::GetTempPath()) 'uebung03'
New-Item -ItemType Directory -Path $ordner -Force | Out-Null
1..6 | ForEach-Object {
    $text = 'x' * ($_ * 500)
    Set-Content -Path (Join-Path $ordner "datei$_.txt") -Value $text
}
Set-Content -Path (Join-Path $ordner 'notiz.md') -Value 'kurz'
Set-Content -Path (Join-Path $ordner 'log.log') -Value ('l' * 3000)
Get-ChildItem $ordner | Select-Object Name, Length
```
Erwartet: acht Dateien mit unterschiedlicher Länge (`.txt` zwischen etwa 500 und 3000 Byte).

### Aufgabe 2: Filtern, Sortieren, Gruppieren

```powershell
Get-ChildItem $ordner | Where-Object Length -gt 1500 | Sort-Object Length -Descending | Select-Object Name, Length
Get-ChildItem $ordner | Group-Object Extension | Select-Object Name, Count
Get-ChildItem $ordner | Measure-Object -Property Length -Sum -Average -Maximum
```
Erwartet: die größeren Dateien zuerst; Gruppen `.txt`, `.md`, `.log` mit Anzahl; Summe, Durchschnitt und Maximum der Länge.

### Aufgabe 3: Rechnen mit ForEach-Object

```powershell
Get-ChildItem $ordner | ForEach-Object {
    [pscustomobject]@{
        Name = $_.Name
        KB   = [math]::Round($_.Length / 1KB, 2)
    }
} | Sort-Object KB -Descending
```
Erwartet: eine Tabelle mit Name und KB. Das Ergebnis sind wieder Objekte (`pscustomobject`).

### Aufgabe 4: Export und Import

```powershell
$daten = Get-ChildItem $ordner | Select-Object Name, Length
$daten | Export-Csv -Path (Join-Path $ordner 'liste.csv') -NoTypeInformation -Encoding utf8
$daten | ConvertTo-Json | Set-Content -Path (Join-Path $ordner 'liste.json') -Encoding utf8
(Import-Csv (Join-Path $ordner 'liste.csv'))[0].GetType().Name
(Get-Content (Join-Path $ordner 'liste.json') -Raw | ConvertFrom-Json).Count
```
Erwartet: Beim CSV-Import sind alle Werte Text (`Length` ist dann eine Zeichenkette). `ConvertFrom-Json` liefert 8 Einträge: `liste.csv` und `liste.json` entstanden erst nach dem Anlegen von `$daten`.

## Hinweise

- `Format-Table` und `Format-List` erzeugen Anzeige-Objekte; sie stehen am **Ende** einer Pipeline.
- CSV kennt keine Typen: Zahlen kommen als Text zurück und müssen umgewandelt werden.
- `Where-Object Length -gt 1500` ist die Kurzform von `{ $_.Length -gt 1500 }`.

## Kontrollfragen

1. Warum steht `Format-Table` am Ende der Pipeline?
2. Was verliert man beim CSV-Export gegenüber JSON?
3. Wofür steht `$_`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** `Group-Object Extension` liefert drei Gruppen (`.txt` mit 6, `.md` und `.log` mit je 1).

**Aufgabe 3:** `KB` ist eine Zahl und sortiert numerisch.

**Aufgabe 4:** Die Anzahl in JSON ist 8, weil `$daten` vor dem Anlegen von `liste.csv` gebildet wurde; der Typ der CSV-Werte ist `String`.

**Kontrollfragen:** (1) Weil danach keine Datenobjekte mehr ankommen, nur Anzeigebefehle. (2) Typen und Verschachtelung. (3) Das aktuelle Objekt in der Pipeline.

</details>

## Erweiterungen

- Wandle `Length` beim Import mit `[int]` zurück.
- Gruppiere nach Änderungsdatum (Tag) und zähle.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 03.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
