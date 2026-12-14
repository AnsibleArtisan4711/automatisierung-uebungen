# Übung Modul 07: Remoting, Jobs und Skalierung

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Hintergrundjobs und parallele Verarbeitung lokal einsetzen.
- Remoting-Sitzungen im Labor aufbauen und `Invoke-Command` verwenden.
- Das Prinzip von JEA erklären.

## Voraussetzungen

Teile 1 und 2 laufen lokal. Teil 3 und 4 brauchen zwei Windows-Rechner im Labor (`DC01`/`SRV01`) mit aktiviertem PowerShell-Remoting. Skript Modul 07.

## Hintergrund

PowerShell kann Befehle auf anderen Rechnern ausführen (**Remoting**), über WinRM unter Windows oder SSH plattformübergreifend. **Jobs** laufen im Hintergrund, mit `ForEach-Object -Parallel` verarbeitet man Listen gleichzeitig. Für delegierte Verwaltung mit minimalen Rechten gibt es **JEA** (Just Enough Administration): Benutzer dürfen nur genau die erlaubten Befehle ausführen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Remoting** | Ausführung auf einem anderen Rechner |
| **PSSession** | dauerhafte Sitzung |
| **Job** | Hintergrundaufgabe |
| **JEA** | eingeschränkter Remote-Endpunkt |

## Material

Lokal: keine. Labor: zwei Windows-VMs in einem isolierten Netz.

## Aufgabe

### Aufgabe 1: Jobs

Starte einen Hintergrundjob und hole sein Ergebnis.

### Aufgabe 2: Parallel

Verarbeite eine Liste parallel und vergleiche die Zeit.

### Aufgabe 3: Remoting (Labor)

Führe einen Befehl auf einem Laborserver aus.

### Aufgabe 4: Sitzung und Fan-out (Labor)

Nutze eine Sitzung und frage mehrere Server ab.

## Schritt für Schritt

*Erstellt am 14.12.2026. **Nicht ausgeführt.** PowerShell war im Arbeitsbereich nicht installiert; alle Befehle und die „erwarteten“ Ausgaben stützen sich auf die Dokumentation und das Skript und sind nicht beobachtet. Unterschiede zwischen Windows PowerShell 5.1, PowerShell 7 und den Plattformen sind im Text vermerkt.*

### Aufgabe 1: Jobs

```powershell
$job = Start-Job -ScriptBlock { Start-Sleep -Seconds 2; Get-Date }
Get-Job
Wait-Job $job | Out-Null
Receive-Job $job
Remove-Job $job
```
Erwartet: `Get-Job` zeigt `Running`, danach liefert `Receive-Job` ein Datum.

### Aufgabe 2: Parallel

```powershell
(Measure-Command { 1..4 | ForEach-Object { Start-Sleep -Seconds 1 } }).TotalSeconds
(Measure-Command { 1..4 | ForEach-Object -Parallel { Start-Sleep -Seconds 1 } -ThrottleLimit 4 }).TotalSeconds
```
Erwartet: etwa 4 Sekunden seriell, etwa 1 Sekunde parallel. `-Parallel` gibt es nur in PowerShell 7.

### Aufgabe 3: Remoting (Labor)

Nur im Labor, mit erfundenem Servernamen `SRV01` und einem Testkonto:

```powershell
Test-WSMan -ComputerName SRV01
$cred = Get-Credential
Invoke-Command -ComputerName SRV01 -Credential $cred -ScriptBlock { $env:COMPUTERNAME; (Get-Date) }
```
Erwartet: Name des Zielrechners und dessen Datum. Auf dem Zielrechner muss Remoting aktiv sein (`Enable-PSRemoting`, als Administrator im Labor). Das Kennwort tippst du nur im Dialog ein.

### Aufgabe 4: Sitzung und Fan-out (Labor)

```powershell
$sitzung = New-PSSession -ComputerName SRV01 -Credential $cred
Invoke-Command -Session $sitzung -ScriptBlock { $x = 42 }
Invoke-Command -Session $sitzung -ScriptBlock { "x ist $x" }
Remove-PSSession $sitzung
Invoke-Command -ComputerName SRV01, SRV02 -Credential $cred -ScriptBlock { Get-Service -Name Spooler | Select-Object Name, Status }
```
Erwartet: Die Variable bleibt in der Sitzung erhalten (`x ist 42`). Die Abfrage mehrerer Server liefert je Server ein Objekt mit der Eigenschaft `PSComputerName`.

## Hinweise

- Remoting nie auf Produktivsystemen ohne Freigabe ausprobieren.
- Mit `Invoke-Command` übertragene Objekte sind **deserialisiert**: Sie haben Eigenschaften, aber keine Methoden mehr.
- Das Doppel-Hop-Problem: Anmeldedaten lassen sich nicht ohne Weiteres von Server A an Server B weiterreichen.

## Kontrollfragen

1. Worin unterscheidet sich ein Job von `ForEach-Object -Parallel`?
2. Warum sind Remote-Objekte „deserialisiert“?
3. Was begrenzt JEA?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Der Job läuft in einem eigenen Prozess; `Receive-Job` holt das Ergebnis.

**Aufgabe 2:** Parallel dauert etwa ein Viertel der Zeit.

**Aufgabe 3 und 4:** Erwartungen siehe oben; in der Praxis hängt das Ergebnis von WinRM und Firewall ab.

**Kontrollfragen:** (1) Ein Job ist eine eigenständige Hintergrundaufgabe, `-Parallel` verarbeitet die Elemente einer Pipeline gleichzeitig. (2) Weil sie über das Netz als XML übertragen werden. (3) Die Befehle, Parameter und Konten, die ein Benutzer im Endpunkt verwenden darf.

</details>

## Erweiterungen

- Richte im Labor einen JEA-Endpunkt ein, der nur `Get-Service` erlaubt.
- Vergleiche das Verhalten bei SSH-Remoting mit PowerShell 7.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 07.
- Dokumentation zu PowerShell auf Microsoft Learn (zu den genannten Cmdlets, Stand nicht eigens geprüft).
