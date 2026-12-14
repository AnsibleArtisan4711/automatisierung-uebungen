# Übung Modul 04: Remote Repositories und Kollaboration

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese. Es gibt keinen echten Server und kein GitHub-Konto: Die „Server“ sind lokale Bare-Repositories.

## Lernziele

- Ein Bare-Repository als Server und zwei Klone als Arbeitsplätze aufbauen.
- Eine abgelehnte Übertragung (`fetch first`) mit Rebase und mit Merge lösen.
- Das Umschreiben veröffentlichter Historie serverseitig verbieten.
- Einen Forking-Workflow mit `upstream` nachstellen und Änderungen mit `range-diff` vergleichen.

## Voraussetzungen

Git ab 2.32, Module 01 bis 03. Skript Modul 04.

## Hintergrund

Ein **Remote** ist ein anderes Repository, mit dem du Commits austauschst. Ein **Bare-Repository** hat kein Arbeitsverzeichnis und eignet sich als Server. `fetch` holt Neues, ohne etwas zu ändern; `pull` ist `fetch` plus Integration. Ein `push` wird abgelehnt, wenn der Server Commits hat, die du nicht kennst. Pull Requests und Reviews gibt es nur auf Plattformen wie GitHub; die Abläufe darunter lassen sich lokal nachstellen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **origin** | üblicher Name des Remotes, von dem du geklont hast |
| **Bare-Repository** | Repository ohne Arbeitsverzeichnis, als Server genutzt |
| **upstream** | Remote mit dem Original, aus dem ein Fork entstand |
| **Force-Push** | Push, der Verlauf auf dem Server überschreibt |
| **`range-diff`** | vergleicht zwei Fassungen einer Commit-Serie |

## Material

Übungsordner `~/uebung04`.

## Aufgabe

### Aufgabe 1: Push abgelehnt

Zwei Klone arbeiten gegen einen Server. Löse die Ablehnung einmal per Rebase und einmal per Merge.

### Aufgabe 2: Force-Push verbieten

Verhindere serverseitig das Umschreiben der Historie.

### Aufgabe 3: Fork nachstellen

Baue Original, Fork und `upstream` nach und halte einen Beitrag aktuell.

### Aufgabe 4: Fixup und `range-diff`

Baue eine Korrektur in eine Serie ein und vergleiche vorher und nachher.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung04 && cd ~/uebung04
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Push abgelehnt

```bash
cd ~/uebung04
git init -q --bare server.git
git clone -q server.git anna 2> /dev/null
git clone -q server.git ben 2> /dev/null
cd anna && echo 1 > a.txt && git add a.txt && git commit -q -m "a" && git push -q -u origin main && cd ..
cd ben && git pull -q origin main && echo b > b.txt && git add b.txt && git commit -q -m "b von ben" && git push -q -u origin main && cd ..
cd anna && echo c > c.txt && git add c.txt && git commit -q -m "c von anna"
git push 2>&1 | grep rejected
git pull --rebase -q && git push -q
git log --oneline --graph
cd ..
echo "=== Variante Merge"
cd ben && echo d > d.txt && git add d.txt && git commit -q -m "d von ben" && cd ..
cd anna && echo e > e.txt && git add e.txt && git commit -q -m "e von anna" && git push -q && cd ..
cd ben && git push 2>&1 | grep rejected
git pull --no-rebase --no-edit -q && git push -q
git log --oneline --graph
```
*Erwartet:* Der erste `push` von `anna` wird mit `! [rejected] main -> main (fetch first)` abgelehnt. Nach `pull --rebase` ist die Historie linear (`c von anna` liegt oben auf `b von ben`). In der Merge-Variante entsteht bei `ben` ein Merge-Commit (`Merge branch 'main' of …`).

*Kontrolle:* Du erklärst die Ablehnung (der Server hat einen Commit, den dein Klon nicht kennt) und nennst den Unterschied beider Wege.

### Aufgabe 2: Force-Push verbieten

```bash
cd ~/uebung04/server.git && git config receive.denyNonFastForwards true
cd ~/uebung04/anna
git commit -q --amend -m "e von anna (umgeschrieben)"
git push --force 2>&1 | grep -E 'denying|rejected'
git fetch -q && git reset -q --hard origin/main
git log --oneline | head -3
```
*Erwartet:* Der Server antwortet `remote: error: denying non-fast-forward refs/heads/main (you should pull first)` und `! [remote rejected] main -> main (non-fast-forward)`. Danach setzt `reset --hard origin/main` deinen Klon auf den Stand des Servers zurück.

