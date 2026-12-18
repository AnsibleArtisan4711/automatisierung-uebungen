# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau des Hyper-V-Labors (privater Switch `Lab-Vorlagen`, `bau01`, Virtualisierungshost als Ziel) | – | laut Lehrplan aufbauen und prüfen |
| 01 | `qemu-img create/info`, `sha256sum` | echt ausgeführt | mit Linux-Cloud-Abbild aus dem Labor wiederholen |
| 02 | `cloud-init schema`, `devel make-mime`, `devel render` | echt ausgeführt (cloud-init 26.2); **kein VM-Start** | user-data in einer VM auf dem Ziel testen |
| 03 | `cloud-init schema --annotate`, Python-YAML | echt ausgeführt; Wirkung in einer VM **nicht geprüft** | in einer VM prüfen, ob Benutzer, Pakete und Dienste wie beschrieben entstehen |
| 04 | `cloud-init schema --schema-type network-config`, `devel net-convert` | echt ausgeführt; Annahme der Adresse **nicht geprüft** | in einer VM prüfen |
| 05 | `cloud-localds`, `isoinfo` | echt ausgeführt; **Einbinden in eine VM nicht geprüft** | Seed-Laufwerk in Hyper-V oder Proxmox einbinden |
| 06 | `qemu-img convert/info/compare` | echt ausgeführt; Hyper-V und Proxmox **nicht ausgeführt** | Abbilder im Zielsystem importieren und starten |
| 07 | `xmllint`, python-hcl2 für Packer-HCL | XML- und HCL-Syntax echt; Sysprep, Windows, Packer **nicht ausgeführt** | Sysprep in Windows-VM und Packer-Build im Labor |
| 08 | Dateioperationen auf nachgebautem Baum, `qemu-img`, `cloud-localds`, `sha256sum` | echt ausgeführt; **kein echtes Abbild** | Verallgemeinerung auf einem echten Abbild testen |

**Nachtrag 18.12.2026:** Alle acht Skripte wurden im Cloud-Container (Ubuntu 24.04) erneut ausgeführt; die Ausgaben entsprachen `beispiele/` ohne Abweichung. Im frischen Container mussten `cloud-init` (26.2 aus den Ubuntu-Paketen), `cloud-image-utils`, `genisoimage` und `python-hcl2` nachinstalliert werden. Nicht ausgeführt: Start einer VM, Hyper-V, Proxmox, Cloud, Sysprep, Packer, Planungs- und Schreibaufgaben. Es wurde keine externe Quelle gelesen.
