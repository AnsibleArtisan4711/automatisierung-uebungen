# Übung Modul 09: Git in CI/CD und Automation

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese. Es läuft keine Pipeline; ausgeführt werden nur Hooks und Skripte lokal.

## Lernziele

- Einen `commit-msg`-Hook über `core.hooksPath` verteilen.
- Einen serverseitigen `pre-receive`-Check bauen.
- Aus dem Diff die zu bauenden Dienste eines Monorepos bestimmen und Zwei- und Drei-Punkte-Vergleich unterscheiden.
- Ein Diagnoseskript für flache Klone, fehlende Tags und detached HEAD schreiben.

## Voraussetzungen

Git ab 2.32, Module 01 bis 08. Skript Modul 09.

## Hintergrund

Pipelines starten bei Git-Ereignissen (Push, Pull Request, Tag). Damit sie richtig arbeiten, brauchen sie den passenden **Klon**: Flache Klone sparen Zeit, aber ihnen fehlen Tags und Historie. Regeln setzt man **serverseitig** durch (`pre-receive`, Plattform-Schutz); **clientseitige Hooks** helfen den Entwicklern, sind aber keine Durchsetzung. Bei Monorepos bestimmt der **Diff**, was gebaut wird.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Hook** | Skript, das Git bei einem Ereignis aufruft |
| **`core.hooksPath`** | Ordner für Hooks, der versioniert werden kann |
| **`pre-receive`** | serverseitiger Hook vor dem Annehmen eines Pushs |
| **Drei-Punkte-Diff** | Vergleich ab dem gemeinsamen Vorfahren (`a...b`) |
| **Flacher Klon** | Klon mit begrenzter Historie (`--depth`) |

## Material

Übungsordner `~/uebung09`.

## Aufgabe

### Aufgabe 1: `commit-msg`-Hook

Prüfe den Betreff und verteile den Hook über `core.hooksPath`.

### Aufgabe 2: `pre-receive`

Lehne Pushes ab, in denen die Datei `VERSION` fehlt.

### Aufgabe 3: Dienste und Diff

Bestimme betroffene Dienste und vergleiche Zwei- und Drei-Punkte-Diff.

### Aufgabe 4: Diagnose

Erkenne flachen Klon, fehlende Tags und detached HEAD.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung09 && cd ~/uebung09
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: `commit-msg`-Hook

```bash
cd ~/uebung09 && git init -q h && cd h
mkdir .githooks
cat > .githooks/commit-msg <<'EOF'
#!/bin/bash
if ! head -1 "$1" | grep -Eq '^(feat|fix|docs|chore): .+'; then
  echo "Betreff muss dem Muster 'typ: text' folgen (feat, fix, docs, chore)." >&2
  exit 1
fi
EOF
chmod +x .githooks/commit-msg
git config core.hooksPath .githooks
git commit -q --allow-empty -m "irgendwas"; echo "rc=$?"
git commit -q --allow-empty -m "feat: Login"; echo "rc=$?"
```
*Erwartet:* Der erste Commit bricht mit der Meldung ab (`rc=1`), der zweite geht durch (`rc=0`).

*Kontrolle:* Du erklärst, warum `.githooks` besser verteilbar ist als `.git/hooks` (liegt im Repository, `.git/hooks` nicht), und warum es trotzdem keine Durchsetzung ist (`git config` muss jeder selbst setzen).

### Aufgabe 2: `pre-receive`

```bash
cd ~/uebung09 && git init -q --bare srv.git
git clone -q srv.git arb 2> /dev/null && cd arb
cat > ../srv.git/hooks/pre-receive <<'EOF'
#!/bin/bash
nullsha=0000000000000000000000000000000000000000
while read alt neu ref; do
  [ "$neu" = "$nullsha" ] && continue
  if ! git cat-file -e "$neu:VERSION" 2>/dev/null; then
    echo "Abgelehnt: Datei VERSION fehlt in $ref." >&2
    exit 1
  fi
done
EOF
chmod +x ../srv.git/hooks/pre-receive
echo x > a.txt && git add a.txt && git commit -q -m "ohne VERSION"
git push origin main 2>&1 | grep -E 'Abgelehnt|rejected'
echo 1.0.0 > VERSION && git add VERSION && git commit -q -m "mit VERSION"
git push -q origin main; echo "rc=$?"
```
*Erwartet:* Der erste Push wird mit `remote: Abgelehnt: Datei VERSION fehlt in refs/heads/main.` und `! [remote rejected] main -> main (pre-receive hook declined)` abgelehnt. Der zweite geht durch (`rc=0`).

*Kontrolle:* Du erklärst, warum dieser Hook ein Client nicht umgehen kann.

### Aufgabe 3: Dienste und Diff

