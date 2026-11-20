# Anmerkungen zum Lehrplan P22

Beim Ausarbeiten und Testen aufgefallene Punkte. Der Lehrplan selbst wurde zusammen mit der Übungsreihe erstellt und danach **nicht** verändert.

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Ausführung:** Terraform und OpenTofu konnten im Container nicht installiert werden und wurden **nicht** ausgeführt. Echt ist nur das Einlesen der HCL-Dateien (`python-hcl2` 8.2.0) sowie in Modul 7 `cloud-init schema` und `ansible-inventory`. Alles andere (Plan, Zustand, Abhängigkeiten, Apply, Import, Drift, Sperre) ist ein Modell in Python (`tfsim.py`) mit einem Ressourcentyp (`local_file`); die Ausgaben sind **nicht** das Format des echten Werkzeugs. | Übungen im Hyper-V-Labor mit echtem Werkzeug nachvollziehen und das Modell gegen das echte Verhalten prüfen. |
| 2 | alle | **Stand Lizenz und Fork (20.11.2026):** Nach einer Übersichtsseite (Wikipedia „OpenTofu“, vom Abrufwerkzeug zusammengefasst) stellte HashiCorp Terraform von der MPL auf die BUSL um; der Fork OpenTofu steht unter der MPL 2.0 bei der Linux Foundation. Genannt wird OpenTofu 1.12.3 vom 18.06.2026 (kann überholt sein). Der Wortlaut der Lizenzen, die aktuelle Terraform-Version und die Nutzungsbedingungen wurden **nicht** geprüft. | Vor der Planung bei beiden Projekten nachlesen. |
| 3 | 03 | **sensitive:** Im Modell verbirgt `sensitive` die Anzeige in Plan und Ausgabe; der Wert steht im Zustand und in der Zieldatei im Klartext. Das entspricht nach Fachwissen dem echten Verhalten, wurde aber nicht gegen das Werkzeug geprüft. | Im Labor mit echtem Terraform nachprüfen. |
| 4 | 04 | **Modellgrenzen:** Der Plan kennt nur `local_file`; „bekannt nach apply“ wird nur für `id` modelliert. Die Reihenfolge-Berechnung ist vereinfacht. | Nicht auf echte Provider übertragen, ohne zu prüfen. |
| 5 | 05 | **Sperre und Remote State:** Die Sperre ist nur eine Datei; echte Backends sperren auf eigene Weise. | Backend und Sperre im Labor testen. |
| 6 | 07 | **Priorität:** Modul 7 ist Priorität 2; kein anderes Modul setzt es voraus. Ein echter Import in ein Zielsystem wurde nicht getestet. | Bei Zeitmangel entfallen lassen. |
| 7 | 08 | **Geheimnissuche:** `grep` findet nur einfache Muster; dedizierte Werkzeuge wurden nicht getestet. | Im Labor ein Suchwerkzeug ergänzen. |
