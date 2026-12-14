# Übung Modul 04: Skripting, Variablen und Kontrollstrukturen

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 5 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Ein Skript mit Parametern, Validierung und Funktionen schreiben.
- Arrays, Hashtables, `if`, `switch` und Schleifen verwenden.
- Splatting und Konfigurationsdateien (`.psd1`) nutzen.

## Voraussetzungen

PowerShell 7 und ein Editor. Skript Modul 04.

## Hintergrund

Ein Skript ist eine `.ps1`-Datei. Mit einem `param`-Block bekommt es benannte, typisierte Parameter, die PowerShell prüft. Variablen beginnen mit `$`, **Arrays** halten Listen, **Hashtables** Schlüssel-Wert-Paare. **Splatting** übergibt viele Parameter als Hashtable. Konfiguration legt man in `.psd1`-Dateien ab, die als Datenstruktur importiert werden.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **param** | Parameterblock am Skriptanfang |
| **Hashtable** | `@{ Schluessel = Wert }` |
| **Splatting** | `@Parameter` statt einzelner Argumente |
| **psd1** | PowerShell-Datendatei |

## Material

Übungsordner `uebung04` im temporären Ordner.

## Aufgabe

### Aufgabe 1: Variablen, Arrays, Hashtables

Lege Datenstrukturen an und lies sie.

### Aufgabe 2: Bedingungen und Schleifen

Verarbeite eine Liste mit `if`, `switch` und `foreach`.

### Aufgabe 3: Funktion mit Validierung

Schreibe eine Funktion mit `param` und Validierung.

### Aufgabe 4: Splatting und Konfiguration

Lies Einstellungen aus einer `.psd1`-Datei und rufe damit ein Cmdlet auf.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Variablen, Arrays, Hashtables

```powershell
$ordner = Join-Path ([System.IO.Path]::GetTempPath()) 'uebung04'
New-Item -ItemType Directory -Path $ordner -Force | Out-Null
Set-Location $ordner
$zahlen = 1, 2, 3
$zahlen += 4
$zahlen.Count
$person = @{ Name = 'Anna'; Rolle = 'Admin' }
$person['Name']
$person.Rolle
$person.Keys
[int]$alter = '42'
$alter.GetType().Name
```
Erwartet: `4`, `Anna`, `Admin`, die Schlüssel, und der Typ `Int32`.

### Aufgabe 2: Bedingungen und Schleifen

```powershell
foreach ($n in 1..5) {
    if ($n % 2 -eq 0) { "$n ist gerade" } else { "$n ist ungerade" }
}
foreach ($tag in 'Mo', 'Sa', 'Xx') {
    switch ($tag) {
        'Sa'    { "$tag : Wochenende" }
        'Mo'    { "$tag : Wochenstart" }
        default { "$tag : unbekannt" }
    }
}
$i = 0
while ($i -lt 3) { "Durchlauf $i"; $i++ }
```
Erwartet: fünf Zeilen gerade/ungerade; `Mo : Wochenstart`, `Sa : Wochenende`, `Xx : unbekannt`; drei Durchläufe.

### Aufgabe 3: Funktion mit Validierung

```powershell
function Get-Dateigroesse {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Leaf })][string]$Pfad,
        [ValidateSet('Byte', 'KB', 'MB')][string]$Einheit = 'KB'
    )
    $laenge = (Get-Item -Path $Pfad).Length
    switch ($Einheit) {
        'Byte' { $laenge }
        'KB'   { [math]::Round($laenge / 1KB, 2) }
        'MB'   { [math]::Round($laenge / 1MB, 4) }
    }
}
Set-Content -Path .\test.txt -Value ('x' * 2048)
Get-Dateigroesse -Pfad .\test.txt
Get-Dateigroesse -Pfad .\test.txt -Einheit Byte
Get-Dateigroesse -Pfad .\gibt-es-nicht.txt
Get-Dateigroesse -Pfad .\test.txt -Einheit GB
```
Erwartet: `2` bzw. etwas mehr (inklusive Zeilenumbruch), dann Byte-Wert; die letzten beiden Aufrufe scheitern mit einer Fehlermeldung der Validierung.

### Aufgabe 4: Splatting und Konfiguration

```powershell
Set-Content -Path .\einstellungen.psd1 -Value @'
@{
    Pfad   = '.'
    Filter = '*.txt'
    Recurse = $false
}
'@
$cfg = Import-PowerShellDataFile -Path .\einstellungen.psd1
$cfg.Filter
$p = @{ Path = $cfg.Pfad; Filter = $cfg.Filter; Recurse = $cfg.Recurse }
Get-ChildItem @p | Select-Object Name
```
Erwartet: `*.txt` und die Textdateien im Ordner. `Import-PowerShellDataFile` führt keinen Code aus und ist deshalb sicherer als ein Skript, das man einbindet.

## Hinweise

- `$_` und `$PSItem` sind das aktuelle Objekt; in `foreach` benutzt man die selbst benannte Variable.
- `ValidateScript` und `ValidateSet` prüfen **vor** dem Funktionsrumpf.
- Pfadtrenner: `.\` auf Windows, `./` auf Linux; `Join-Path` ist unabhängig davon.

## Kontrollfragen

1. Was bewirkt `[Parameter(Mandatory)]`?
2. Wie unterscheidet sich `switch` von einer Kette aus `if`?
3. Warum ist `Import-PowerShellDataFile` sicherer als das Einbinden einer Konfiguration als Skript?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `$zahlen += 4` baut ein neues Array; `Count` ist 4.

**Aufgabe 3:** Die Validierung weist falsche Eingaben ab, bevor der Rumpf läuft.

**Aufgabe 4:** Das `@p`-Splatting übergibt die Hashtable als benannte Parameter.

**Kontrollfragen:** (1) Fehlt der Parameter, fragt PowerShell danach oder bricht ab. (2) `switch` vergleicht einen Wert mit mehreren Fällen und führt jeden passenden aus. (3) Die Datei darf nur Daten enthalten; es wird kein Code ausgeführt.

</details>

## Erweiterungen

- Ergänze `[CmdletBinding(SupportsShouldProcess)]` und `-WhatIf`.
- Schreibe die Funktion in eine `.ps1`-Datei und binde sie per Dot-Sourcing ein.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 04.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
