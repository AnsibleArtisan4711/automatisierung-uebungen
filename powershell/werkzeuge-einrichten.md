# Labor und Werkzeuge einrichten

*Erstellt am 14.12.2026, nicht ausgeführt.*

## Übungssystem

- **PowerShell 7** (`pwsh`) auf Windows, Linux oder macOS. Für Vergleiche und die Module 06, 08, 09 zusätzlich **Windows PowerShell 5.1** auf einer Windows-VM.
- Module 06 bis 09 enthalten Teile, die nur unter Windows laufen (Dienste, Registry, Ereignisprotokoll, Zertifikate, lokale Konten); im Text steht jeweils „Windows“.
- Für Modul 07 (Remoting): zwei Windows-VMs in einem isolierten Labornetz (Annahme: Namen `DC01` und `SRV01`, beide erfunden), Remoting aktiviert.
- Für Modul 10: ein **Test-Tenant** (kein Produktiv-Tenant) mit einem Testkonto.

## Module aus der PowerShell Gallery

`Pester` (Modul 05, 11), `PSScriptAnalyzer` (Modul 11, 12), `Microsoft.Graph.Users` und `Az.Accounts` (Modul 10). Die Installation mit `Install-Module -Scope CurrentUser` fragt nach der Quelle `PSGallery`; prüfe die Modulseiten vorher. Die Übungen setzen Pester 5 voraus.

## Vorgehen

1. VM oder Container anlegen und einen Snapshot erstellen.
2. Jede Übung legt ihre Dateien im temporären Ordner an (`[System.IO.Path]::GetTempPath()`); nach der Übung kann der Ordner gelöscht werden.
3. Vor Modul 06 (Registry), 07 (Remoting) und 09 (Eventlog) einen neuen Snapshot anlegen.

## Testdaten

Alle Namen, Konten und Tenant-Angaben sind erfunden; `<Tenant-ID des Testtenants>` ersetzt du durch deine. Kennwörter tippst du nur am Prompt ein.

## Aufräumen

Temporäre Ordner löschen; Testschlüssel in der Registry und Testzertifikate werden in den Übungen selbst entfernt. Sitzungen und Verbindungen schließt du mit `Remove-PSSession`, `Disconnect-MgGraph`, `Disconnect-AzAccount`.
