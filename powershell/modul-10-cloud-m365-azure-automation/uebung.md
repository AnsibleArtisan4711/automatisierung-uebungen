# Übung Modul 10: Cloud, Microsoft 365 und Azure Automation

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Nur mit einem Test-Tenant.

## Lernziele

- Sich mit den Cloud-Modulen von PowerShell (Microsoft Graph, Az) verbinden.
- Nur lesende Abfragen ausführen und Berechtigungsumfänge bewusst wählen.
- Das Prinzip von Azure Automation und Managed Identity erklären.

## Voraussetzungen

Ein **Test-Tenant** (kein Produktiv-Tenant) und ein Testkonto mit Leserechten. Module `Microsoft.Graph.Users` und `Az.Accounts` (Installation aus der PowerShell Gallery). Skript Modul 10.

## Hintergrund

Cloud-Dienste verwaltet man über PowerShell-Module, die REST-Schnittstellen kapseln. Anmeldung und **Berechtigungsumfänge (Scopes)** bestimmen, was ein Skript darf; nach dem Prinzip der geringsten Rechte fordert man nur Lesezugriff an, wenn man nur liest. In Azure Automation oder CI laufen Skripte ohne Person; statt Kennwort nutzt man eine **Managed Identity** oder einen Workload-Federation-Zugang.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Scope** | Berechtigungsumfang bei Graph |
| **Managed Identity** | Identität einer Azure-Ressource ohne Kennwort |
| **Tenant** | Verzeichnis einer Organisation |
| **Runbook** | Skript in Azure Automation |

## Material

Test-Tenant mit Testbenutzern. Keine Produktivdaten.

## Aufgabe

### Aufgabe 1: Module

Prüfe, ob die benötigten Module vorhanden sind.

### Aufgabe 2: Anmelden und lesen (Graph)

Melde dich mit minimalen Rechten an und liste Benutzer auf.

### Aufgabe 3: Azure lesen

Verbinde dich mit Azure und liste Ressourcengruppen.

### Aufgabe 4: Automation planen

Plane ein Runbook mit Managed Identity auf Papier.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Module

```powershell
Get-Module -ListAvailable Microsoft.Graph.Users, Az.Accounts | Select-Object Name, Version
```
Fehlen sie: `Install-Module Microsoft.Graph.Users -Scope CurrentUser` und `Install-Module Az.Accounts -Scope CurrentUser` (Quelle PowerShell Gallery, Bestätigung nötig). Die Installation ist nicht Teil der Übung; prüfe vorher die Modulseiten.

### Aufgabe 2: Anmelden und lesen (Graph)

```powershell
Connect-MgGraph -Scopes 'User.Read.All' -TenantId '<Tenant-ID des Testtenants>'
Get-MgContext | Select-Object Account, Scopes, TenantId
Get-MgUser -Top 5 -Property DisplayName, UserPrincipalName | Select-Object DisplayName, UserPrincipalName
Disconnect-MgGraph
```
Erwartet: ein Anmeldefenster, danach die Scopes und fünf Benutzer des Test-Tenants. Ersetze die Tenant-ID. Nur Leserechte (`User.Read.All`); für eine Änderung wären Schreibrechte nötig, die diese Übung nicht anfordert. Benutze keinen Produktiv-Tenant.

### Aufgabe 3: Azure lesen

```powershell
Connect-AzAccount -Tenant '<Tenant-ID des Testtenants>'
Get-AzContext | Select-Object Name, Subscription, Tenant
Get-AzResourceGroup | Select-Object -First 5 -Property ResourceGroupName, Location
Disconnect-AzAccount
```
Erwartet: Anmeldung, aktueller Kontext und höchstens fünf Ressourcengruppen. Dafür braucht das Konto Leserechte auf ein Abonnement des Testtenants; fehlen sie, ist die Liste leer.

### Aufgabe 4: Automation planen

Beantworte schriftlich:

1. Was soll das Runbook tun, und welche Rechte braucht es mindestens?
2. Welche Identität nutzt es (Managed Identity statt Kennwort)? Welche Rolle bekommt sie?
3. Wo liegen Parameter und Geheimnisse (Variablen, Tresor), und wo nicht (Skriptdatei)?
4. Wie wird es geplant, wie überwacht, wie getestet?
5. Wie sieht der Wiederanlauf aus, wenn ein Lauf fehlschlägt?

## Hinweise

- Nie in einem Produktiv-Tenant üben; Schreibrechte erst anfordern, wenn sie gebraucht werden.
- Zugangsdaten und Token gehören nicht in Skripte, Logs oder Chat.
- Die Modulnamen und Scopes ändern sich; maßgeblich ist die aktuelle Microsoft-Dokumentation.

## Kontrollfragen

1. Was ist der Vorteil einer Managed Identity gegenüber einem Dienstkonto mit Kennwort?
2. Welcher Scope reicht zum Lesen von Benutzern?
3. Warum ist ein Test-Tenant sinnvoll?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** `Get-MgContext` zeigt den Scope `User.Read.All`; `Get-MgUser -Top 5` liefert höchstens fünf Benutzer.

**Aufgabe 4:** Keine feste Lösung. Gute Antworten nennen eine konkrete Rolle (zum Beispiel Lesender), Parameter in Automation-Variablen, Planung mit Zeitplan und Alarm bei Fehler.

**Kontrollfragen:** (1) Es gibt kein Kennwort, das verloren gehen oder ablaufen kann. (2) `User.Read.All` (lesend). (3) Fehler und Rechte betreffen keine echten Daten.

</details>

## Erweiterungen

- Rufe mit `Invoke-MgGraphRequest` einen einfachen GET auf.
- Lies die Dokumentation zur Workload Identity Federation für CI.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 10.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
