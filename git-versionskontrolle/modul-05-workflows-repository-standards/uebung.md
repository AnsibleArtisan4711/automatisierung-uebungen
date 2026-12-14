# Übung Modul 05: Git Workflows und Repository-Standards

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese.

## Lernziele

- Ein Feature-Flag nachbauen, das Halbfertiges vor Nutzern verbirgt.
- Veraltete Branches mit einer Abfrage finden.
- Einen GitFlow-Zyklus mit Feature, Release und Hotfix durchspielen.
- Serverseitig das Verschieben von Tags verbieten und geänderte Dienste eines Monorepos ermitteln.

## Voraussetzungen

Git ab 2.32, Module 01 bis 04. Skript Modul 05.

## Hintergrund

Ein **Workflow** legt fest, wie ein Team Zweige nutzt. **Trunk-Based Development** arbeitet mit kurzen Zweigen und Feature-Flags; **GitFlow** trennt `develop`, Feature-, Release- und Hotfix-Zweige. Schutzregeln für Zweige und Tags müssen auf dem **Server** durchgesetzt werden, weil jeder Client sie umgehen kann. Ein **Monorepo** bündelt viele Dienste; Werkzeuge wählen anhand des Diffs aus, was neu gebaut wird.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Feature-Flag** | Schalter, der eine Funktion an- oder ausschaltet |
| **GitFlow** | Workflow mit `develop`, Feature-, Release- und Hotfix-Zweigen |
| **`update`-Hook** | serverseitiger Hook, der jede einzelne Referenz prüft |
| **Monorepo** | ein Repository für mehrere Dienste |
| **Backport** | Fix aus dem Hauptzweig auf einen älteren Zweig bringen |

## Material

Übungsordner `~/uebung05`.

## Aufgabe

### Aufgabe 1: Feature-Flag und alte Branches

Baue ein Flag nach und liste Branches auf, die älter als zwei Tage sind.

### Aufgabe 2: GitFlow-Zyklus

Spiele Feature, Release und Hotfix durch und prüfe, dass der Hotfix in `main` und `develop` ankommt.

### Aufgabe 3: Tags schützen

Verbiete serverseitig das Verschieben eines bestehenden Tags.

### Aufgabe 4: Geänderte Dienste im Monorepo

Schreibe ein Skript, das aus dem Diff die betroffenen Dienste nennt.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung05 && cd ~/uebung05
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Feature-Flag und alte Branches

```bash
cd ~/uebung05 && git init -q ff && cd ff
echo 'FLAG_NEU=aus' > config.txt
printf '. ./config.txt\nif [ "$FLAG_NEU" = an ]; then echo neu; else echo alt; fi\n' > run.sh
git add . && git commit -q -m "Flag aus"
echo '# Teil 1 der neuen Funktion' >> run.sh && git commit -q -am "Funktion Teil 1 (Flag aus)"
bash run.sh
sed -i 's/aus/an/' config.txt && git commit -q -am "Flag an"
bash run.sh
ALT=$(date -d '10 days ago' +%Y-%m-%dT%H:%M:%S)
git switch -q -c alt-1 && GIT_AUTHOR_DATE=$ALT GIT_COMMITTER_DATE=$ALT git commit -q --allow-empty -m "alter Zweig"
git switch -q main
git switch -q -c frisch && git commit -q --allow-empty -m "frischer Zweig" && git switch -q main
echo "--- älter als zwei Tage:"
git for-each-ref refs/heads --format='%(committerdate:unix) %(refname:short)' | awk -v grenze=$(date -d '2 days ago' +%s) '$1 < grenze {print $2}'
```
*Erwartet:* Zuerst `alt`, nach dem Einschalten des Flags `neu`. Die Abfrage nennt nur `alt-1`.

*Kontrolle:* Du erklärst, warum die Funktion schon in `main` stehen darf, während das Flag aus ist.

### Aufgabe 2: GitFlow-Zyklus

```bash
cd ~/uebung05 && git init -q gf && cd gf
git commit -q --allow-empty -m "Start"
git switch -q -c develop
git switch -q -c feature/a && echo a > a.txt && git add a.txt && git commit -q -m "Feature a"
git switch -q develop && git merge -q --no-ff --no-edit feature/a
git switch -q -c release/1.0 && echo 1.0 > VERSION && git add VERSION && git commit -q -m "Version 1.0"
git switch -q main && git merge -q --no-ff --no-edit release/1.0 && git tag -a v1.0 -m "Release 1.0"
git switch -q develop && git merge -q --no-ff --no-edit release/1.0
git switch -q -c hotfix/1.0.1 main && echo 1.0.1 > VERSION && git commit -q -am "Hotfix 1.0.1"
git switch -q main && git merge -q --no-ff --no-edit hotfix/1.0.1 && git tag -a v1.0.1 -m "Hotfix"
git switch -q develop && git merge -q --no-ff --no-edit hotfix/1.0.1
git log --oneline --graph --all --decorate | head -20
for z in main develop; do git merge-base --is-ancestor hotfix/1.0.1 $z && echo "Hotfix in $z: ja"; done
```
*Erwartet:* Die Grafik zeigt Merge-Commits für Feature, Release und Hotfix. Beide Zeilen `Hotfix in main: ja` und `Hotfix in develop: ja`. Die Tags `v1.0` und `v1.0.1` stehen an den Merge-Commits auf `main`.

