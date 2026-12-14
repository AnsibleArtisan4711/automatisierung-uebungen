# Übung Modul 09: Monitoring, Logging und Troubleshooting

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Strukturiertes Logging in Skripten umsetzen.
- PowerShell-Streams umleiten.
- Exit Codes und Status liefern.

## Voraussetzungen

PowerShell 7. Eventlog-Teil nur unter Windows. Skript Modul 09.

## Hintergrund

PowerShell hat mehrere **Streams**: Erfolg (1), Fehler (2), Warnung (3), Verbose (4), Debug (5) und Information (6). Man kann sie getrennt umleiten und so Nutz- und Protokolldaten trennen. Ein Skript sollte für Automatisierung einen **Exit Code** zurückgeben: 0 für Erfolg, andere Werte für Fehler. Strukturierte Protokollzeilen (Zeitstempel, Stufe, Text) lassen sich später auswerten.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Stream** | Ausgabekanal |
| **Umleitung** | `>`, `2>&1`, `3>` … |
| **Exit Code** | Rückgabewert des Prozesses |
| **Strukturiertes Log** | einheitliche Zeilen oder JSON |

## Material

Testordner im temporären Verzeichnis.

## Aufgabe

### Aufgabe 1: Streams

Schreibe in mehrere Streams und leite sie um.

### Aufgabe 2: Logfunktion

Baue eine Funktion `Write-Log` mit Zeitstempel und Stufe.

### Aufgabe 3: Exit Code

Gib je nach Ergebnis einen Exit Code zurück und werte ihn aus.

### Aufgabe 4: Eventlog (Windows)

Schreibe und lies eine Meldung im Anwendungsprotokoll (nur Testsystem).

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Streams

```powershell
function Test-Streams {
    [CmdletBinding()] param()
    'Ergebnis'
    Write-Warning 'Warnung'
    Write-Verbose 'ausfuehrlich'
    Write-Information 'Info' -InformationAction Continue
    Write-Error 'Fehler' -ErrorAction Continue
}
Test-Streams -Verbose
Test-Streams -Verbose 3> warn.txt 4> verbose.txt
Get-Content warn.txt, verbose.txt
```
Erwartet: Im ersten Aufruf erscheinen alle fünf Meldungen; im zweiten stehen Warnung und Verbose-Zeile in den Dateien `warn.txt` und `verbose.txt`.

### Aufgabe 2: Logfunktion

```powershell
$logdatei = Join-Path ([System.IO.Path]::GetTempPath()) 'uebung09.log'
function Write-Log {
    param(
        [ValidateSet('INFO', 'WARN', 'ERROR')][string]$Level = 'INFO',
        [Parameter(Mandatory)][string]$Message
    )
    $zeile = '{0:yyyy-MM-dd HH:mm:ss} {1,-5} {2}' -f (Get-Date), $Level, $Message
    Add-Content -Path $logdatei -Value $zeile
    $zeile
}
Write-Log -Message 'Start'
Write-Log -Level WARN -Message 'Platz knapp'
Write-Log -Level ERROR -Message 'Verbindung abgelehnt'
(Get-Content $logdatei | Where-Object { $_ -match ' ERROR ' }).Count
```
Erwartet: drei Zeilen mit Zeitstempel und Stufe; die Abfrage zählt 1 Fehlerzeile.

### Aufgabe 3: Exit Code

```powershell
Set-Content -Path .\pruefen.ps1 -Value @'
param([string]$Pfad)
if (Test-Path $Pfad) { Write-Output "vorhanden"; exit 0 }
else { Write-Output "fehlt"; exit 2 }
'@
pwsh -NoProfile -File .\pruefen.ps1 -Pfad .
$LASTEXITCODE
pwsh -NoProfile -File .\pruefen.ps1 -Pfad .\gibt-es-nicht
$LASTEXITCODE
```
Erwartet: `vorhanden` und 0; `fehlt` und 2. `$LASTEXITCODE` gilt für externe Programme, auch für `pwsh`. Unter Windows PowerShell 5.1 heißt das Programm `powershell`.

### Aufgabe 4: Eventlog (Windows)

Nur in Windows PowerShell 5.1; `Write-EventLog` gibt es in PowerShell 7 nicht:

```powershell
New-EventLog -LogName Application -Source 'Uebung09'
Write-EventLog -LogName Application -Source 'Uebung09' -EntryType Information -EventId 9001 -Message 'Testmeldung'
Get-EventLog -LogName Application -Source 'Uebung09' -Newest 1
Remove-EventLog -Source 'Uebung09'
```
Erwartet: ein Eintrag mit der Ereignis-ID 9001. `New-EventLog` und `Remove-EventLog` brauchen Administratorrechte. Nach dem Entfernen der Quelle bleibt die Meldung im Protokoll.

## Hinweise

- `Write-Host` ist keine Datenausgabe; für Meldungen nimmt man die passenden Streams.
- In 5.1 und 7 unterscheiden sich Eventlog-Cmdlets: `Get-EventLog` nur in 5.1, `Get-WinEvent` in beiden (nur Windows).
- Keine Kennwörter in Logs.

## Kontrollfragen

1. Welche Stream-Nummer hat die Warnung?
2. Wann ist `$LASTEXITCODE` gesetzt, wann nicht?
3. Warum leitet man Fehler getrennt von der Ausgabe um?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Warnung ist Stream 3, Verbose Stream 4.

**Aufgabe 2:** Eine Zeile mit `ERROR`.

**Aufgabe 3:** Exit-Codes 0 und 2.

**Kontrollfragen:** (1) 3. (2) Nach externen Programmen; Cmdlet-Fehler setzen `$?`, nicht `$LASTEXITCODE`. (3) Damit Nutzdaten sauber bleiben und Fehler nicht untergehen.

</details>

## Erweiterungen

- Schreibe die Logzeilen als JSON (`ConvertTo-Json -Compress`).
- Messe die Laufzeit eines Blocks mit `Measure-Command` und logge sie.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 09.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
