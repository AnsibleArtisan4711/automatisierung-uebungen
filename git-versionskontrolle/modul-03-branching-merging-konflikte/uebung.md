# Übung Modul 03: Branching, Merging und Konfliktlösung

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese.

## Lernziele

- Einen Merge-Konflikt erzeugen, lesen und lösen.
- Merge und Rebase an derselben Ausgangslage vergleichen.
- Einen Fix mit `cherry-pick -x` auf einen Release-Branch bringen.
- Mit `--merged` und `--no-merged` löschbare Branches finden und das Squash-Verhalten erklären.

## Voraussetzungen

Git ab 2.32, Module 01 und 02. Skript Modul 03.

## Hintergrund

Ein **Merge** führt zwei Verläufe zusammen. Liegt die Zweigspitze direkt vor dem Ziel, genügt ein **Fast-forward**; sonst entsteht ein Merge-Commit. Ein **Rebase** baut Commits auf einer neuen Basis nach und hält den Verlauf linear. Ein **Konflikt** entsteht, wenn beide Seiten dieselbe Stelle ändern. `cherry-pick` übernimmt einen einzelnen Commit, zum Beispiel einen Fehlerfix.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Fast-forward** | Zweigzeiger wird nur vorgeschoben, kein Merge-Commit |
| **Konfliktmarker** | `<<<<<<<`, `=======`, `>>>>>>>` in der Datei |
| **zdiff3** | Konfliktstil, der zusätzlich den gemeinsamen Vorfahren zeigt |
| **Rebase** | Commits auf neuer Basis erneut anwenden |
| **Cherry-pick** | einen Commit auf einen anderen Zweig übernehmen |

## Material

Übungsordner `~/uebung03`.

## Aufgabe

### Aufgabe 1: Konflikt lösen

Zwei Zweige ändern dieselbe Zeile. Merge, lies die Marker, löse den Konflikt.

### Aufgabe 2: Merge gegen Rebase

Bringe dieselbe Ausgangslage zweimal zusammen und vergleiche den Verlauf.

### Aufgabe 3: Backport mit `cherry-pick -x`

Übernimm einen Fix auf einen Release-Branch.

### Aufgabe 4: Branch-Aufräumen

Prüfe, welche Branches als gemergt gelten, und erkläre den Squash-Fall.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung03 && cd ~/uebung03
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Konflikt lösen

```bash
cd ~/uebung03 && git init -q k && cd k
printf 'a\nb\nc\n' > t.txt && git add t.txt && git commit -q -m "Start"
git switch -q -c x && sed -i '2s/.*/B-von-x/' t.txt && git commit -q -am "x ändert"
git switch -q main && sed -i '2s/.*/B-von-main/' t.txt && git commit -q -am "main ändert"
git config --global merge.conflictStyle zdiff3
git merge x; echo "rc=$?"
cat t.txt
git status -s
printf 'a\nB-gemeinsam\nc\n' > t.txt
git add t.txt && git commit -q --no-edit
git log --oneline --graph
```
*Erwartet:* `CONFLICT (content): Merge conflict in t.txt`, `rc=1`. Die Datei zeigt die Marker: `<<<<<<< HEAD`, `B-von-main`, `||||||| …` mit dem Ursprung `b`, `=======`, `B-von-x`, `>>>>>>> x`. Die unveränderten Zeilen `a` und `c` stehen außerhalb der Marker. `status -s` zeigt `UU t.txt`. Nach der Lösung zeigt `log --graph` einen Merge-Commit mit zwei Eltern.

*Kontrolle:* Du erklärst den Vorteil von `zdiff3`: Du siehst den gemeinsamen Ursprung (`b`).

### Aufgabe 2: Merge gegen Rebase

```bash
cd ~/uebung03
for v in merge rebase; do
  git init -q $v && cd $v
  echo 1 > a && git add a && git commit -q -m "Basis"
  git switch -q -c feature
  echo f1 > f1 && git add f1 && git commit -q -m "f1"
  echo f2 > f2 && git add f2 && git commit -q -m "f2"
  git switch -q main
  echo m > m && git add m && git commit -q -m "m1"
  git switch -q feature
  if [ $v = merge ]; then git merge -q --no-edit main; else git rebase -q main; fi
  echo "== $v"; git log --oneline --graph
  cd ..
done
```
*Erwartet:* Bei `merge` fünf Commits mit einem Merge-Commit (zwei Eltern, Grafik mit Verzweigung). Bei `rebase` vier Commits in einer Linie: `f2`, `f1`, `m1`, `Basis`; `f1` und `f2` haben dabei neue Hashes.

