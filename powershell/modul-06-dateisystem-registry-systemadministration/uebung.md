# Übung Modul 06: Dateisystem, Registry und Systemadministration

| | |
|---|---|
| **Geschätzte Zeit** | 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Dateisystem-Aufgaben automatisieren.
- Dienste, Prozesse und Ereignisprotokolle abfragen (Windows).
- Die Registry und lokale Konten **nur im Testsystem** lesen und ändern.

## Voraussetzungen

Teil 1 läuft überall. Teil 2 bis 4 (Dienste, Ereignisse, Registry, lokale Benutzer, CIM) setzen Windows voraus; Änderungen nur in einer VM. Skript Modul 06.

## Hintergrund

Viele Verwaltungsaufgaben sind Abfragen und gezielte Änderungen: Dateien kopieren und aufräumen, Dienste anzeigen und starten, Einträge in der Registry setzen, Ereignisse lesen, Hardware und Betriebssystem über CIM befragen. Alle Cmdlets reichen Objekte weiter; Änderungen sollte man vorher mit `-WhatIf` ansehen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **-WhatIf** | zeigt, was passieren würde |
| **CIM** | Abfrage von Systeminformationen |
| **Registry** | Windows-Konfigurationsdatenbank |
| **Event Log** | Ereignisprotokoll |

## Material

Testordner im temporären Verzeichnis, eine Windows-VM für die Teile 2 bis 4.

## Aufgabe

### Aufgabe 1: Dateien automatisieren

Kopiere, filtere und lösche Testdateien mit `-WhatIf`.

### Aufgabe 2: Dienste und Prozesse (Windows)

Frage Dienste und Prozesse ab.

### Aufgabe 3: Ereignisse und CIM (Windows)

Lies Ereignisprotokolleinträge und Betriebssystemdaten.

### Aufgabe 4: Registry und lokale Konten (Windows, VM)

Lege einen Testschlüssel an und entferne ihn wieder.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Dateien automatisieren

```powershell
$basis = Join-Path ([System.IO.Path]::GetTempPath()) 'uebung06'
New-Item -ItemType Directory -Path "$basis/quelle", "$basis/ziel" -Force | Out-Null
1..4 | ForEach-Object { Set-Content -Path "$basis/quelle/f$_.log" -Value "Eintrag $_" }
Set-Content -Path "$basis/quelle/behalten.txt" -Value 'wichtig'
Copy-Item -Path "$basis/quelle/*.log" -Destination "$basis/ziel"
Get-ChildItem "$basis/ziel" | Select-Object Name
Remove-Item -Path "$basis/ziel/*.log" -WhatIf
Remove-Item -Path "$basis/ziel/*.log"
Get-ChildItem "$basis/ziel" | Measure-Object | Select-Object Count
```
Erwartet: vier `.log`-Dateien im Ziel, die `-WhatIf`-Zeilen („What if: Performing the operation …“), danach Count 0.

### Aufgabe 2: Dienste und Prozesse (Windows)

```powershell
Get-Service | Where-Object Status -eq 'Running' | Select-Object -First 5 -Property Name, DisplayName
Get-Service -Name Spooler | Select-Object Name, Status, StartType
Get-Process | Sort-Object CPU -Descending | Select-Object -First 3 -Property Name, Id, CPU
```
Erwartet: laufende Dienste; der Dienst `Spooler` mit Status und Starttyp. Starten, Stoppen oder Ändern von Diensten gehört nicht zur Aufgabe. `Get-Service` gibt es unter Linux nicht.

### Aufgabe 3: Ereignisse und CIM (Windows)

```powershell
Get-WinEvent -LogName System -MaxEvents 5 | Select-Object TimeCreated, Id, LevelDisplayName
Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 2 } -MaxEvents 3 -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, Message
Get-CimInstance -ClassName Win32_OperatingSystem | Select-Object Caption, Version, LastBootUpTime
```
Erwartet: die letzten fünf Systemereignisse; höchstens drei Fehlerereignisse (Level 2); Betriebssystemname und Startzeit. Gibt es keine Fehler, bleibt die zweite Abfrage leer.

### Aufgabe 4: Registry und lokale Konten (Windows, VM)

```powershell
$schluessel = 'HKCU:\Software\Uebung06'
New-Item -Path $schluessel -Force | Out-Null
New-ItemProperty -Path $schluessel -Name 'Wert1' -Value 'Test' -PropertyType String -Force | Out-Null
Get-ItemProperty -Path $schluessel | Select-Object Wert1
Remove-Item -Path $schluessel -Recurse
Test-Path $schluessel
Get-LocalUser | Select-Object Name, Enabled
```
Erwartet: `Test`, dann `False` nach dem Löschen. `Get-LocalUser` zeigt die lokalen Konten (nur lesen). Der Schlüssel liegt im eigenen Benutzerzweig, nicht im System.

## Hinweise

- `Remove-Item` mit Platzhaltern immer erst mit `-WhatIf` ansehen.
- `Get-LocalUser`, `Get-WinEvent`, `Get-Service` und die Registry gibt es nur unter Windows.
- Änderungen an Registry und lokalen Konten nur in einer VM üben.

## Kontrollfragen

1. Wozu dient `-WhatIf`?
2. Warum liegt der Testschlüssel unter `HKCU:` und nicht unter `HKLM:`?
3. Worin unterscheidet sich `Get-CimInstance` von `Get-WmiObject`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Vier Dateien im Ziel; `-WhatIf` zeigt die Löschung nur an; danach Count 0.

**Aufgabe 4:** `Wert1` hat den Inhalt `Test`; nach `Remove-Item` ist der Schlüssel weg.

**Kontrollfragen:** (1) Es zeigt an, was ein Befehl tun würde, ohne es zu tun. (2) `HKCU` betrifft nur den eigenen Benutzer und braucht keine Administratorrechte. (3) `Get-CimInstance` ist der Nachfolger (CIM statt DCOM) und in PowerShell 7 verfügbar; `Get-WmiObject` gibt es dort nicht mehr.

</details>

## Erweiterungen

- Schreibe einen kleinen Bericht, der Dienste mit Starttyp `Automatic`, aber Status `Stopped` auflistet.
- Exportiere die Ereignisse als CSV.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 06.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