*Kontrolle:* Du erklärst, warum die Sperre auf dem **Server** liegen muss (ein Client kann sie nicht erzwingen).

### Aufgabe 3: Fork nachstellen

```bash
cd ~/uebung04
git init -q --bare original.git
git clone -q original.git seed 2> /dev/null
cd seed && echo 1 > a.txt && git add a.txt && git commit -q -m "Start" && git push -q origin main && cd ..
git clone -q --bare original.git fork.git
git clone -q fork.git arbeit && cd arbeit
git remote add upstream ../original.git
git switch -q -c beitrag && echo beitrag > b.txt && git add b.txt && git commit -q -m "Beitrag" && git push -q -u origin beitrag
cd ../seed && echo 2 >> a.txt && git commit -q -am "Original läuft weiter" && git push -q origin main
cd ../arbeit && git fetch -q upstream && git rebase -q upstream/main
git push -q --force-with-lease origin beitrag
git remote
git log --oneline --graph --all --decorate
```
*Erwartet:* `git remote` nennt `origin` und `upstream`. Nach dem Rebase liegt `Beitrag` oben auf `Original läuft weiter` und `Start`; die Zeile von `Beitrag` trägt die Namen `beitrag` und `origin/beitrag`, die von `Original läuft weiter` den Namen `upstream/main`.

*Kontrolle:* Du erklärst, warum `--force-with-lease` sicherer ist als `--force` (es bricht ab, wenn jemand anderes den Zweig inzwischen geändert hat).

### Aufgabe 4: Fixup und `range-diff`

```bash
cd ~/uebung04 && git init -q f && cd f
for i in 1 2 3; do echo $i > d$i.txt && git add d$i.txt && git commit -q -m "Datei $i"; done
git switch -q -c pr
seq 1 10 > x.txt && git add x.txt && git commit -q -m "x anlegen"
echo b > y.txt && git add y.txt && git commit -q -m "y anlegen"
git branch alt
echo zusatz >> x.txt && git commit -q -a --fixup HEAD~1
GIT_SEQUENCE_EDITOR=true git rebase -q -i --autosquash main
git log --oneline
git range-diff main alt pr | head -12
```
*Erwartet:* `git log` zeigt nach dem Rebase nur noch zwei Commits der Serie (`y anlegen`, `x anlegen`); die Fixup-Zeile ist eingearbeitet. `range-diff` zeigt zwei Zeilen: `1:` mit `!` (Inhalt verändert, `x.txt` hat die Zeile `zusatz`) und `2:` mit `=` (Inhalt gleich, nur neuer Hash).

*Kontrolle:* Du erklärst, wozu man `range-diff` bei Reviews nutzt: Der Prüfer sieht, was sich zwischen zwei Fassungen **einer Serie** geändert hat.

## Hinweise

- Die Server dieser Übung sind lokale Ordner (`server.git`). Auf einer Plattform sieht der Ablauf gleich aus, nur mit anderer URL.
- `git push --force` auf geteilte Zweige ist riskant; bevorzuge `--force-with-lease`.
- Pull Requests, Reviews und Berechtigungen gibt es lokal nicht; dafür brauchst du eine Plattform. Wie die Plattform im Test-Konto bedient wird, wurde nicht geprüft.

## Kontrollfragen

1. Was ist der Unterschied zwischen `origin` und `origin/main`?
2. Warum ist `git fetch` ungefährlich?
3. Welche zwei Wege gibt es bei `rejected (fetch first)`?
4. Wozu dient ein `upstream`-Remote?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Rebase: lineare Historie; Merge: Merge-Commit.

**Aufgabe 2:** Der Server lehnt den Force-Push ab.

**Aufgabe 3:** Die Remotes heißen `origin` und `upstream`.

**Aufgabe 4:** `range-diff` zeigt `!` und `=`.

**Kontrollfragen:** (1) `origin` ist das Remote, `origin/main` dein gemerkter Stand von dessen Zweig. (2) Es ändert nur Remote-Tracking-Zweige. (3) Rebase auf den neuen Stand oder Merge. (4) Es verweist auf das Original, aus dem der Fork entstand.

</details>

## Erweiterungen

- Schreibe eine Vorlage `pull_request_template.md` mit den Abschnitten Ziel, Änderungen, Tests und Definition of Done.
- Richte `receive.denyDeletes true` ein und beschreibe, was das **nicht** schützt (siehe Modul 08).

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 04.
- Git-Dokumentation: `git help push`, `git help remote`, `git help range-diff`, `git help githooks` auf dem Übungssystem.
