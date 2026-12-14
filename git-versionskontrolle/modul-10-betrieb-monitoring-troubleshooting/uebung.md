# Übung Modul 10: Betrieb, Monitoring und Troubleshooting

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese. `git gc --prune=now` und das Ablaufen lassen des Reflogs löschen Objekte endgültig: nur in den Testrepositories verwenden.

## Lernziele

- Die größten Objekte einer Historie finden und erklären, warum gelöschte Dateien Platz belegen.
- Ein Repository mit `git lfs migrate import` umstellen und den Effekt messen.
- Einen verwaisten Commit nach einem detached HEAD über das Reflog retten.
- Ein Sicherungsskript mit Mirror, Bundle und Prüfung schreiben.

## Voraussetzungen

Git ab 2.32, Git LFS (`git lfs version`), Module 01 bis 09. Skript Modul 10.

## Hintergrund

Ein Repository wächst, weil die **Historie** jede Fassung jeder Datei behält: Eine große Datei zu löschen verkleinert nur den aktuellen Stand, nicht das Repository. **Git LFS** legt große Dateien außerhalb der Git-Objekte ab und speichert im Repository nur kleine Zeiger. Im Betrieb zählen Messen (größte Objekte, Größe des Packs), Wiederherstellen (Reflog) und **Sichern** (Spiegel, Bundle) mit regelmäßigem Prüfen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Pack** | komprimierte Sammlung von Objekten |
| **Git LFS** | Erweiterung für große Dateien mit Zeigern im Repository |
| **Reflog** | lokales Protokoll der Positionen von `HEAD` und Zweigen |
| **Bundle** | einzelne Datei mit Objekten und Referenzen |
| **Mirror** | vollständiger Spiegel inklusive aller Referenzen |

## Material

Übungsordner `~/uebung10`.

## Aufgabe

### Aufgabe 1: Große Objekte finden

Lege eine 2 MB große Datei an, lösche sie wieder und messe, was bleibt.

### Aufgabe 2: Auf LFS umstellen

Stelle dasselbe Repository auf LFS um und vergleiche die Größen.

### Aufgabe 3: Detached HEAD retten

Rette einen Commit, den kein Zweig mehr erreicht.

### Aufgabe 4: Sicherungsskript

Sichere ein Repository als Spiegel und Bundle und prüfe die Wiederherstellung.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Aufgaben liefen mit Git 2.43.0 und Git LFS 3.8.1. Zahlen wie Größen weichen bei dir leicht ab.*

### Vorbereitung

