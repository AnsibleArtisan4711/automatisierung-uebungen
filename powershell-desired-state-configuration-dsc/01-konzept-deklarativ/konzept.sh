#!/usr/bin/env bash
# Modul 1: Konzept der deklarativen Konfiguration (Get/Test/Set), Stand der DSC-Versionen. Modell (dscsim.py); DSC und PowerShell nicht ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Imperativ: ein Skript, das bei jedem Lauf etwas anhängt (nicht idempotent)"
mkdir -p ziel
for i in 1 2; do echo "Hallo" >> ziel/imperativ.txt; done
echo "Zeilen nach zwei Läufen: $(wc -l < ziel/imperativ.txt)"
step "2. Deklarativ: der Sollzustand (Datei hat genau diesen Inhalt); das Modell prüft und ändert nur bei Abweichung"
cat > datei.yaml <<'YAML'
configuration: Beispiel
node: srv01
resources:
  - type: File
    name: Gruss
    props: {DestinationPath: /daten/gruss.txt, Contents: "Hallo\n", Ensure: Present}
YAML
cat datei.yaml
dsc compile datei.yaml out
step "3. Die drei Operationen: Test (stimmt der Zustand?), Set (herstellen), Get (Ist-Zustand lesen)"
dsc test out/srv01.json
dsc set out/srv01.json
dsc test out/srv01.json
dsc get out/srv01.json
step "4. Zweimal anwenden: der zweite Lauf ändert nichts (idempotent)"
dsc set out/srv01.json
echo "Zeilen der Zieldatei: $(wc -l < "$DSC_ROOT/knoten/srv01/daten/gruss.txt")"
step "5. Stand der DSC-Versionen (nach Microsoft Learn, Suchauszüge gelesen am 20.11.2026; nicht ausgeführt)"
cat <<'TXT'
Laut Übersichtsseite gibt es vier Versionen von DSC:
 1. Microsoft DSC 3.0: neue, plattformübergreifende Version; eigenständiges Programm, nicht von PowerShell abhängig; Konfigurationen in JSON oder YAML;
    kein Local Configuration Manager, das Programm wird als Befehl aufgerufen und läuft nicht als Dienst.
 2. PowerShell DSC 3.0 (Vorschau): Version für Azure Machine Configuration unter Linux.
 3. PowerShell DSC 2.0: ab PowerShell 7.2 nicht mehr im Paket, als Modul PSDesiredStateConfiguration 2.0.5 aus dem PowerShell Gallery erhältlich.
 4. PowerShell DSC 1.1: ältere Version, die mit Windows PowerShell 5.1 ausgeliefert wurde (LCM, MOF-Dateien).
Dieser Kurs übt das Prinzip (Konfiguration, Ressourcen, LCM, Push/Pull, Drift) am Beispiel von DSC 1.1; zur Zukunft (Support,
Laufzeiten) wurde keine Aussage gefunden - nicht bestätigt.
TXT
step "6. So sähe der Sollzustand in PowerShell aus (TEXT, NICHT ausgeführt, Syntax ungeprüft)"
cat <<'PS1'
Configuration Beispiel {
    Node 'srv01' {
        File Gruss {
            DestinationPath = 'C:\daten\gruss.txt'
            Contents        = "Hallo`n"
            Ensure          = 'Present'
        }
    }
}
PS1
