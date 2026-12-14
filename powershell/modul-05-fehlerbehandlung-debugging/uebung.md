# Übung Modul 05: Fehlerbehandlung und Debugging

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Terminierende und nicht terminierende Fehler unterscheiden.
- `try`/`catch`/`finally` und `-ErrorAction` einsetzen.
- Mit `Write-Verbose`, `Set-StrictMode` und Pester Fehler früh finden.

## Voraussetzungen

PowerShell 7; für die Pester-Aufgabe Modul `Pester` (oft vorinstalliert, sonst Installation aus der PowerShell Gallery). Skript Modul 05.

## Hintergrund

PowerShell kennt zwei Fehlerarten: **nicht terminierende** (der Befehl macht weiter) und **terminierende** (er bricht ab). `try`/`catch` fängt nur terminierende Fehler; mit `-ErrorAction Stop` macht man aus einem nicht terminierenden einen terminierenden. Mit `Set-StrictMode` fallen Tippfehler bei Variablen auf. Pester testet Funktionen automatisch.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **ErrorAction** | Verhalten bei Fehler (Stop, Continue, SilentlyContinue) |
| **catch** | Block, der einen Fehler abfängt |
| **StrictMode** | strengere Prüfung von Variablen |
| **Pester** | Testframework für PowerShell |

## Material

Übungsordner im temporären Verzeichnis.

## Aufgabe

### Aufgabe 1: Fehlerarten

Zeige den Unterschied zwischen nicht terminierendem und terminierendem Fehler.

### Aufgabe 2: try, catch, finally

Fange einen Fehler ab und räume im `finally` auf.

### Aufgabe 3: Strict Mode und Verbose

Finde einen Variablen-Tippfehler und schalte Ausführlichkeit ein.

### Aufgabe 4: Pester

Schreibe einen Test für eine Funktion.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Fehlerarten

```powershell
Get-ChildItem -Path 'gibt-es-nicht', '.' | Select-Object -First 2
'--- danach ---'
Get-ChildItem -Path 'gibt-es-nicht', '.' -ErrorAction Stop | Select-Object -First 2
'--- danach 2 ---'
```
Erwartet: Der erste Aufruf meldet einen Fehler, liefert aber trotzdem Einträge von `.` (nicht terminierend). Der zweite bricht beim Fehler ab (terminierend).

### Aufgabe 2: try, catch, finally

```powershell
$tmp = New-TemporaryFile
try {
    Get-Content -Path 'gibt-es-nicht.txt' -ErrorAction Stop
    'wird nicht erreicht'
}
catch [System.Management.Automation.ItemNotFoundException] {
    "Gefangen: $($_.Exception.Message)"
}
finally {
    Remove-Item -Path $tmp -Force
    "aufgeraeumt: $($tmp.Name)"
}
Test-Path $tmp
```
Erwartet: die Meldung „Gefangen: …“, danach „aufgeraeumt: …“; `Test-Path` liefert `False`.

### Aufgabe 3: Strict Mode und Verbose

```powershell
function Test-Strikt {
    [CmdletBinding()]
    param()
    Set-StrictMode -Version Latest
    $name = 'Anna'
    Write-Verbose "Variable name = $name"
    "Hallo $nmae"
}
Test-Strikt -Verbose
```
Erwartet: Die Verbose-Zeile erscheint (nur mit `-Verbose`). Bei `$nmae` meldet der Strict Mode, dass die Variable nicht gesetzt ist. Ohne Strict Mode bliebe der Tippfehler stumm.

### Aufgabe 4: Pester

```powershell
Get-Module -ListAvailable Pester | Select-Object Name, Version
$ordner = Join-Path ([System.IO.Path]::GetTempPath()) 'uebung05'
New-Item -ItemType Directory -Path $ordner -Force | Out-Null
Set-Content -Path (Join-Path $ordner 'Mathe.ps1') -Value 'function Add-Zahlen($a, $b) { $a + $b }'
Set-Content -Path (Join-Path $ordner 'Mathe.Tests.ps1') -Value @'
BeforeAll { . (Join-Path $PSScriptRoot 'Mathe.ps1') }
Describe 'Add-Zahlen' {
    It 'addiert zwei Zahlen' { Add-Zahlen 2 3 | Should -Be 5 }
    It 'addiert negative Zahlen' { Add-Zahlen -a -1 -b -1 | Should -Be (-2) }
}
'@
Invoke-Pester -Path $ordner -Output Detailed
```
Erwartet: zwei bestandene Tests. Ist Pester nicht vorhanden, siehe `werkzeuge-einrichten.md`. Die Syntax gilt für Pester 5.

## Hinweise

- `$ErrorActionPreference = 'Stop'` im Skript macht alle Fehler terminierend; bewusst setzen.
- `catch` fängt nur terminierende Fehler.
- Pester 3 und Pester 5 haben unterschiedliche Syntax; die Übung setzt Pester 5 voraus.

## Kontrollfragen

1. Warum fängt `try`/`catch` einen nicht terminierenden Fehler nicht?
2. Was passiert im `finally`, wenn der `try`-Block erfolgreich war?
3. Wozu dient `Set-StrictMode`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Erster Aufruf läuft weiter, zweiter bricht ab.

**Aufgabe 2:** `finally` läuft immer; die Temporärdatei ist weg.

**Aufgabe 3:** Strict Mode meldet den nicht gesetzten Namen `nmae`.

**Aufgabe 4:** Zwei bestandene Tests (`Passed: 2`).

**Kontrollfragen:** (1) Der Fehler setzt die Ausführung nicht ab; nur mit `-ErrorAction Stop` wird er abfangbar. (2) Es läuft trotzdem. (3) Es macht Fehler wie unbekannte Variablen sichtbar.

</details>

## Erweiterungen

- Ergänze einen Test für einen Fehlerfall mit `Should -Throw`.
- Schalte `Set-PSDebug -Trace 1` ein und beobachte die Zeilen.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 05.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