*Kontrolle:* Du nennst Vor- und Nachteil: Merge erhält die Historie wie sie war, Rebase macht sie linear, schreibt aber Commits um (deshalb nie auf bereits geteilte Zweige).

### Aufgabe 3: Backport mit `cherry-pick -x`

```bash
cd ~/uebung03 && git init -q b && cd b
echo v1 > app.txt && git add app.txt && git commit -q -m "v1"
git branch release/1.0
echo "weiteres Feature" > feat.txt && git add feat.txt && git commit -q -m "Feature"
echo "Fix" > fix.txt && git add fix.txt && git commit -q -m "Fehler beheben"
FIX=$(git rev-parse HEAD)
git switch -q release/1.0
git cherry-pick -x $FIX > /dev/null
git log --oneline
git log -1 --format=%B
ls
```
*Erwartet:* Auf `release/1.0` zwei Commits: `Fehler beheben` und `v1`. Die Nachricht endet mit `(cherry picked from commit …)` und dem Hash des Originals. `ls` zeigt `app.txt` und `fix.txt`, aber **nicht** `feat.txt`.

*Kontrolle:* Du erklärst, wozu `-x` dient: Der Verweis auf das Original macht den Backport nachvollziehbar.

### Aufgabe 4: Branch-Aufräumen

```bash
cd ~/uebung03 && git init -q c && cd c
echo 1 > a && git add a && git commit -q -m "Basis"
git switch -q -c gemergt && echo g > g && git add g && git commit -q -m "g"
git switch -q main && git merge -q --no-edit gemergt
git switch -q -c offen && echo o > o && git add o && git commit -q -m "o"
git switch -q main
git switch -q -c squash && echo s > s && git add s && git commit -q -m "s"
git switch -q main && git merge -q --squash squash > /dev/null && git commit -q -m "Squash-Merge von squash"
echo "--- gemergt:"; git branch --merged main
echo "--- nicht gemergt:"; git branch --no-merged main
git branch -d squash; echo "rc=$?"
```
*Erwartet:* Unter „gemergt“ stehen `gemergt` und `main`, unter „nicht gemergt“ `offen` und `squash`. `git branch -d squash` lehnt mit `error: the branch 'squash' is not fully merged` ab (`rc=1`), obwohl der Inhalt in `main` steckt.

*Kontrolle:* Du erklärst: Ein Squash-Merge erzeugt einen neuen Commit; die Commits des Zweigs sind nicht Teil der Historie von `main`, deshalb gilt der Zweig als nicht gemergt. Erst nach einer Prüfung des Inhalts löschst du ihn mit `-D`.

## Hinweise

- Eine Konfliktlösung ist erst fertig, wenn keine Marker mehr in der Datei stehen und du `git add` und den Commit ausgeführt hast.
- Rebase schreibt Commits um. Wende ihn nur auf Zweige an, die noch niemand sonst benutzt.
- Vor einem Merge mit Konfliktgefahr hilft `git merge --abort` als Rückweg.

## Kontrollfragen

1. Wann ist ein Fast-forward möglich?
2. Was zeigt `|||||||` im Konfliktstil `zdiff3`?
3. Warum ändern sich beim Rebase die Hashes?
4. Warum meldet `git branch -d` bei einem Squash-Zweig einen Fehler?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Die Datei nach der Lösung enthält `a`, `B-gemeinsam`, `c`.

**Aufgabe 2:** Merge: ein Merge-Commit; Rebase: lineare Historie, neue Hashes.

**Aufgabe 3:** `fix.txt` ist auf dem Release-Branch, `feat.txt` nicht.

**Aufgabe 4:** `gemergt` ist löschbar, `offen` nicht, `squash` ist inhaltlich übernommen, aber für Git nicht gemergt.

**Kontrollfragen:** (1) Wenn das Ziel ein direkter Vorfahre der Zweigspitze ist. (2) Den gemeinsamen Ursprung beider Änderungen. (3) Weil sich die Eltern ändern und damit der Inhalt des Commit-Objekts. (4) Weil der Squash-Commit die ursprünglichen Commits nicht enthält.

</details>

## Erweiterungen

- Erzeuge einen Modify/Delete-Konflikt (ein Zweig löscht die Datei, der andere ändert sie) und löse ihn.
- Probiere `git rebase --abort` und `git merge --abort` aus und prüfe jeweils den Zustand.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 03.
- Git-Dokumentation: `git help merge`, `git help rebase`, `git help cherry-pick` auf dem Übungssystem.
