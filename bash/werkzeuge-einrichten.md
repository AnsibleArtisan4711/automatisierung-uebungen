# Labor und Werkzeuge einrichten

*Erstellt am 14.12.2026.*

## Übungssystem

- Linux (Ubuntu 24.04 LTS oder ähnlich) mit **Bash 4 oder neuer** (Annahme: Bash 5), als VM, Container oder WSL. Systemd-, Cron- und Kontenübungen (Module 07, 09, 10) brauchen eine VM.
- Ein normaler Benutzer mit `sudo`-Rechten.
- Ein Texteditor (`nano`, `vim`, VS Code).

## Pakete

`jq` (Modul 05, 11), `shellcheck` (Modul 06, 12), `rsync` (Modul 07), `git` (Modul 10), `util-linux` mit `flock` und `column` (Modul 10, 12), `curl` (Modul 11). Auf Debian und Ubuntu: `sudo apt install jq shellcheck rsync git util-linux curl`.

## Vorgehen

1. Eine VM oder einen Container anlegen und einen **Snapshot** erstellen.
2. Jede Übung arbeitet in einem eigenen Ordner `~/uebungNN`. Nach der Übung kannst du ihn löschen.
3. Vor Modul 07 (Testkonto) und Modul 10 (Cron) einen neuen Snapshot anlegen.

## Testdaten

Alle Namen, Daten und Token (`testtoken`) sind erfunden. In Modul 11 gibt es keine echte Cloud-Anbindung, sondern eine Attrappe.

## Aufräumen

Übungsordner mit `rm -r ~/uebungNN` entfernen; das Testkonto `ue-skript` entfernt Modul 07 selbst. Eingetragene Cron-Einträge mit `crontab -l` prüfen.
