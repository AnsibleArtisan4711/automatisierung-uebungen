#!/usr/bin/env bash
# Modul 5 (Priorität 2): Jenkinsfile lesen und formal prüfen. Jenkins selbst wird NICHT ausgeführt (nicht installiert).
. "$(dirname "$0")/../lab.sh"
lab_up; D="$(dirname "$0")"
step "1. Aufbau des Beispiel-Jenkinsfiles (Text, erfunden)"
grep -nE "^\s*(pipeline|agent|environment|stages|stage\(|steps|post|failure)" "$D/Jenkinsfile.beispiel" | sed 's/^\([0-9]*\):\s*/\1: /'
step "2. Formale Prüfung mit dem Lernwerkzeug"
python3 "$D/jenkinsfile_lint.py" "$D/Jenkinsfile.beispiel"; echo "Rückgabecode: $?"
step "3. Fehlerhafte Fassung: Klammer fehlt, steps fehlt, Klartext-Zugangswert"
cat > "$W/kaputt" <<'J'
pipeline {
    agent any
    stages {
        stage('Test') {
            sh 'echo nichts'
        }
        stage('Deploy') {
            steps {
                sh 'deploy.sh --password="Beispiel-Pw-9"'
            }
        }
    }
J
python3 "$D/jenkinsfile_lint.py" "$W/kaputt"; echo "Rückgabecode: $?"
step "4. Gegenüberstellung (Text, aus Fachwissen)"
cat <<'T'
GitLab CI: .gitlab-ci.yml im Repository, Jobs mit script, Läufer (Runner) holen Aufträge
Jenkins  : Jenkinsfile im Repository, Pipeline mit stages und steps, Agent führt aus
Gemeinsam: Pipeline als Code, Versionierung im Repository, Stufen, Artefakte
T
step "5. Nicht ausgeführt"
echo "Jenkins war im Testcontainer nicht installiert; Syntax von Groovy und Plugins wurden nicht geprüft."
