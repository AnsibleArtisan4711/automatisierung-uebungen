# Übung Modul 02: Repositories, Commits und Arbeitsbereiche

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese.

## Lernziele

- Die Zustände einer Datei (neu, vorgemerkt, committet, geändert) mit `git status -s` ablesen.
- Eine versehentlich committete Datei aus der Verfolgung nehmen, ohne sie zu löschen.
- Zwei Änderungen einer Datei mit `git add -p` in getrennten Commits ablegen.
- Umbenennungen mit `git log --follow` verfolgen.

## Voraussetzungen

Git ab 2.32. Modul 01 ist hilfreich. Skript Modul 02.

## Hintergrund

Eine Datei wandert durch drei Bereiche: **Arbeitsverzeichnis**, **Staging Area** und **Repository**. `git add` kopiert den Stand in die Staging Area, `git commit` macht daraus einen Commit. So bestimmst du, was in einen Commit gehört. Die Datei `.gitignore` gilt nur für Dateien, die Git noch nicht verfolgt. Git speichert Umbenennungen nicht, sondern erkennt sie beim Vergleichen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Working Tree** | die Dateien, an denen du arbeitest |
| **Staging Area** | Vormerkliste für den nächsten Commit |
| **Hunk** | zusammenhängender Änderungsblock in einem Diff |
| **`.gitignore`** | Muster für Dateien, die Git nicht neu aufnehmen soll |
| **`--follow`** | verfolgt die Historie einer Datei über Umbenennungen |

## Material

Übungsordner `~/uebung02`, den die Vorbereitung anlegt.

## Aufgabe

### Aufgabe 1: Zustände und Diffs

Lies den Zustand einer Datei mit `status -s` ab und unterscheide die drei Diff-Varianten.

### Aufgabe 2: `.env` aus der Verfolgung nehmen

Committe eine `.env`, trage sie ein und zeige, dass die Regel zunächst nicht wirkt.

### Aufgabe 3: Getrennte Commits mit `add -p`

Ändere zwei weit auseinanderliegende Zeilen und committe sie getrennt.

### Aufgabe 4: Umbenennen

Benenne eine Datei um, ändere sie und verfolge die Historie.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung02 && cd ~/uebung02
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Zustände und Diffs

```bash
cd ~/uebung02 && git init -q z && cd z
echo eins > a.txt
git status -s
git add a.txt
git status -s
git commit -q -m "a anlegen"
echo zwei >> a.txt
git status -s
git diff
git add a.txt
echo "--- staged:"
git diff --staged | tail -2
echo "--- HEAD:"
git diff HEAD | tail -2
```
*Erwartet:* Nacheinander `?? a.txt` (neu), `A  a.txt` (vorgemerkt), ` M a.txt` (geändert, nicht vorgemerkt). `git diff` zeigt `+zwei`. Nach dem zweiten `add` ist `git diff` leer, `git diff --staged` und `git diff HEAD` zeigen beide `+zwei`.

*Kontrolle:* Du nennst, was `git diff`, `--staged` und `HEAD` jeweils vergleichen.

### Aufgabe 2: `.env` aus der Verfolgung nehmen

```bash
cd ~/uebung02 && git init -q e && cd e
echo "KEY=geheim" > .env
git add .env && git commit -q -m "versehentlich committet"
echo ".env" > .gitignore
echo "KEY=neu" > .env
git status -s
git rm --cached -q .env
git add .gitignore
git commit -q -m ".env aus der Verfolgung nehmen"
git status -s
echo "--- verfolgt:"; git ls-files
echo "--- Historie:"; git log --oneline -- .env
```
*Erwartet:* Der erste `status` zeigt ` M .env` (Git verfolgt die Datei weiter, die Regel wirkt nicht) und `?? .gitignore`. Nach dem Commit ist der Status leer, `ls-files` nennt nur `.gitignore`, die Datei selbst liegt weiter im Ordner. `log -- .env` zeigt zwei Commits.

*Kontrolle:* Du erklärst, dass das Geheimnis `KEY=geheim` in der **Historie** bleibt (siehe Modul 08).