*Kontrolle:* Du erklärst, was passiert, wenn du den Hotfix nicht nach `develop` zurückführst: Der Fehler kehrt mit dem nächsten Release zurück.

### Aufgabe 3: Tags schützen

```bash
cd ~/uebung05 && git init -q --bare tags.git
git clone -q tags.git tarb 2> /dev/null && cd tarb
git commit -q --allow-empty -m "eins" && git tag -a v1 -m v1 && git push -q origin main v1
git commit -q --allow-empty -m "zwei"
cat > ../tags.git/hooks/update <<'EOF'
#!/bin/bash
ref="$1"; alt="$2"
if [[ "$ref" == refs/tags/* && "$alt" != 0000000000000000000000000000000000000000 ]]; then
  echo "Tag $ref existiert schon und darf nicht verschoben werden." >&2
  exit 1
fi
exit 0
EOF
chmod +x ../tags.git/hooks/update
git tag -f -a v1 -m "verschoben" > /dev/null
echo "--- Verschieben:"
git push --force origin v1 2>&1 | grep -E 'Tag|rejected'
git tag -a v2 -m v2
echo "--- Neuer Tag:"
git push origin v2 2>&1 | tail -1
```
*Erwartet:* Das Verschieben von `v1` wird abgelehnt (`remote: Tag refs/tags/v1 existiert schon und darf nicht verschoben werden.` und `! [remote rejected] v1 -> v1 (hook declined)`). Der neue Tag `v2` geht durch (`* [new tag] v2 -> v2`).

*Kontrolle:* Du erklärst, warum ein Hook auf dem Server nötig ist: Ein clientseitiger Hook ließe sich einfach umgehen.

### Aufgabe 4: Geänderte Dienste im Monorepo

```bash
cd ~/uebung05 && git init -q mono && cd mono
mkdir -p services/web services/api services/db
for s in web api db; do echo $s > services/$s/app.txt; done
git add . && git commit -q -m "Basis"
cat > ~/uebung05/geaendert.sh <<'EOF'
#!/bin/bash
# Gibt die Dienste aus, deren Dateien sich zwischen $1 und $2 geändert haben.
git diff --name-only "$1" "$2" | awk -F/ '$1=="services"{print $2}' | sort -u
EOF
chmod +x ~/uebung05/geaendert.sh
echo neu >> services/api/app.txt && git commit -q -am "api ändern"
echo "--- nach api-Änderung:"; ~/uebung05/geaendert.sh HEAD~1 HEAD
echo x > README.txt && git add README.txt && git commit -q -m "nur README"
echo "--- nach README-Änderung (nichts erwartet):"; ~/uebung05/geaendert.sh HEAD~1 HEAD
```
*Erwartet:* Nach der ersten Änderung nennt das Skript `api`, nach der zweiten nichts, weil `README.txt` nicht unter `services/` liegt.

*Kontrolle:* Du beschreibst, wie eine Pipeline mit dieser Ausgabe nur den Dienst `api` baut.

## Hinweise

- Schutzregeln wie „kein Force-Push“ oder „Tags nicht verschieben“ gehören auf den Server; Plattformen bieten sie als Branch- und Tag-Schutz. Wie das in deinem Konto konfiguriert wird, wurde nicht geprüft.
- Im Test steht der Hotfix in beiden Zweigen, weil beide Merges ausgeführt wurden. Vergisst du einen, fehlt er dort.
- Die Zeitangaben der Branches hängen vom Tag der Ausführung ab; entscheidend ist der Vergleich mit der Grenze.

## Kontrollfragen

1. Welche Voraussetzungen braucht Trunk-Based Development?
2. Wohin muss ein Hotfix in GitFlow zurückgeführt werden?
3. Warum muss ein Tag-Schutz serverseitig wirken?
4. Wie ermittelt man in einem Monorepo, was neu gebaut werden muss?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `alt`, dann `neu`; die Abfrage nennt `alt-1`.

**Aufgabe 2:** Beide Prüfungen melden „ja“.

**Aufgabe 3:** Der Server lehnt das Verschieben ab, ein neuer Tag geht durch.

**Aufgabe 4:** `api` nach der ersten Änderung, nichts nach der zweiten.

**Kontrollfragen:** (1) Kleine Commits, automatisierte Tests, Feature-Flags. (2) Nach `main` und nach `develop`. (3) Weil Clients Regeln umgehen können. (4) Aus dem Diff der Änderung, zugeordnet zu Verzeichnissen.

</details>

## Erweiterungen

- Erweitere `geaendert.sh` um eine Zuordnung, die bei Änderungen an `services/db` auch `api` meldet (Abhängigkeit).
- Schreibe einen `update`-Hook, der Pushes auf `main` ohne Merge-Commit ablehnt.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 05.
- Git-Dokumentation: `git help githooks`, `git help for-each-ref`, `git help merge-base` auf dem Übungssystem.
