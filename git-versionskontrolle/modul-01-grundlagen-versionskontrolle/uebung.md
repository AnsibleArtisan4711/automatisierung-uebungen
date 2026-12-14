# Übung Modul 01: Git Grundlagen und Versionskontrollarchitektur

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese.

## Lernziele

- Den Blob-Hash einer Datei nachrechnen lassen und erklären, warum er nur vom Inhalt abhängt.
- Die Objektarten Blob, Tree und Commit mit `git cat-file` zeigen.
- Nachweisen, wo Git den aktuellen Zweig und die Zweigspitze speichert.
- Globale und lokale Konfiguration trennen und Aliase einrichten.

## Voraussetzungen

Git ab Version 2.32 (wegen `GIT_CONFIG_GLOBAL`), ein Linux-Terminal oder die Git Bash unter Windows. Skript Modul 01.

## Hintergrund

Git speichert **Inhalte**, keine Dateinamen: Jede Datei wird zu einem **Blob**, dessen Name ein Hash aus Typ, Länge und Inhalt ist. Ein **Tree** ordnet Namen den Blobs zu, ein **Commit** verweist auf einen Tree und auf seine Eltern. Zweige sind nur Zeiger auf Commits. In dieser Übung schaust du direkt in diese Strukturen und machst sie damit greifbar.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Blob** | gespeicherter Dateiinhalt, ohne Namen |
| **Tree** | Verzeichnis: Namen mit Verweisen auf Blobs und Trees |
| **Commit** | Schnappschuss mit Autor, Zeit, Nachricht und Eltern |
| **HEAD** | Datei, die sagt, welcher Zweig gerade aktiv ist |
| **Ref** | benannter Zeiger auf einen Commit, zum Beispiel `refs/heads/main` |

## Material

Ein leerer Übungsordner `~/uebung01`, den die Vorbereitung anlegt. Keine Dateien nötig.

## Aufgabe

### Aufgabe 1: Objekte ansehen

Lege ein Repository mit einer Datei `a.txt` (Inhalt `hello`) an und zeige Blob, Tree und Commit.

### Aufgabe 2: Gleicher Inhalt, gleicher Blob

Lege eine zweite Datei mit gleichem Inhalt an und zeige, dass beide denselben Blob verwenden.

### Aufgabe 3: HEAD und Zweige

Zeige, wo Git den aktiven Zweig und die Zweigspitze speichert.

### Aufgabe 4: Konfiguration und Aliase

Setze globale Werte, überschreibe einen Wert lokal und lege zwei Aliase an.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Vorbereitung

