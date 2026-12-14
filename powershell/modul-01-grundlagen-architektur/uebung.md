# Übung Modul 01: PowerShell Grundlagen und Architektur

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Windows PowerShell 5.1 und PowerShell 7 unterscheiden und die laufende Version feststellen.
- Das Namensschema `Verb-Nomen` anwenden.
- Die Objektpipeline an einem Beispiel zeigen.

## Voraussetzungen

PowerShell 7 (`pwsh`) auf Windows, Linux oder macOS; auf Windows zusätzlich Windows PowerShell 5.1 zum Vergleich. Skript Modul 01.

## Hintergrund

PowerShell ist Shell und Skriptsprache zugleich. Anders als klassische Shells reicht sie **Objekte** statt Text durch die Pipeline; ein Befehl liefert Dinge mit Eigenschaften, die der nächste direkt weiterverwenden kann. Befehle heißen **Cmdlets** und folgen dem Muster `Verb-Nomen`, zum Beispiel `Get-Process`. Windows PowerShell 5.1 ist die ältere, nur unter Windows laufende Fassung; PowerShell 7 ist plattformübergreifend und wird weiterentwickelt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Cmdlet** | PowerShell-Befehl im Muster Verb-Nomen |
| **Objekt** | Datensatz mit Eigenschaften und Methoden |
| **Pipeline** | `|` reicht Objekte an den nächsten Befehl |
| **Edition** | `Desktop` (5.1) oder `Core` (7) |

## Material

Ein PowerShell-Fenster. Keine Dateien.

## Aufgabe

### Aufgabe 1: Version feststellen

Ermittle Version, Edition und Betriebssystem der laufenden PowerShell.

### Aufgabe 2: Namensschema

Liste die zugelassenen Verben und finde Cmdlets zu einem Nomen.

### Aufgabe 3: Objekte statt Text

Zeige, dass `Get-Process` Objekte liefert, und sortiere nach einer Eigenschaft.

### Aufgabe 4: Host und Ausführung

Stelle fest, in welchem Host du arbeitest, und prüfe die Ausführungsrichtlinie.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Version feststellen

```powershell
$PSVersionTable
$PSVersionTable.PSEdition
$IsWindows
```
Erwartet: In PowerShell 7 steht `PSEdition` auf `Core`, in Windows PowerShell 5.1 auf `Desktop`. `$IsWindows` gibt es nur in PowerShell 7; in 5.1 ist die Variable nicht definiert. Notiere beide Fassungen, falls du beide hast.

### Aufgabe 2: Namensschema

```powershell
Get-Verb | Select-Object -First 8
Get-Command -Noun Process
Get-Command -Verb Get -Noun *Item* | Select-Object -First 5
```
Erwartet: eine Liste von Verben mit Gruppe, mindestens `Get-Process` und `Stop-Process` für das Nomen `Process`.

### Aufgabe 3: Objekte statt Text

```powershell
Get-Process | Get-Member -MemberType Property | Select-Object -First 8
Get-Process | Sort-Object -Property WorkingSet64 -Descending | Select-Object -First 3 -Property Name, Id, WorkingSet64
(Get-Process | Select-Object -First 1).GetType().FullName
```
Erwartet: `Get-Member` zeigt Eigenschaften wie `Id` und `Name`; die Sortierung nach einer Zahl-Eigenschaft ist möglich, weil es ein Objekt ist. Der Typ ist `System.Diagnostics.Process`.

### Aufgabe 4: Host und Ausführung

```powershell
$Host.Name
(Get-Host).Version
Get-ExecutionPolicy
```
Erwartet: ein Hostname wie `ConsoleHost`. Die Ausführungsrichtlinie gilt unter Windows; unter Linux und macOS meldet PowerShell `Unrestricted` und wertet sie nicht aus.

## Hinweise

- Auf Windows startet `powershell.exe` die Version 5.1, `pwsh.exe` die Version 7.
- Befehle können Aliase haben (`ls` für `Get-ChildItem`); in Skripten nur die vollen Namen verwenden.
- Unter Linux und macOS unterscheiden sich Groß- und Kleinschreibung von Pfaden; Cmdlet-Namen nicht.

## Kontrollfragen

1. Was unterscheidet ein Cmdlet von einem externen Programm?
2. Warum kann man in PowerShell nach `WorkingSet64` sortieren?
3. Woran erkennst du, ob du in 5.1 oder 7 arbeitest?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Werte systemabhängig. `PSEdition` ist `Core` (7) bzw. `Desktop` (5.1).

**Aufgabe 2:** `Get-Command -Noun Process` listet unter anderem `Get-Process`, `Start-Process`, `Stop-Process`, `Wait-Process`.

**Aufgabe 3:** Die Pipeline reicht die Prozess-Objekte weiter; `Sort-Object` greift auf die Eigenschaft zu.

**Kontrollfragen:** (1) Ein Cmdlet läuft innerhalb von PowerShell und liefert Objekte; ein externes Programm liefert Text. (2) Weil die Pipeline Objekte mit typisierten Eigenschaften weiterreicht. (3) `$PSVersionTable.PSEdition` oder `$PSVersionTable.PSVersion`.

</details>

## Erweiterungen

- Rufe `Get-Help Get-Process -Examples` auf und führe ein Beispiel aus.
- Vergleiche die Ausgabe von `Get-Process` in 5.1 und 7.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 01.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
