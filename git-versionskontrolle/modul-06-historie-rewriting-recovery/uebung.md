# Übung Modul 06: Historie, Rewriting und Recovery

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese. Reset, Rebase und Löschen von Zweigen vernichten Arbeit: nur in den Testrepositories ausführen.

## Lernziele

- Mit `git bisect run` einen fehlerhaften Commit automatisch finden.
- Eine Commit-Serie mit interaktivem Rebase aufräumen.
- Verlorene Commits und gelöschte Zweige über das Reflog zurückholen.
- Einen Merge mit `git revert -m 1` zurücknehmen und die Folge erklären.

## Voraussetzungen

Git ab 2.32, Module 01 bis 05. Skript Modul 06.

## Hintergrund

Git vergisst fast nichts: Auch nach einem harten Reset oder dem Löschen eines Zweigs bleiben die Commits eine Zeit lang erhalten, und das **Reflog** merkt sich, wohin `HEAD` gezeigt hat. `bisect` findet durch binäre Suche den Commit, der einen Fehler einführt. Ein **interaktiver Rebase** ändert die Serie (löschen, zusammenfassen, umbenennen). `revert` nimmt Änderungen durch einen **neuen** Commit zurück und ändert nichts an der Historie.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Reflog** | lokales Protokoll der Positionen von `HEAD` und Zweigen |
| **bisect** | binäre Suche nach dem ersten fehlerhaften Commit |
| **fixup** | Commit in den vorherigen einarbeiten, ohne neue Nachricht |
| **`revert -m 1`** | nimmt einen Merge-Commit zurück, Elternteil 1 bleibt die Hauptlinie |
| **`reset --hard`** | setzt Zweig, Index und Arbeitsverzeichnis zurück |

## Material

Übungsordner `~/uebung06`.

## Aufgabe

### Aufgabe 1: Fehler finden mit bisect

Finde in zwölf Commits den, der eine Rechnung kaputt macht.

### Aufgabe 2: Serie aufräumen

Entferne einen WIP-Commit, arbeite einen Folge-Commit ein und ändere eine Nachricht.

### Aufgabe 3: Rettung mit dem Reflog

Hole nach Reset und Löschen beides zurück.

### Aufgabe 4: Merge zurücknehmen

Nimm einen Merge zurück, versuche erneut zu mergen und erkläre das Ergebnis.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung06 && cd ~/uebung06
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Fehler finden mit bisect

```bash
cd ~/uebung06 && git init -q bi && cd bi
for i in $(seq 1 12); do
  if [ $i -ge 8 ]; then echo 'echo $((2 + 2 + 1))' > rechne.sh; else echo 'echo $((2 + 2))' > rechne.sh; fi
  echo $i > n.txt
  git add . && git commit -q -m "Commit $i"
done
cat > ~/uebung06/test.sh <<'EOF'
#!/bin/bash
echo lauf >> ~/uebung06/laeufe.txt
[ "$(bash rechne.sh)" = "4" ]
EOF
git bisect start HEAD HEAD~11 > /dev/null
git bisect run bash ~/uebung06/test.sh | grep 'first bad commit'
git show -s --format=%s refs/bisect/bad
echo "Testläufe: $(wc -l < ~/uebung06/laeufe.txt)"
git bisect reset > /dev/null 2>&1
git log -1 --format=%s
```
*Erwartet:* `… is the first bad commit`, danach die Nachricht `Commit 8`. Die Zahl der Testläufe liegt bei höchstens vier (binäre Suche über zwölf Commits). Nach `bisect reset` steht wieder `Commit 12` oben.

*Kontrolle:* Du erklärst, warum der Rückgabewert des Skripts entscheidet: 0 gut, 1 schlecht, 125 überspringen.

### Aufgabe 2: Serie aufräumen

```bash
cd ~/uebung06 && git init -q ri && cd ri
echo a > a.txt && git add a.txt && git commit -q -m "a anlegen"
echo wip > wip.txt && git add wip.txt && git commit -q -m "WIP"
echo b > b.txt && git add b.txt && git commit -q -m "b anlgen"
echo b2 >> b.txt && git commit -q -a -m "b ergänzen"
echo "--- vorher:"; git log --oneline
GIT_SEQUENCE_EDITOR="sed -i -e 's/^pick \(.*\) WIP$/drop \1 WIP/' -e 's/^pick \(.*\) b ergänzen$/fixup \1 b ergänzen/' -e 's/^pick \(.*\) b anlgen$/reword \1 b anlgen/'" \
GIT_EDITOR="sed -i '1s/.*/b anlegen/'" git rebase -q -i --root > /dev/null 2>&1
echo "--- nachher:"; git log --oneline
ls; cat b.txt
```
*Erwartet:* Vorher vier Commits, nachher zwei: `b anlegen` (korrigierte Nachricht) und `a anlegen`. `wip.txt` ist weg, `b.txt` enthält `b` und `b2`.

