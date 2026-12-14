# Nicht bestätigte Befehle und Wege

Stand 14.12.2026.

- **Nichts wurde ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert. Alle Befehle stützen sich auf die Cmdlet-Dokumentation und das Skript; die „erwarteten“ Ausgaben sind abgeleitet, nicht beobachtet.
- **Besonders prüfen:** Parameter und Ausgaben von `Invoke-Pester` (Pester 5), `Invoke-ScriptAnalyzer` (Regelnamen je Version), `Connect-MgGraph`, `Get-MgUser`, `Connect-AzAccount`, das Verhalten von `catch` bei `ItemNotFoundException` (Modul 05) und der Status der Signatur in Modul 08.
- **Plattformabhängig:** `Get-Service`, `Get-WinEvent`, `Get-LocalUser`, Registry, `Get-ExecutionPolicy` (nur Windows wirksam), `Write-EventLog` und `Get-EventLog` (nur Windows PowerShell 5.1).
- **Voraussetzungen im Labor:** Remoting (WinRM) und die Zugangsdaten in Modul 07; Test-Tenant in Modul 10.
- Zeitangaben der Übungen sind Schätzungen.
