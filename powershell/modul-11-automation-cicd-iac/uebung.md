# Übung Modul 11: Automation, CI/CD und IaC

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Tests (Pester) und statische Analyse (PSScriptAnalyzer) als CI-Schritte einsetzen.
- Eine Pipeline-Konfiguration mit PowerShell-Schritten lesen und schreiben.
- Das Prinzip von DSC und IaC-Orchestrierung erklären.

## Voraussetzungen

PowerShell 7, Module `Pester` und `PSScriptAnalyzer`, ein Git-Repository mit Testskripten. Skript Modul 11.

## Hintergrund

Skripte, die Teil des Betriebs sind, gehören in die Versionsverwaltung und durch eine **Pipeline**: Bei jeder Änderung laufen Analyse und Tests, und nur bei Erfolg wird veröffentlicht. **PSScriptAnalyzer** prüft Stil und typische Fehler, **Pester** das Verhalten. Beide liefern Exit Codes, auf die CI-Systeme reagieren.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **CI** | automatischer Lauf bei jeder Änderung |
| **PSScriptAnalyzer** | Linter für PowerShell |
| **Artefakt** | Ergebnis eines Pipeline-Laufs |
| **DSC** | Desired State Configuration |

## Material

Kleines Beispielrepository mit einer Funktion und einem Test (Modul 05).

## Aufgabe

### Aufgabe 1: Analyse

Lasse PSScriptAnalyzer ein Skript prüfen.

### Aufgabe 2: Tests als Gate

Führe Pester mit einem Exit Code aus.

### Aufgabe 3: Pipeline schreiben

Schreibe eine Workflow-Datei für GitHub Actions.

### Aufgabe 4: Release-Idee

Beschreibe Versionierung und Veröffentlichung eines Moduls.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Analyse

```powershell
Set-Content -Path .\schlecht.ps1 -Value @'
function get-zeug { $x = 1; Write-Host "Hallo"; gci }
'@
Invoke-ScriptAnalyzer -Path .\schlecht.ps1 | Select-Object RuleName, Severity, Line
```
Erwartet: Befunde wie `PSAvoidUsingWriteHost` und `PSAvoidUsingCmdletAliases`. Welche Regeln erscheinen, hängt von der Version ab.

### Aufgabe 2: Tests als Gate

```powershell
Invoke-Pester -Path .\tests -CI
$LASTEXITCODE
```
Erwartet: Bei bestandenen Tests Exit 0; scheitert ein Test, ist der Exit Code ungleich 0 und die Pipeline bricht ab. Der Schalter `-CI` aktiviert dafür den passenden Ausgabemodus in Pester 5.

### Aufgabe 3: Pipeline schreiben

Lege `.github/workflows/test.yml` an:

```yaml
name: test
on: [push, pull_request]
jobs:
  pester:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Analyse und Tests
        shell: pwsh
        run: |
          Install-Module PSScriptAnalyzer, Pester -Scope CurrentUser -Force
          $r = Invoke-ScriptAnalyzer -Path . -Recurse -Severity Error
          if ($r) { $r | Format-Table; exit 1 }
          Invoke-Pester -Path ./tests -CI
```
Das ist ein Beispiel; die Versionen der Actions und die Verfügbarkeit der Module prüfst du in der aktuellen Dokumentation. Lege nie Geheimnisse in die Datei, sondern in die Secret-Verwaltung des Systems.

### Aufgabe 4: Release-Idee

Beschreibe schriftlich:

1. Wie bekommt ein Modul eine Version (`ModuleVersion` im Manifest)?
2. Wann wird ein Release gebaut (Tag, Hauptzweig)?
3. Wohin wird veröffentlicht (`Publish-Module` in ein privates Repository), und wer darf das?
4. Wie wird ein fehlerhaftes Release zurückgenommen?

## Hinweise

- Pipeline-Konfigurationen werden häufig kopiert; Actions und Module mit Versionen festlegen.
- `exit 1` in CI-Schritten ist der einfachste Weg, den Lauf scheitern zu lassen.
- Der Publish-Schritt braucht einen Schlüssel; nie ins Repository schreiben.

## Kontrollfragen

1. Wozu ein Gate in der Pipeline?
2. Was findet PSScriptAnalyzer, was Pester nicht?
3. Warum Versionen festlegen?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Mindestens die Regeln zu `Write-Host` und zu Aliasen.

**Aufgabe 2:** Exit-Code 0 bzw. ungleich 0.

**Aufgabe 3:** Eine funktionierende Workflow-Datei hat die Schritte checkout, Analyse, Tests.

**Kontrollfragen:** (1) Damit fehlerhafter Code nicht veröffentlicht wird. (2) Stil und typische Fehlermuster im Quelltext; Pester prüft das Laufzeitverhalten. (3) Damit ein Lauf reproduzierbar bleibt.

</details>

## Erweiterungen

- Ergänze eine Matrix mit Windows und Linux.
- Lies in der Dokumentation, wie DSC-Konfigurationen in einer Pipeline geprüft werden.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 11.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
