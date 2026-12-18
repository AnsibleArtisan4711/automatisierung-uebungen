# Labor und Werkzeuge einrichten

*Erstellt am 18.12.2026. Ausgeführt im Cloud-Container mit `ansible-core` 2.22.1; das Hyper-V-Labor wurde nicht aufgebaut.*

## Rechner (Lehrplan)

| Name | Rolle |
|---|---|
| `ctl01` | Steuerungsrechner (Linux) mit Ansible |
| `web01`, `db01` | Linux-Ziele (SSH-Schlüssel) |
| `win01` | Windows-Ziel (WinRM, Modul 07) |

Die Skripte und Schritte im Kurs ersetzen die Ziele durch die Verbindungsart `local`, damit ein einziger Rechner genügt.

## Werkzeuge

```bash
sudo apt install python3 python3-venv
python3 -m venv ~/ansible-venv
~/ansible-venv/bin/pip install ansible-core yamllint
~/ansible-venv/bin/ansible --version | head -n 1
```

*Erwartet im Test:* `ansible [core 2.22.1]` (neuere Versionen können abweichen). Für Modul 07 zusätzlich `pip install pywinrm` und die Sammlung `ansible.windows`; für den vollständigen Test in Modul 08 `pip install ansible-lint` (nicht geprüft).

## Arbeitsordner

`/tmp/p21` (Projekt in `/tmp/p21/proj`, Zieldateien in `/tmp/p21/ziel`). Alles dort darf gelöscht werden: `rm -rf /tmp/p21`.
