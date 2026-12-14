# Nicht bestätigte Befehle und Wege

Stand 14.12.2026.

- **Ausgeführt** (Ubuntu 24.04 im Container, als Root, Bash 5.2): alle Skripte und Befehle der Module 01 bis 08, 11 und 12; in Modul 09 und 10 die Teile, die im Kopf der Übung genannt sind. Aus den Läufen ergaben sich Korrekturen (zum Beispiel der `-size`-Test in Modul 02, `set -e` und `&&` in Modul 10, das Beispiel für das Legacy-Skript in Modul 12).
- **Nicht ausgeführt:** das Journal (`journalctl`) in Modul 09 (kein systemd im Container), der Cron-Dienst in Modul 10, echte Cloud-, Docker- und Kubernetes-Befehle in Modul 11, die Skripte unter einer anderen Shell als Bash.
- **Nicht bestätigt:** Paketnamen und Ausgabeformate anderer Distributionen, Verhalten älterer Bash-Versionen (vor 4) und von `sh`, Ausgabeformat von `jq` anderer Versionen.
- Zeitangaben der Übungen sind Schätzungen.