```bash
mkdir -p ~/uebung01 && cd ~/uebung01
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Objekte ansehen

```bash
cd ~/uebung01
git init -q demo && cd demo
printf 'hello\n' > a.txt
git hash-object a.txt
git add a.txt
git commit -q -m "erste Datei"
git ls-tree HEAD
git cat-file -t HEAD
git cat-file -p HEAD | head -3
```
*Erwartet:* Der Hash ist `ce013625030ba8dba906f756967f9e9ca394464a`, weil Git `blob 6`, ein Nullbyte und `hello` mit Zeilenumbruch hasht. `ls-tree` zeigt `100644 blob ce013625… a.txt`, `cat-file -t` das Wort `commit`, und der Commit beginnt mit einer Zeile `tree …`, dann `author …` und `committer …` (ein Root-Commit hat keine `parent`-Zeile).

*Kontrolle:* Du erklärst, warum der Zeilenumbruch den Hash verändert (`printf 'hello'` ohne `\n` ergibt einen anderen).

### Aufgabe 2: Gleicher Inhalt, gleicher Blob

```bash
cd ~/uebung01/demo
cp a.txt b.txt
git add b.txt
git commit -q -m "Kopie mit anderem Namen"
git ls-tree HEAD
```
*Erwartet:* Zwei Zeilen mit **demselben** Hash `ce013625…`, einmal für `a.txt` und einmal für `b.txt`. Es gibt nur ein Blob-Objekt; der Name steht im Tree.

*Kontrolle:* Du nennst die Folge für den Speicher: Doppelter Inhalt kostet keinen zusätzlichen Platz.

### Aufgabe 3: HEAD und Zweige

```bash
cd ~/uebung01/demo
cat .git/HEAD
cat .git/refs/heads/main
git rev-parse HEAD
git switch -q -c ast
cat .git/HEAD
git switch -q main
```
*Erwartet:* `ref: refs/heads/main`, danach ein 40-stelliger Hash, den auch `git rev-parse HEAD` nennt. Nach dem Wechsel steht in `HEAD` die Zeile `ref: refs/heads/ast`.

*Kontrolle:* Du erklärst, dass ein Zweig nur eine Datei mit einem Hash ist (deshalb ist das Anlegen so billig).

### Aufgabe 4: Konfiguration und Aliase

```bash
cd ~/uebung01/demo
git config --global alias.st "status -sb"
git config --global alias.lg "log --oneline --graph --decorate --all"
git config --global merge.conflictStyle zdiff3
git config user.email lokal@example.invalid
git config --list --show-origin | grep -E 'user.email|alias.st|conflictstyle'
git st
git lg
git log -h | head -3
```
*Erwartet:* `--show-origin` zeigt zwei Zeilen für `user.email`: eine mit der Datei `gitconfig` deiner Übung (`test@example.invalid`) und eine mit `.git/config` (`lokal@example.invalid`); die lokale gewinnt. `git st` zeigt `## main` und leer, `git lg` zwei Commits. `git log -h` gibt die Kurzhilfe aus (Zeile `usage: git log …`).

*Kontrolle:* Du nennst die Rangfolge: lokal vor global vor system.

## Hinweise

- `GIT_CONFIG_GLOBAL` schützt deine echte Konfiguration. Ohne die Variable würde `git config --global` deine `~/.gitconfig` ändern.
- Die Hash-Werte von Commits unterscheiden sich bei dir, weil Zeit und Name einfließen. Nur der Blob-Hash von `hello\n` ist fest.
- `git cat-file -p` ist ein Blick in die Innereien; im Alltag nutzt man `git show` und `git log`.

## Kontrollfragen

1. Warum ändert sich der Blob-Hash, wenn du den Dateinamen änderst, nicht?
2. Auf welche Objekte verweist ein Commit?
3. Wo steht, auf welchem Zweig du bist?
4. Welche Konfigurationsebene gewinnt, wenn ein Wert mehrfach gesetzt ist?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Der Blob-Hash steht oben im Erwartet-Text. `printf 'hello'` ohne Zeilenumbruch ergibt einen anderen Hash, weil der Inhalt ein Byte kürzer ist.

**Aufgabe 2:** Beide Zeilen von `ls-tree` haben denselben Hash.

**Aufgabe 3:** `.git/HEAD` enthält `ref: refs/heads/<zweig>`, die Zweigdatei den Commit-Hash.

**Aufgabe 4:** Zwei Werte für `user.email`, die lokale Datei gewinnt.

**Kontrollfragen:** (1) Der Hash entsteht aus Inhalt, nicht aus dem Namen; der Name steht im Tree. (2) Auf einen Tree und null oder mehr Eltern-Commits. (3) In `.git/HEAD`. (4) Die spezifischere: lokal vor global vor system.

</details>

## Erweiterungen

- Lege eine leere Datei an und zeige, dass ihr Blob-Hash `e69de29bb2d1d6434b8b29ae775ad8c2e48c5391` lautet.
- Zeige mit `git cat-file -p HEAD^{tree}`, den Tree des Commits.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 01.
- Git-Dokumentation: `git help cat-file`, `git help config`, `git help hash-object` auf dem Übungssystem.