```bash
mkdir -p ~/uebung10 && cd ~/uebung10
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Große Objekte finden

```bash
cd ~/uebung10 && git init -q big && cd big
echo x > a.txt && git add a.txt && git commit -q -m "Start"
head -c 2097152 /dev/urandom > daten.bin && git add daten.bin && git commit -q -m "große Datei"
git rm -q daten.bin && git commit -q -m "große Datei gelöscht"
echo "--- größte Blobs:"
git rev-list --objects --all | git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' | awk '$1=="blob"' | sort -k3 -n -r | head -2 | cut -d' ' -f1,3,4
echo "--- Größe lose:"; git count-objects -vH | grep '^size:'
git gc -q
echo "--- Größe nach gc:"; git count-objects -vH | grep 'size-pack'
```
*Erwartet:* An erster Stelle der Blobs steht `blob 2097152 daten.bin`, obwohl die Datei im aktuellen Stand fehlt. `size:` und `size-pack:` liegen bei rund 2 MiB (der Zufallsinhalt lässt sich nicht komprimieren).

*Kontrolle:* Du erklärst, warum das Löschen das Repository nicht verkleinert: Die Historie enthält die Datei weiter.

### Aufgabe 2: Auf LFS umstellen

```bash
cd ~/uebung10/big
git lfs migrate import --include="*.bin" --everything > /dev/null 2>&1
git reflog expire --expire=now --all && git gc -q --prune=now
echo "--- Größe Git-Objekte:"; git count-objects -vH | grep 'size-pack'
echo "--- LFS-Speicher:"; du -sh .git/lfs | cut -f1
git lfs ls-files --all | cut -d' ' -f2-
```
*Erwartet:* `size-pack` sinkt auf wenige KiB. Die Daten liegen jetzt in `.git/lfs` (rund 2 MiB) und die Liste nennt `daten.bin`. Die Gesamtgröße des lokalen Ordners sinkt also **nicht**; der Gewinn entsteht, wenn der Server die großen Dateien getrennt speichert und Klone sie nur bei Bedarf laden.

*Kontrolle:* Du erklärst den Unterschied zwischen der Größe der Git-Objekte und dem LFS-Speicher. Das Umschreiben der Historie ändert alle Hashes (siehe Modul 08).

### Aufgabe 3: Detached HEAD retten

```bash
cd ~/uebung10 && git init -q dh && cd dh
git commit -q --allow-empty -m "eins"
git commit -q --allow-empty -m "zwei"
git switch -q --detach HEAD~1
git commit -q --allow-empty -m "verwaister Commit"
git switch -q main
echo "--- alle Zweige:"; git log --oneline --all
git branch rettung $(git reflog --format='%h %gs' | awk '/verwaister Commit/{print $1; exit}')
echo "--- nach der Rettung:"; git log --oneline rettung
```
*Erwartet:* Vor der Rettung zeigt `--all` nur `zwei` und `eins`; der verwaiste Commit ist unsichtbar. Danach zeigt `rettung` die Commits `verwaister Commit` und `eins`.

*Kontrolle:* Du erklärst, wie das Reflog den Commit findet und warum er nach einer Weile (nach `gc`) verloren gehen kann.

### Aufgabe 4: Sicherungsskript

```bash
cd ~/uebung10 && git init -q orig && cd orig
for i in 1 2 3; do echo $i > f.txt && git add f.txt && git commit -q -m "Stand $i"; done
git tag -a v1 -m v1 && git branch nebenzweig
cd ~/uebung10 && mkdir backup
cat > sicherung.sh <<'EOF'
#!/bin/bash
set -e
quelle="$1"; ziel="$2"; datum=$(date +%F)
git clone -q --mirror "$quelle" "$ziel/spiegel.git"
git -C "$ziel/spiegel.git" bundle create "$ziel/sicherung-$datum.bundle" --all 2> /dev/null
git -C "$ziel/spiegel.git" bundle verify "$ziel/sicherung-$datum.bundle" > /dev/null 2>&1 && echo "Bundle ok"
git clone -q --mirror "$ziel/sicherung-$datum.bundle" "$ziel/restore.git" 2> /dev/null
diff <(git -C "$quelle" for-each-ref --format='%(refname) %(objectname)' | sort) <(git -C "$ziel/restore.git" for-each-ref --format='%(refname) %(objectname)' | sort) && echo "Referenzen gleich"
EOF
bash sicherung.sh ~/uebung10/orig ~/uebung10/backup
ls backup | sed 's/-[0-9-]*\.bundle/-DATUM.bundle/'
```
*Erwartet:* `Bundle ok` und `Referenzen gleich`. Im Ordner `backup` liegen `restore.git`, `sicherung-DATUM.bundle` und `spiegel.git`.

*Kontrolle:* Du erklärst, warum der Vergleich der Referenzen zählt (er zeigt, dass Zweige und Tags wirklich zurückkommen) und warum eine nie getestete Sicherung keine Sicherung ist.

## Hinweise

- Das Reflog ist lokal und wird irgendwann bereinigt; es ersetzt keine Sicherung.
- `git gc --prune=now` löscht nicht erreichbare Objekte sofort. Nutze es nur in Testrepositories.
- Auf einem Server mit LFS braucht die Umstellung zusätzlich ein Konto und LFS-Speicher; das wurde nicht geprüft.

## Kontrollfragen

1. Nenne drei Ursachen für ein großes oder langsames Repository und je eine Gegenmaßnahme.
2. Warum wird das Repository nach dem Löschen einer großen Datei nicht kleiner?
3. Worin unterscheiden sich Submodul und Subtree?
4. Was bedeuten die Meldungen `could not read Username`, `Authentication failed` und `403`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Der größte Blob ist `daten.bin` mit 2097152 Bytes.

**Aufgabe 2:** `size-pack` sinkt, `.git/lfs` enthält die Daten.

**Aufgabe 3:** `rettung` enthält den verwaisten Commit.

**Aufgabe 4:** `Bundle ok`, `Referenzen gleich`.

**Kontrollfragen:** (1) Große Binärdateien (LFS), lange Historie (flacher oder partieller Klon), viele lose Objekte (`git gc`). (2) Die Historie enthält die Datei weiter; nur Umschreiben (und Bereinigen) entfernt sie. (3) Ein Submodul verweist auf einen Commit eines anderen Repositories, ein Subtree kopiert dessen Inhalt in das eigene. (4) Keine Zugangsdaten verfügbar, Zugangsdaten falsch, Zugriff verweigert (Berechtigung).

</details>

## Erweiterungen

- Erzeuge ein Sicherungsskript, das alte Bundles nach Alter löscht (siehe Modul 12).
- Prüfe mit `git fsck` ein Repository und erkläre die Meldungen.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 10.
- Git-Dokumentation: `git help count-objects`, `git help gc`, `git help bundle`, `git help reflog`; Dokumentation von Git LFS (`git lfs help migrate`) auf dem Übungssystem.
