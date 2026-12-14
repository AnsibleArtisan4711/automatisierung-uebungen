# Übung Modul 08: Security, Hardening und Secrets

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Ausführungsrichtlinie, Signierung und Language Mode einordnen.
- Geheimnisse und Anmeldedaten sicher behandeln.
- Eingaben validieren.

## Voraussetzungen

PowerShell 7; Windows für Signierung und Ausführungsrichtlinie. Nur Testsysteme. Skript Modul 08.

## Hintergrund

Die **Ausführungsrichtlinie** verhindert versehentliches Ausführen fremder Skripte, ist aber **keine Sicherheitsgrenze**. Zuverlässiger sind Signierung, der **Constrained Language Mode** und eingeschränkte Rechte. Geheimnisse (Kennwörter, Token) gehören nie in Skripte oder Logs; man übergibt sie als `SecureString`, `PSCredential` oder holt sie aus einem Tresor.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Execution Policy** | Schutz vor versehentlicher Ausführung |
| **Language Mode** | `FullLanguage` oder `ConstrainedLanguage` |
| **SecureString** | verschlüsselte Zeichenkette |
| **PSCredential** | Benutzername mit SecureString-Kennwort |

## Material

Keine echten Geheimnisse.

## Aufgabe

### Aufgabe 1: Richtlinie und Language Mode

Lies die Einstellungen, ohne sie zu ändern.

### Aufgabe 2: Anmeldedaten

Erzeuge ein Credential-Objekt, ohne ein Kennwort in den Quelltext zu schreiben.

### Aufgabe 3: Eingabe validieren

Schütze eine Funktion gegen unerwartete Eingaben.

### Aufgabe 4: Signierung (Windows, Testzertifikat)

Signiere ein Testskript mit einem selbst erzeugten Zertifikat.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Richtlinie und Language Mode

```powershell
Get-ExecutionPolicy
$ExecutionContext.SessionState.LanguageMode
```
Erwartet: unter Windows z. B. `RemoteSigned` oder `Restricted`, `FullLanguage` als Language Mode. Unter Linux/macOS `Unrestricted`. Ändere nichts; notiere nur die Werte.

### Aufgabe 2: Anmeldedaten

```powershell
$kennwort = Read-Host -Prompt 'Testkennwort' -AsSecureString
$cred = [pscredential]::new('uebung-benutzer', $kennwort)
$cred.UserName
$cred.Password.GetType().Name
$kennwort | ConvertFrom-SecureString | Out-Null
```
Erwartet: Benutzername `uebung-benutzer`, Typ `SecureString`. Gib hier kein echtes Kennwort ein. Das Kennwort steht nie im Klartext in einer Variablen oder im Verlauf.

### Aufgabe 3: Eingabe validieren

```powershell
function Get-Datei {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidatePattern('^[A-Za-z0-9_.-]{1,40}$')]
        [string]$Name
    )
    Get-ChildItem -Path . -Filter $Name
}
Get-Datei -Name 'bericht.txt'
Get-Datei -Name '..\..\Windows'
Get-Datei -Name 'x; Get-Process'
```
Erwartet: Der erste Aufruf läuft; die beiden anderen scheitern an der Validierung, bevor der Rumpf läuft. Die Whitelist (`ValidatePattern`) schließt Pfadtricks und Befehlsketten aus.

### Aufgabe 4: Signierung (Windows, Testzertifikat)

```powershell
$zert = New-SelfSignedCertificate -Type CodeSigningCert -Subject 'CN=Uebung-Signatur' -CertStoreLocation Cert:\CurrentUser\My
Set-Content -Path .\signiert.ps1 -Value 'Write-Output "signiert"'
Set-AuthenticodeSignature -FilePath .\signiert.ps1 -Certificate $zert
Get-AuthenticodeSignature -FilePath .\signiert.ps1 | Select-Object Status, StatusMessage
```
Erwartet: Das Skript bekommt einen Signaturblock; der Status ist `UnknownError` oder `NotTrusted`, solange das Zertifikat nicht als vertrauenswürdig installiert ist. Das ist im Labor gewollt: Installiere das Testzertifikat nicht in die vertrauenswürdigen Zertifikatsspeicher. Entferne es danach mit `Remove-Item -Path "Cert:\CurrentUser\My\$($zert.Thumbprint)"`.

## Hinweise

- Die Ausführungsrichtlinie nicht als Sicherheitsmaßnahme verkaufen.
- Nie `ConvertFrom-SecureString -AsPlainText` für echte Geheimnisse in Skripten verwenden.
- Mit `Start-Transcript` und Skriptblock-Logging können Geheimnisse im Protokoll landen; Logging-Konfiguration prüfen.

## Kontrollfragen

1. Warum ist die Ausführungsrichtlinie keine Sicherheitsgrenze?
2. Wie unterscheidet sich ein `SecureString` von einem Klartext-Kennwort?
3. Warum ist eine Whitelist besser als eine Blacklist?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Systemabhängig.

**Aufgabe 2:** `Password` ist ein `SecureString`; der Klartext erscheint nirgends.

**Aufgabe 3:** Nur der erste Name passt auf das Muster.

**Aufgabe 4:** Status je nach Vertrauen des Zertifikats; wichtig ist, dass der Signaturblock im Skript steht.

**Kontrollfragen:** (1) Man kann sie umgehen (zum Beispiel mit `-ExecutionPolicy Bypass`). (2) Er liegt verschlüsselt im Speicher, wird aber nicht automatisch geschützt, wenn man ihn zurück in Text wandelt. (3) Eine Whitelist erlaubt nur Bekanntes, eine Blacklist vergisst Gefährliches.

</details>

## Erweiterungen

- Lies die Dokumentation zu `about_Language_Modes`.
- Hole ein Geheimnis aus einem Testtresor mit dem Modul `Microsoft.PowerShell.SecretManagement` (Installation aus der PowerShell Gallery).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 08.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
