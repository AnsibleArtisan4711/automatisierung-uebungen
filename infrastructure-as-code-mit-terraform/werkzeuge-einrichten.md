# Werkzeuge einrichten (P22)

*Erstellt am 18.12.2026.*

## Was du brauchst

| Was | Wofür |
|---|---|
| `bash`, `python3` mit `python-hcl2`, `cloud-init` und `ansible-core` | die Skripte der Module 1 bis 8 (Modul 7 braucht `cloud-init` und `ansible-inventory`) |
| optional: Ubuntu-Server mit Terraform oder OpenTofu | Schritte „Auf einem echten System“, im Kurs nicht ausgeführt |

## Regeln

Mit Terraform/OpenTofu nur Wegwerf-Ressourcen im Testlabor anlegen; `terraform destroy` nicht vergessen; keine Geheimnisse in HCL-Dateien oder Zustand ablegen.

## Aufräumen

Die Modelle schreiben nur im Modulordner beziehungsweise unter `/tmp`.
