#!/usr/bin/env bash
# Modul 2: Konfigurationen, Ressourcen, Abhängigkeiten, Kompilieren. Modell (dscsim.py).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Eine Konfiguration mit drei Ressourcen (Dienst steht VOR der Datei, hängt aber von ihr ab)"
web01_yaml
cat web01.yaml
step "2. Kompilieren: Reihenfolge nach Abhängigkeiten, plus Prüfsumme"
dsc compile web01.yaml out
python3 -c "import json;print([r['type']+'/'+r['name'] for r in json.load(open('out/web01.json'))['resources']])"
echo "Prüfsummendatei: $(wc -c < out/web01.json.checksum) Zeichen (64 + Zeilenende)"
step "3. Anwenden in dieser Reihenfolge"
dsc set out/web01.json
step "4. Fehler beim Kompilieren: Pflichteigenschaft fehlt"
sed 's/DestinationPath: \/inetpub\/index.html, //' web01.yaml > f1.yaml
dsc compile f1.yaml out
step "5. Fehler: dependsOn verweist auf etwas, das es nicht gibt"
sed 's#File/Startseite#File/Fehlt#' web01.yaml > f2.yaml
dsc compile f2.yaml out
step "6. Fehler: Zyklus"
cat > f3.yaml <<'YAML'
configuration: Zyklus
node: web01
resources:
  - {type: Setting, name: A, props: {Key: a, Value: "1"}, dependsOn: [Setting/B]}
  - {type: Setting, name: B, props: {Key: b, Value: "1"}, dependsOn: [Setting/A]}
YAML
dsc compile f3.yaml out
step "7. Fehler: unbekannter Ressourcentyp und YAML-Syntax"
sed 's/type: Setting/type: Registry/' f3.yaml > f4.yaml
dsc compile f4.yaml out
printf 'configuration: X\nnode: [web01\n' > f5.yaml
dsc compile f5.yaml out
step "8. Die gleiche Konfiguration in PowerShell (TEXT, NICHT ausgeführt, Syntax ungeprüft)"
cat <<'PS1'
Configuration Webserver {
    Node 'web01' {
        File Startseite { DestinationPath = 'C:\inetpub\index.html'; Contents = 'Hallo von web01'; Ensure = 'Present' }
        Service Web     { Name = 'W3SVC'; State = 'Running'; StartupType = 'Automatic'; DependsOn = '[File]Startseite' }
    }
}
# Webserver -OutputPath .\out     (erzeugt je Knoten eine MOF-Datei)
# Start-DscConfiguration -Path .\out -Wait -Verbose
PS1
