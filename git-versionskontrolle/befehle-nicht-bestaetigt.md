# Nicht bestätigte Befehle und Wege

Stand 14.12.2026.

- **Ausgeführt** (Ubuntu 24.04 im Container, Git 2.43.0, Bash 5.2, Git LFS 3.8.1): alle Aufgaben der Module 01 bis 12, soweit die folgenden Punkte nichts anderes sagen. Aus den Läufen ergaben sich Korrekturen an den Erwartungen (zum Beispiel die Sortierung der Vorabversionen in Modul 07, die Meldung bei abgelehntem Force-Push in Modul 04, das Verhalten von `git log --follow` nach `git subtree add` in Modul 12).
- **Nicht ausgeführt:** SSH-Signaturen mit `ssh-keygen` (Module 07 und 08, ersetzt durch eine GPG-Variante), `git filter-repo` (Module 08 und 12), `git svn` und Subversion (Modul 12), Pipelines und Plattformen (GitHub, GitLab, Azure DevOps, Jenkins, Pull Requests, Rulesets, SSO, SCIM), LFS gegen einen echten Server, Linux-fremde Umgebungen (Windows, macOS).
- **Nicht bestätigt:** Ausgabetexte anderer Git-Versionen (Hinweise und Fehlermeldungen ändern sich), Verhalten älterer Git-Versionen vor 2.32, Verhalten der Git Bash unter Windows.
- Aufgaben mit Datum (Module 05 und 12) hängen vom Tag der Ausführung ab; das Aufbewahrungsskript in Modul 12 wurde mit festem Datum (`HEUTE=2026-12-14`) geprüft.
- Hashes, Zeiten und Größen unterscheiden sich bei dir; Zahl und Reihenfolge der Commits nicht.
- Zeitangaben der Übungen sind Schätzungen.
