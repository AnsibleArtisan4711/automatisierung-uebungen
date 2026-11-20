# Anmerkungen zum Lehrplan P21

Beim Ausarbeiten und Testen aufgefallene Punkte. Der Lehrplan selbst wurde zusammen mit der Übungsreihe erstellt und danach **nicht** verändert.

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Ausführung:** Echtes `ansible-core` 2.22.0 (Paket `ansible` 15.0.0) lief im Cloud-Container mit der Verbindungsart `local`; alle „Hosts“ sind derselbe Rechner, ihre Dateien liegen getrennt unter `/tmp/p21/ziel/<Host>/`. SSH zu anderen Rechnern, Paketinstallation, Dienste, Windows, WinRM und Hyper-V wurden **nicht** ausgeführt. | Übungen im Hyper-V-Labor mit echten Zielen nachvollziehen. |
| 2 | alle | **Quellen:** Die Dokumentation von Ansible und von Jinja2 wurde **nicht** gelesen; Versionen, Lizenzen und Supportzeiträume wurden nicht geprüft. | Dokumentation lesen; Angaben belegen. |
| 3 | 01 | **Verbindungsart:** `ansible_connection=local` ersetzt SSH nur für die Übung; im Labor sind SSH-Schlüssel und Python 3 auf den Zielen Voraussetzung. | Im Labor auf SSH umstellen. |
| 4 | 03 | **Vorrang:** Gezeigt werden nur Host, Gruppe, `all` und `-e`; die vollständige Rangfolge steht in der Dokumentation (nicht gelesen). | Rangfolge nachlesen. |
| 5 | 06 | **Chiffretext:** Er ist bei jedem Lauf anders und in den Ausgaben maskiert; das Kennwort der Übung ist ein Übungswert. | Echte Kennwörter nie in Dateien neben dem Projekt ablegen. |
| 6 | 07 | **Priorität:** Modul 7 ist Priorität 2; kein anderes Modul setzt es voraus. Die Einrichtung von WinRM auf Windows ist nicht Teil der Skripte. | Bei Zeitmangel entfallen lassen. |
| 7 | 08 | **ansible-lint:** Nicht ausgeführt; die Installation im Container scheiterte. | Im Labor ergänzen. |
