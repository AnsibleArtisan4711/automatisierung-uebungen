# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau des Hyper-V-Labors (privater Switch `Lab-IaC`, `iac01`, lokaler Virtualisierungshost als Ziel) | – | laut Lehrplan aufbauen und prüfen |
| 01 | `python-hcl2` (HCL einlesen), `tfsim.py validate/plan/apply` | HCL-Parser echt; Plan und Apply Modell; **Terraform/OpenTofu nicht ausgeführt** | `terraform init/validate/plan/apply` bzw. `tofu …` im Labor ausführen |
| 02 | `tfsim.py` mit `count`, `depends_on`, Datenquelle `local_file` | Modell | mit einem echten Provider (Hyper-V, Proxmox) nachvollziehen |
| 03 | `tfsim.py` mit Variablen, `-var`, `TF_VAR_…`, `sensitive` | Modell | im Labor mit echten Variablen und `.tfvars` nachvollziehen |
| 04 | `tfsim.py graph/plan/apply/destroy` | Modell (Reihenfolge, Ersetzen, Zyklus) | Plan-Ausgaben mit dem echten Werkzeug vergleichen |
| 05 | `tfsim.py` mit Zustandsdatei, Drift, Sperrdatei, `-state` | Modell; keine echten Backends | Remote-Backend mit Sperre im Labor testen |
| 06 | `tfsim.py` mit lokalem Modul, Eingaben, Ausgaben | Modell; keine Registry-Module | Modul mit echtem Provider anwenden |
| 07 | `tfsim.py import`, `cloud-init schema`, `ansible-inventory --graph` | cloud-init und Ansible echt (26.2 bzw. 2.22.0); Import Modell | Import eines echten Objekts im Labor |
| 08 | `grep` (Geheimnissuche), `tfsim.py`, `stat` | echt bzw. Modell | Suchwerkzeug für Geheimnisse einsetzen (nicht getestet) |

**Nachtrag 18.12.2026:** die Ausgabe entsprach `beispiele/` ohne Abweichung; echt war das Einlesen der HCL-Dateien (`python-hcl2`), `cloud-init schema` und `ansible-inventory`, alles andere ein Python-Lernmodell (`tfsim.py`) mit dem Ressourcentyp `local_file` Nicht ausgeführt: Terraform, OpenTofu, Provider, echte Ressourcen, Remote State, Schreib- und Planungsaufgaben. Einige Modulskripte (2, 3, 4, 6) enden mit dem Rückgabewert 1, weil sie am Schluss absichtlich einen Fehlerfall vorführen; die Ausgabe entspricht `beispiele/`. Im Container wurden `python-hcl2`, `lxml`, `cloud-init` und `ansible-core` installiert (apt/pip). Es wurde keine externe Quelle gelesen.