*Kontrolle:* Du erklärst, dass sich die Hashes ändern und deshalb nur ungeteilte Historie umgeschrieben wird.

### Aufgabe 3: Rettung mit dem Reflog

```bash
cd ~/uebung06 && git init -q rl && cd rl
for i in 1 2 3; do echo $i > f.txt && git add f.txt && git commit -q -m "Stand $i"; done
git switch -q -c wichtig && echo w > w.txt && git add w.txt && git commit -q -m "wichtige Arbeit"
git switch -q main
git branch -q -D wichtig
git reset -q --hard HEAD~2
echo "--- nach dem Unfall:"; git log --oneline; git branch
git branch rettung $(git reflog --format='%h %gs' | awk '/wichtige Arbeit/{print $1; exit}')
git reset -q --hard 'HEAD@{1}'
echo "--- nach der Rettung:"; git log --oneline; git log --oneline rettung | head -1
```
*Erwartet:* Nach dem Unfall hat `main` nur noch `Stand 1`, der Zweig `wichtig` ist weg. Nach der Rettung hat `main` wieder drei Commits, und der Zweig `rettung` zeigt auf `wichtige Arbeit`.

*Kontrolle:* Du nennst die benutzten Reflog-Einträge: den Commit `wichtige Arbeit` und die Position vor dem Reset.

### Aufgabe 4: Merge zurücknehmen

```bash
cd ~/uebung06 && git init -q rv && cd rv
echo 1 > a.txt && git add a.txt && git commit -q -m "Basis"
git switch -q -c feature && echo f > f.txt && git add f.txt && git commit -q -m "Feature"
git switch -q main && echo 2 > b.txt && git add b.txt && git commit -q -m "main geht weiter"
git merge -q --no-ff --no-edit feature
git revert -m 1 --no-edit HEAD > /dev/null
echo "--- nach Revert:"; ls
git merge feature
echo "--- Revert des Reverts:"
git revert --no-edit HEAD > /dev/null && ls
```
*Erwartet:* Nach dem Revert fehlt `f.txt` (es bleiben `a.txt` und `b.txt`). Der erneute Merge meldet `Already up to date.`, weil die Commits des Zweigs bereits Teil der Historie sind. Erst der Revert des Reverts bringt `f.txt` zurück.

*Kontrolle:* Du erklärst, warum der Merge nichts tut: Git sieht die Commits als schon gemergt an, nur ihre Wirkung wurde zurückgenommen.

## Hinweise

- `git reset --hard` löscht nicht committete Änderungen unwiderruflich; Commits lassen sich über das Reflog zurückholen, nicht committete Dateien nicht.
- Das Reflog ist **lokal** und läuft nach einer Weile ab (Standard: einige Wochen); es schützt nicht vor einem verlorenen Klon.
- Die Hashes und die Zahl der Testläufe bei bisect können bei dir leicht abweichen.

## Kontrollfragen

1. Was bedeutet der Rückgabewert 125 bei `git bisect run`?
2. Was unterscheidet `--soft`, `--mixed` und `--hard`?
3. Wie findest du nach einem Reset den früheren Stand?
4. Warum meldet ein erneuter Merge nach `revert -m 1` nichts?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Der erste schlechte Commit ist `Commit 8`.

**Aufgabe 2:** Zwei Commits, `wip.txt` ist weg.

**Aufgabe 3:** `main` und `rettung` sind wiederhergestellt.

**Aufgabe 4:** `f.txt` fehlt nach dem Revert und kommt durch den Revert des Reverts zurück.

**Kontrollfragen:** (1) „Nicht testbar, überspringen“. (2) `--soft` bewegt nur den Zweig, `--mixed` auch den Index, `--hard` zusätzlich das Arbeitsverzeichnis. (3) Mit `git reflog` und `git reset --hard HEAD@{n}`. (4) Die Commits sind schon Teil der Historie; nur ihre Wirkung wurde zurückgenommen.

</details>

## Erweiterungen

- Lege mit `git stash` Änderungen ab, lösche den Stash mit `git stash drop` und hole ihn über `git fsck --no-reflogs --unreachable` zurück.
- Füge eine `.git-blame-ignore-revs` hinzu und nutze `git blame --ignore-revs-file`.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 06.
- Git-Dokumentation: `git help bisect`, `git help rebase`, `git help reflog`, `git help revert` auf dem Übungssystem.
