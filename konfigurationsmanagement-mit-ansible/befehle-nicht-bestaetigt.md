# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau des Hyper-V-Labors (privater Switch `Lab-Ansible`, `ctl01`, `web01`, `db01`, `win01`) | – | laut Lehrplan aufbauen und prüfen |
| 01 | `ansible-inventory`, `ansible` (Modul `ping`, `file`) mit Verbindungsart `local` | echt ausgeführt (ansible-core 2.22.0); **SSH zu anderen Hosts nicht ausgeführt** | Inventar auf `ctl01` mit SSH-Schlüsseln zu `web01` und `db01` aufbauen |
| 02 | `ansible`, `ansible-playbook` (`--check`, `--syntax-check`, `--list-tasks`) | echt ausgeführt (Verbindungsart `local`) | dasselbe gegen `web01` und `db01` per SSH ausführen |
| 03 | `group_vars`, `host_vars`, `loop`, `when`, `register`, Filter | echt ausgeführt | wie Modul 2 |
| 04 | `template`, Handler, `--diff`, `flush_handlers` | echt ausgeführt; Dienste (`systemd`) nicht angesprochen | Handler mit echtem Dienst-Neustart im Labor testen |
| 05 | `ansible-galaxy role init`, Rollen, Abhängigkeiten, Tags | echt ausgeführt | Rolle im Labor ausrollen |
| 06 | `ansible-vault` (`encrypt`, `view`, `rekey`, `decrypt`, `encrypt_string`) | echt ausgeführt | Vault-Kennwort im Passwortmanager ablegen |
| 07 | `ansible-doc`, `--syntax-check` mit `ansible.windows`, `pywinrm` | Syntax und Fehlerbild echt; **kein Windows, keine WinRM-Verbindung** | WinRM auf `win01` einrichten und Playbook ausführen |
| 08 | `yamllint`, `assert`, `block/rescue/always`, Abnahmeliste | echt ausgeführt; **`ansible-lint` nicht ausgeführt** (Installation scheiterte) | `ansible-lint` auf dem Übungsrechner nachinstallieren |

**Nachtrag 18.12.2026:** Im Container erneut ausgeführt: alle acht Skripte (`ansible-core` 2.22.1, `yamllint`), Verbindungsart `local`. Nicht ausgeführt: SSH zu anderen Hosts, WinRM und Windows (Modul 07), Dienste (`systemd`) in Modul 04, `ansible-lint` (Modul 08), `pywinrm` in der frischen Umgebung.
