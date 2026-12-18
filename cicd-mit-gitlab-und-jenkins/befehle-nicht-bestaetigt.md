# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau des Hyper-V-Labors (privater Switch `Lab-CICD`, `ci01`) | – | laut Lehrplan aufbauen und prüfen |
| 01 | Pipeline als Bash-Funktionen, Rückgabecodes | L (Stufen simuliert) | auf `ci01` wiederholen |
| 02 | `git init --bare`, `pre-receive`, `post-receive`, `git commit --amend`, `git merge --no-ff` | L (Git im Container) | auf `ci01` wiederholen |
| 03 | `.gitlab-ci.yml` (Stufen, `script`, `when: always`) im Lernläufer `runner.py` | Modell: L; GitLab: nicht ausgeführt | Syntax und Verhalten in GitLab prüfen |
| 04 | `variables`, `artifacts`, `cache` im Lernläufer | Modell: L; GitLab: nicht ausgeführt | in GitLab prüfen |
| 05 | `Jenkinsfile.beispiel`, Formprüfung `jenkinsfile_lint.py` | Modell: L; Jenkins: nicht ausgeführt | mit Jenkins ausführen; Groovy-Syntax und Plugins prüfen |
| 06 | `python3 -m unittest`, `bash -n`, Qualitätstor | L | auf `ci01` wiederholen |
| 07 | `ln -sfn`, `mv -T`, Rollback mit Gesundheitsprüfung | L | auf `ci01` wiederholen |
| 08 | Verlauf als CSV, Kennzahlen mit Python, Läufer als Modell | Modell: L | mit echter Pipeline wiederholen |

**Nachtrag 18.12.2026:** Im Container erneut ausgeführt: alle acht Skripte samt `runner.py` und `jenkinsfile_lint.py`; die Ausgaben sind mit den gespeicherten identisch. Nicht ausgeführt: GitLab, GitLab Runner, Jenkins, Groovy-Syntax und Plugins, `image`, `rules` und `only/except` in `.gitlab-ci.yml`.