```bash
cd ~/uebung09 && git init -q mono && cd mono
mkdir -p services/a services/b services/c shared
for d in services/a services/b services/c shared; do echo x > $d/f.txt; done
git add . && git commit -q -m "Basis"
cat > ~/uebung09/dienste.sh <<'EOF'
#!/bin/bash
# $1 = Basis-Referenz; gibt die zu bauenden Dienste aus
geaendert=$(git diff --name-only "$1"...HEAD)
if echo "$geaendert" | grep -q '^shared/'; then printf 'a\nb\nc\n'; exit 0; fi
echo "$geaendert" | awk -F/ '$1=="services"{print $2}' | sort -u
EOF
git switch -q -c pr
echo y >> services/b/f.txt && git commit -q -am "b ändern"
echo "--- nur b:"; bash ~/uebung09/dienste.sh main
echo z >> shared/f.txt && git commit -q -am "shared ändern"
echo "--- shared geändert:"; bash ~/uebung09/dienste.sh main | tr '\n' ' '; echo
git switch -q main && echo m > m.txt && git add m.txt && git commit -q -m "main geht weiter" && git switch -q pr
echo "--- Zwei Punkte (main..pr):"; git diff --name-only main..pr
echo "--- Drei Punkte (main...pr):"; git diff --name-only main...pr
```
*Erwartet:* Zuerst `b`, nach der Änderung an `shared/` alle drei Dienste (`a b c`). Der Zwei-Punkte-Diff listet auch `m.txt` (die Änderung kam von `main`), der Drei-Punkte-Diff nur `services/b/f.txt` und `shared/f.txt`.

*Kontrolle:* Du erklärst, warum man für die Änderungsliste eines Pull Requests den Drei-Punkte-Vergleich nimmt (er zeigt nur, was der Zweig selbst geändert hat).

### Aufgabe 4: Diagnose

```bash
cd ~/uebung09 && git init -q q && cd q
for i in 1 2 3; do git commit -q --allow-empty -m "Stand $i"; done
git tag -a v1 -m v1 HEAD~2
cat > ~/uebung09/diagnose.sh <<'EOF'
#!/bin/bash
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then echo "Klon ist flach -> git fetch --unshallow"; else echo "Klon ist vollständig"; fi
if [ -n "$(git tag)" ]; then echo "Tags vorhanden"; else echo "Keine Tags -> git fetch --tags"; fi
if b=$(git symbolic-ref -q --short HEAD); then echo "Branch: $b"; else echo "Detached HEAD bei $(git rev-parse --short HEAD)"; fi
EOF
cd ~/uebung09 && git clone -q --depth 1 "file://$PWD/q" flach && cd flach
echo "=== flacher Klon"; bash ~/uebung09/diagnose.sh
git switch -q --detach HEAD
echo "=== detached"; bash ~/uebung09/diagnose.sh | tail -1
git fetch -q --unshallow --tags
echo "=== nach unshallow"; bash ~/uebung09/diagnose.sh | head -2
```
*Erwartet:* Im flachen Klon `Klon ist flach`, `Keine Tags` und `Branch: main`. Nach dem Umschalten `Detached HEAD bei` und ein kurzer Hash. Nach `fetch --unshallow --tags` `Klon ist vollständig` und `Tags vorhanden`.

*Kontrolle:* Du erklärst, welche Pipeline-Fehler daraus entstehen (zum Beispiel falsche Versionsnummer, fehlender Changelog).

## Hinweise

- Bei `--depth 1` gilt der Klon als flach, bis du `--unshallow` holst. Dabei kann viel Daten übertragen werden; in großen Repositories vorher nachdenken.
- Die Skripte zeigen das Prinzip. Echte Pipelines (GitHub Actions, GitLab CI, Jenkins) wurden nicht ausgeführt.
- `pre-receive` kann bei Plattformen wie GitHub nicht selbst installiert werden; dort nutzt man deren Schutzregeln. Die Einrichtung dort wurde nicht geprüft.

## Kontrollfragen

1. Warum sind clientseitige Hooks keine Durchsetzung?
2. Was ist der Unterschied zwischen `a..b` und `a...b` bei `git diff`?
3. Welche Maßnahmen machen einen Build reproduzierbar?
4. Warum können Tags in einem flachen Klon fehlen?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `rc=1`, dann `rc=0`.

**Aufgabe 2:** Der Server lehnt den Push ohne `VERSION` ab.

**Aufgabe 3:** `b`, dann `a b c`; Drei-Punkte-Diff ohne `m.txt`.

**Aufgabe 4:** Flach, keine Tags, Branch; nach `--unshallow --tags` vollständig mit Tags.

**Kontrollfragen:** (1) Der Entwickler kann sie ausschalten (`--no-verify`) oder gar nicht einrichten. (2) `a..b` vergleicht die beiden Spitzen, `a...b` ab dem gemeinsamen Vorfahren. (3) Fester Commit, festgelegte Abhängigkeiten, gepinnte Werkzeuge, feste Zeitstempel. (4) Der flache Klon holt nur die jüngste Historie und die darin erreichbaren Tags.

</details>

## Erweiterungen

- Ergänze `dienste.sh` um eine Abhängigkeitsliste (Dienst `a` hängt von `b` ab).
- Schreibe einen `pre-push`-Hook, der Pushes auf `main` verhindert.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 09.
- Git-Dokumentation: `git help githooks`, `git help diff`, `git help clone` (`--depth`) auf dem Übungssystem.
