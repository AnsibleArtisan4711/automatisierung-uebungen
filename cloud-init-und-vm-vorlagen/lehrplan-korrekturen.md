# Anmerkungen zum Lehrplan P23

Beim Ausarbeiten und Testen aufgefallene Punkte. Der Lehrplan selbst wurde zusammen mit der Übungsreihe erstellt und danach **nicht** verändert.

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Ausführung:** Echt liefen die Werkzeuge `cloud-init` (nur `schema` und `devel`), `cloud-localds`, `isoinfo`, `qemu-img`, `xmllint` und der HCL-Parser im Cloud-Container. **Nicht** ausgeführt wurden ein VM-Start mit cloud-init, Hyper-V, Proxmox, Cloud-Anbieter, Windows, Sysprep und Packer. | Übungen im Hyper-V-Labor mit echten VMs nachvollziehen. |
| 2 | alle | **Quellen:** Die Dokumentation von cloud-init, Hyper-V, Proxmox und Packer wurde nicht gelesen. Angaben zu Stufen, Datenquellen, Befehlen und Menünamen sind Fachwissen und im Text gekennzeichnet. | Dokumentation lesen; Angaben belegen. |
| 3 | 01 | **Schreibschutz:** `chmod a-w` schützt nicht gegen root; die Prüfsumme ist der eigentliche Schutz. | Berechtigungen im Betrieb gesondert regeln. |
| 4 | 03 | **Folgemeldungen:** `cloud-init schema` meldet bei einem Fehler im Benutzereintrag mehrere Folgemeldungen (E4, E5); die erste ist maßgeblich. | Beim Lesen der Ausgabe die erste Meldung beachten. |
| 5 | 06 | **VHD-Größe:** Das Format `vpc` rundet die Größe nach Geometrie (1073995776 statt 1073741824 Bytes). | Bei Importen auf die Größe achten. |
| 6 | 07 | **Priorität:** Modul 7 ist Priorität 2; kein anderes Modul setzt es voraus. Sysprep-Aufruf und Optionen sind nicht geprüft. | Bei Zeitmangel entfallen lassen. |
| 7 | 08 | **Verallgemeinerung:** Das Skript wurde nur auf einem nachgebauten Baum ausgeführt; seine Vollständigkeit für echte Systeme ist nicht geprüft. Nie auf dem laufenden System ausführen. | Im Labor auf einem Abbild testen. |
