# Labor und Werkzeuge einrichten

*Erstellt am 18.12.2026. Ausgeführt im Cloud-Container; das Hyper-V-Labor (`ci01`) wurde nicht aufgebaut, GitLab und Jenkins nicht installiert.*

## Rechner (Lehrplan)

| Name | Rolle |
|---|---|
| `ci01` | Linux-Rechner für Git, Pipeline-Übungen und später GitLab oder Jenkins |

## Pakete

```bash
sudo apt update
sudo apt install git python3 python3-yaml tar
git --version; python3 --version
```

*Erwartet im Test:* eine Git- und eine Python-3-Version (andere Versionen als im Test sind möglich).

## Lernwerkzeuge im Kursordner

- `runner.py`: führt eine vereinfachte `.gitlab-ci.yml` aus (Stufen, Variablen, Artefakte, Cache, `when`, `allow_failure`); ein Modell, **kein** GitLab Runner.
- `05-jenkinsfile-im-ueberblick/jenkinsfile_lint.py`: Formprüfung eines Jenkinsfiles; **kein** Jenkins.

## Arbeitsordner

`/tmp/p65`; zum Aufräumen genügt `rm -rf /tmp/p65`. Die Git-Einstellungen der Übung liegen in `/tmp/p65/gitconfig` (über `GIT_CONFIG_GLOBAL`).
