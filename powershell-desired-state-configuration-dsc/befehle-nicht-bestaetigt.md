# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau des Hyper-V-Labors (privater Switch `Lab-DSC`, `dsc01`, `dsc02`, Windows Server) | – | laut Lehrplan aufbauen und prüfen |
| 01 | `dscsim.py compile/test/set/get`; PowerShell `Configuration`, `Start-DscConfiguration` nur als Text | Modell; **PowerShell und DSC nicht ausgeführt** | im Labor mit Windows PowerShell 5.1 nachvollziehen |
| 02 | `dscsim.py compile` mit `dependsOn`, Prüfsumme | Modell | MOF-Dateien und `DependsOn` im Labor prüfen |
| 03 | `dscsim.py lcm-set/lcm-get`; `Set-DscLocalConfigurationManager` nur als Text | Modell | LCM auf `dsc01`/`dsc02` einstellen und prüfen |
| 04 | `dscsim.py refresh` mit Pull-Verzeichnis | Modell; kein Pull-Server | Pull-Server im Labor einrichten (nicht geprüft) |
| 05 | Python-Modul als eigene Ressource; PowerShell-Funktionen nur als Text | Modell | eigene Ressource in PowerShell schreiben und testen |
| 06 | `dscsim.py test`, `refresh` in drei Modi | Modell nach Fachwissen | Modi im echten LCM prüfen |
| 07 | PyYAML (DSC-3-Dokument einlesen) | YAML echt eingelesen; `dsc` **nicht ausgeführt** | vollständige Seiten lesen und `dsc` im Labor ausprobieren |
| 08 | `dscsim.py` (Pull, AutoCorrect, eigene Ressource), Abnahmeliste in Bash | Modell | Abschlussprojekt im Labor mit echten Ressourcen wiederholen |

**Nachtrag 18.12.2026:** die Ausgabe entsprach `beispiele/` ohne Abweichung; es ist ein Python-Lernmodell (`dscsim.py`), das Konfiguration, Kompilieren, Ressourcen, LCM, Push/Pull und Drift abbildet Nicht ausgeführt: PowerShell, DSC, Windows Server, Pull-Server, PowerShell-Beispiele (nur Text, ohne Syntaxprüfung), Schreib- und Planungsaufgaben.  Es wurde keine externe Quelle gelesen.
