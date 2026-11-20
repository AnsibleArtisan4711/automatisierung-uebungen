# Anmerkungen zum Lehrplan P24

Beim Ausarbeiten und Testen aufgefallene Punkte. Der Lehrplan selbst wurde zusammen mit der Übungsreihe erstellt und danach **nicht** verändert.

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Ausführung:** PowerShell und DSC konnten im Container nicht ausgeführt werden (kein Windows, keine Installation). Alles ist ein Modell in Python (`dscsim.py`) mit den Typen `File`, `Setting`, `Service`; Dienste sind nur Einträge in einer Datei. PowerShell-Beispiele in den Skripten sind **Text**, nicht ausgeführt und in der Syntax nicht geprüft. | Übungen im Hyper-V-Labor mit Windows Server nachvollziehen und das Modell gegen das echte Verhalten prüfen. |
| 2 | alle | **Stand der DSC-Versionen (20.11.2026):** Nach Suchauszügen von Microsoft Learn gibt es vier Versionen (Microsoft DSC 3.0, PowerShell DSC 3.0 Vorschau, PowerShell DSC 2.0, PowerShell DSC 1.1); die Seiten wurden nicht vollständig gelesen. **Nicht bestätigt:** Support- und Laufzeitende, Zukunft der Versionen, Lizenzen. | Vollständige Seiten lesen; die Angaben mit Datum belegen. |
| 3 | 03 | **ConfigurationMode:** Die Werte stammen aus Fachwissen und nicht aus den gelesenen Auszügen; RefreshMode und Vorgabe 30 stammen aus den Auszügen. | In der Dokumentation prüfen. |
| 4 | 04 | **Pull:** Die Quellen (HTTP, SMB) werden nur genannt; Einrichtung, Zertifikate und Registrierung sind nicht geprüft. | Im Labor nachvollziehen. |
| 5 | 06 | **Modi:** Die Wirkung von ApplyOnly, ApplyAndMonitor und ApplyAndAutoCorrect folgt dem Fachwissen und wurde nicht gegen den echten LCM geprüft. | Im Labor prüfen. |
| 6 | 07 | **Priorität:** Modul 7 ist Priorität 2; kein anderes Modul setzt es voraus. Typnamen im DSC-3-Dokument stammen aus Suchauszügen; Aufbau und Eigenschaften sind nicht geprüft. | Bei Zeitmangel entfallen lassen. |
