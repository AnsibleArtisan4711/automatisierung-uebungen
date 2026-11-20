# Anmerkungen zum Lehrplan P65

Beim Ausarbeiten und Testen aufgefallene Punkte. Der Lehrplan selbst wurde zusammen mit der Übungsreihe erstellt und danach **nicht** verändert.

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Ausführung:** Alle Skripte liefen im Cloud-Container (Ubuntu 24.04, kein systemd) mit Bash, Git und Python 3. Alle Daten sind erfunden. Das Verhalten auf `ci01` wurde nicht getestet. | Übungen auf `ci01` nachvollziehen; Ausgaben vergleichen. |
| 2 | alle | **Nicht ausgeführt:** GitLab, GitLab Runner, Jenkins, Docker-Builds. Der Läufer `runner.py` ist ein **Lernmodell** mit wenigen Funktionen und kein Ersatz für einen Runner; sein Verhalten entspricht nicht notwendig dem von GitLab. | In einer echten GitLab- oder Jenkins-Instanz prüfen. |
| 3 | alle | **Quellen:** Die Dokumentation von GitLab CI/CD und Jenkins wurde nicht gelesen; Lizenzen und Versionen nicht recherchiert. | Quellen lesen und eintragen. |
| 4 | 01 | **Simulation:** Die Stufen in Modul 1 geben feste Texte aus; erst ab Modul 6 laufen echte Prüfungen. | Beim Unterricht darauf hinweisen. |
| 5 | 05 | **Priorität:** Modul 5 ist Priorität 2; kein anderes Modul setzt es voraus. Die Formprüfung kennt nur einfache Fehler; Groovy-Syntax wird nicht geprüft. | Bei Zeitmangel entfallen lassen. |
| 6 | 07 | **Aufräumen:** Die Aufräumlogik sortiert nur nach Nummer; sie behält ein fehlerhaftes Release und entfernt dafür ein früheres gesundes. Das ist als Aufgabe (Verbesserung) gewollt. | In der Aufgabe 4 aufgreifen. |
| 7 | 08 | **Fehlerlauf:** Der Fehler in Lauf 2 wird durch die Variable `FEHLER=1` künstlich erzeugt. | Im Unterricht erklären. |