### Aufgabe 3: Getrennte Commits mit `add -p`

```bash
cd ~/uebung02 && git init -q p && cd p
seq 1 40 > z.txt && git add z.txt && git commit -q -m "40 Zeilen"
sed -i -e '3s/.*/drei/' -e '38s/.*/achtunddreissig/' z.txt
git diff --stat
printf 'y\nn\n' | git add -p z.txt > /dev/null
git commit -q -m "Zeile 3 ändern"
git add z.txt && git commit -q -m "Zeile 38 ändern"
git log --oneline
git show HEAD~1 | grep '^[+-][^+-]'
git show HEAD | grep '^[+-][^+-]'
```
*Erwartet:* `git diff --stat` meldet 1 Datei, 2 Einfügungen und 2 Löschungen. Die Eingabe `y`, `n` nimmt den ersten Hunk (Zeile 3) in den ersten Commit, den zweiten erst in den nächsten. `git log` zeigt drei Commits. `HEAD~1` ändert `3` zu `drei`, `HEAD` ändert `38` zu `achtunddreissig`.

*Kontrolle:* Du erklärst, warum es zwei Hunks sind (die Änderungen liegen weiter als der Kontext auseinander). Im Alltag antwortest du auf `git add -p` von Hand mit `y`, `n`, `s` oder `q`.

### Aufgabe 4: Umbenennen

```bash
cd ~/uebung02 && git init -q r && cd r
seq 1 20 > alt.txt && git add alt.txt && git commit -q -m "alt.txt anlegen"
git mv alt.txt neu.txt
git commit -q -m "alt.txt in neu.txt umbenennen"
echo 21 >> neu.txt
git commit -q -am "Zeile 21 ergänzen"
echo "--- mit --follow:"; git log --oneline --follow neu.txt
echo "--- ohne:"; git log --oneline neu.txt
git show --stat -M HEAD~1 | tail -2
```
*Erwartet:* Mit `--follow` drei Commits, ohne zwei. `show --stat` nennt `alt.txt => neu.txt | 0` und `0 insertions(+), 0 deletions(-)`: Es wurde nur umbenannt, kein Inhalt geändert.

*Kontrolle:* Du erklärst, warum man Umbenennung und inhaltliche Änderung in getrennte Commits legt: Dann erkennt Git die Umbenennung sicher (der Inhalt ist identisch).

## Hinweise

- `git rm --cached` löscht die Datei nur aus der Verfolgung, nicht vom Datenträger. Ohne `--cached` wäre sie weg.
- `printf 'y\nn\n' | git add -p` ist nur für den Test gedacht; im Alltag antwortest du von Hand.
- Die Hash-Werte weichen bei dir ab; die Zahl der Commits und die Inhalte nicht.

## Kontrollfragen

1. Welche Zustände hat eine Datei, und welcher Befehl wechselt jeweils?
2. Was zeigt `git diff --staged`?
3. Warum wirkt eine `.gitignore`-Regel nicht für schon verfolgte Dateien?
4. Wozu dient `git log --follow`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Die Statuszeichen stehen im Erwartet-Text.

**Aufgabe 2:** `git rm --cached .env`, dann Commit; `.gitignore` enthält `.env`.

**Aufgabe 3:** Zwei Hunks, zwei Commits.

**Aufgabe 4:** `--follow` zeigt drei Commits, ohne zwei.

**Kontrollfragen:** (1) Neu (`add` → vorgemerkt), vorgemerkt (`commit` → committet), committet, geändert. (2) Vorgemerkt gegen letzten Commit. (3) Ignoriert wird nur, was Git noch nicht verfolgt. (4) Es folgt der Datei über Umbenennungen hinweg.

</details>

## Erweiterungen

- Lege eine `.gitignore` mit `*.log` und `build/` an und prüfe mit `git check-ignore -v build/out.o`, welche Regel greift.
- Ändere den letzten Commit mit `git commit --amend` und erkläre, warum sich der Hash ändert.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 02.
- Git-Dokumentation: `git help add`, `git help gitignore`, `git help log` auf dem Übungssystem.
