# Übung Modul 12: Migration, Kosten, Governance und BCDR

| | |
|---|---|
| **Geschätzte Zeit** | 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Skripte inventarisieren und auf Kompatibilität mit PowerShell 7 prüfen.
- Standards und Übergabe dokumentieren.
- Wiederanlauf für Automation beschreiben.

## Voraussetzungen

PowerShell 7. Skript Modul 12.

## Hintergrund

Automation altert: Skripte für Windows PowerShell 5.1 nutzen Module, Cmdlets und Aliase, die in PowerShell 7 fehlen oder sich anders verhalten. Vor einer Migration braucht man ein **Inventar** (Welche Skripte, welche Module, welche Abhängigkeiten, wer nutzt sie?) und eine Bewertung. Für wichtige Automation gehören Übergabeblatt, Standard und **Wiederanlaufplan** dazu.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Inventar** | Bestandsliste |
| **Kompatibilität** | Lauffähigkeit unter neuer Version |
| **Standard** | gemeinsame Regeln für Skripte |
| **Wiederanlauf** | Weg zurück in den Betrieb |

## Material

Zwei kleine Beispielskripte, die du anlegst.

## Aufgabe

### Aufgabe 1: Inventar

Erstelle eine Inventarliste mit Kennzahlen.

### Aufgabe 2: Kompatibilität

Finde typische Stolpersteine für PowerShell 7.

### Aufgabe 3: Standard und Übergabe

Schreibe einen kurzen Standard und ein Übergabeblatt.

### Aufgabe 4: Wiederanlauf

Beschreibe den Wiederanlauf.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Inventar

```powershell
$ordner = Join-Path ([System.IO.Path]::GetTempPath()) 'uebung12'
New-Item -ItemType Directory -Path $ordner -Force | Out-Null
Set-Content -Path "$ordner/a.ps1" -Value @'
#Requires -Version 5.1
Get-WmiObject Win32_OperatingSystem | Select-Object Caption
'@
Set-Content -Path "$ordner/b.ps1" -Value @'
param([string]$Name)
Write-Host "Hallo $Name"
'@
Get-ChildItem $ordner -Filter *.ps1 | ForEach-Object {
    [pscustomobject]@{
        Datei  = $_.Name
        Zeilen = (Get-Content $_.FullName).Count
        Stand  = $_.LastWriteTime.ToString('yyyy-MM-dd')
        Requires = (Select-String -Path $_.FullName -Pattern '#Requires' -Quiet)
    }
} | Format-Table
```
Erwartet: zwei Zeilen; `a.ps1` hat `Requires = True`, `b.ps1` `False`.

### Aufgabe 2: Kompatibilität

```powershell
Select-String -Path "$ordner/*.ps1" -Pattern 'Get-WmiObject|Get-EventLog|Write-EventLog|Add-PSSnapin|Write-Host'
```
Erwartet: Treffer für `Get-WmiObject` in `a.ps1` und `Write-Host` in `b.ps1`. `Get-WmiObject` gibt es in PowerShell 7 nicht (Ersatz: `Get-CimInstance`). Prüfe die Treffer einzeln: Jeder Treffer ist ein Hinweis, kein Beweis. Mit dem Modul `PSScriptAnalyzer` (Regel zur Kompatibilität, Einstellungen in der Dokumentation) lässt sich das genauer prüfen.

### Aufgabe 3: Standard und Übergabe

Schreibe `standard.md` (höchstens eine Seite) mit Regeln wie: Namensschema, `Set-StrictMode`, Fehlerbehandlung, Logging, Parameter mit Validierung, kein Klartextkennwort, Tests. Lege dann `uebergabe.md` für ein Skript an: Zweck, Auslöser, Konten und Rechte, Abhängigkeiten (Module mit Versionen), Logs, Ansprechpartner.

### Aufgabe 4: Wiederanlauf

Beschreibe in `wiederanlauf.md`:

1. Was gilt als Ausfall der Automation?
2. Wo liegen Quelltext, Konfiguration und Geheimnisse, und wo die Sicherung?
3. Die Schritte zur Wiederherstellung in Reihenfolge.
4. Wie prüfst du nach der Wiederherstellung, dass es läuft?
5. Wann wurde der Wiederanlauf zuletzt geübt?

## Hinweise

- Das Inventar ist eine Momentaufnahme; ein Verantwortlicher und ein Datum gehören dazu.
- Treffer der Mustersuche sind Hinweise, keine Urteile.
- Migration schrittweise: zuerst testen, dann einzeln umstellen.

## Kontrollfragen

1. Warum reicht `Select-String` nicht als Kompatibilitätsprüfung?
2. Was gehört in eine Übergabe?
3. Wer sollte den Wiederanlauf üben?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Siehe Erwartung.

**Aufgabe 2:** Der Treffer zu `Get-WmiObject` ist ein echter Migrationsfall (Ersatz `Get-CimInstance`); `Write-Host` ist ein Stilhinweis.

**Aufgabe 3 und 4:** Keine feste Lösung; geprüft werden Konkretheit und Vollständigkeit.

**Kontrollfragen:** (1) Es findet nur Textmuster, keine Laufzeitprobleme. (2) Zweck, Rechte, Abhängigkeiten, Logs, Ansprechpartner. (3) Die Personen, die im Notfall zuständig sind.

</details>

## Erweiterungen

- Teste `a.ps1` nach Umstellung auf `Get-CimInstance` in 5.1 und 7.
- Bewerte die Skripte nach Risiko und Nutzen.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 12.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
