# Übung Modul 02: Cmdlets, Hilfe, Module und Provider

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Hilfe mit `Get-Help`, `Get-Command` und `Get-Member` selbst finden.
- Module auflisten und laden.
- Provider und PSDrives als einheitlichen Zugang zu Datenspeichern nutzen.

## Voraussetzungen

PowerShell 7. Skript Modul 02.

## Hintergrund

PowerShell bringt seine Dokumentation mit: Mit `Get-Help` liest man Syntax und Beispiele, mit `Get-Command` findet man Befehle, mit `Get-Member` sieht man, was ein Objekt kann. Zusammengehörige Cmdlets liegen in **Modulen**. **Provider** machen verschiedene Speicher (Dateisystem, Umgebungsvariablen, Registry unter Windows) über dieselben Cmdlets erreichbar, als wären es Laufwerke.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Modul** | Paket aus Cmdlets und Funktionen |
| **Provider** | Adapter für einen Datenspeicher |
| **PSDrive** | Laufwerk eines Providers, zum Beispiel `Env:` |
| **Alias** | Kurzname für ein Cmdlet |

## Material

Keine Dateien.

## Aufgabe

### Aufgabe 1: Hilfe lesen

Finde die Parameter von `Get-ChildItem` und ein Beispiel für rekursives Suchen.

### Aufgabe 2: Befehle finden

Finde Cmdlets, die mit Diensten zu tun haben, und zeige die Module.

### Aufgabe 3: Provider

Liste Provider und Laufwerke und lies eine Umgebungsvariable.

### Aufgabe 4: Aliase

Löse die Aliase `ls`, `gci`, `%`, `?` auf.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Hilfe lesen

```powershell
Get-Help Get-ChildItem -Parameter Recurse
Get-Help Get-ChildItem -Examples | Select-Object -First 30
Get-Help about_Pipelines | Select-Object -First 15
```
Wurde die Hilfe nie aktualisiert, erscheint nur ein Teil; `Update-Help` (mit Internet, unter Windows als Administrator) lädt den Rest. Das ist nicht Teil der Übung.

### Aufgabe 2: Befehle finden

```powershell
Get-Command *Service* | Select-Object -First 8 -Property CommandType, Name, Source
Get-Module -ListAvailable | Select-Object -First 8 -Property Name, Version
Import-Module Microsoft.PowerShell.Utility
Get-Module
```
Erwartet: eine Liste mit Befehlen; Module der Standardinstallation wie `Microsoft.PowerShell.Management`. Unter Linux gibt es `Get-Service` nicht.

### Aufgabe 3: Provider

```powershell
Get-PSProvider
Get-PSDrive | Select-Object -First 8 -Property Name, Provider
$env:PATH
Get-ChildItem Env: | Select-Object -First 5
Set-Location Env:
Get-Location
Set-Location ~
```
Erwartet: Provider wie `FileSystem`, `Environment`, `Variable`; das Laufwerk `Env:` verhält sich wie ein Ordner. Mit `Set-Location ~` kehrst du ins Home-Verzeichnis zurück.

### Aufgabe 4: Aliase

```powershell
Get-Alias ls, gci, '%', '?'
Get-Alias -Definition Get-ChildItem
```
Erwartet: `ls` und `gci` zeigen auf `Get-ChildItem`, `%` auf `ForEach-Object`, `?` auf `Where-Object`. Unter Linux ist `ls` kein Alias, sondern das Programm.

## Hinweise

- Aliase sind für die Eingabe praktisch, in Skripten gehören die vollen Namen hin.
- `Update-Help` braucht Internet und unter Windows Administratorrechte.
- Welche Module vorhanden sind, hängt von Plattform und Version ab.

## Kontrollfragen

1. Was liefert `Get-Command -Noun Process`?
2. Welchen Vorteil bieten Provider?
3. Wie findest du heraus, welches Cmdlet hinter einem Alias steckt?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `-Recurse` durchsucht Unterordner mit; ein Beispiel dazu steht in `-Examples`.

**Aufgabe 3:** `Env:` ist ein PSDrive des Providers `Environment`.

**Aufgabe 4:** `Get-Alias` zeigt Alias und Definition.

**Kontrollfragen:** (1) Alle Cmdlets mit dem Nomen `Process`. (2) Derselbe Befehlssatz funktioniert für verschiedene Speicher. (3) `Get-Alias NAME` oder `Get-Command NAME`.

</details>

## Erweiterungen

- Lege ein eigenes PSDrive mit `New-PSDrive` auf einen Ordner an.
- Finde mit `$PROFILE` den Pfad deines Profils.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 02.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
