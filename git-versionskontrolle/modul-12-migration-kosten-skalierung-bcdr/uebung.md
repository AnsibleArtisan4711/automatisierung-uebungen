# Übung Modul 12: Migration, Kosten, Skalierung und BCDR

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese. Die SVN-Aufgabe ist nicht Teil des Tests.

## Lernziele

- Eine Migration nachprüfen: Tags annotieren und Inhalte vergleichen.
- Mehrere Repositories mit erhaltener Historie in ein Monorepo zusammenführen und eines wieder herauslösen.
- Ein Aufbewahrungsskript für Sicherungen (täglich, wöchentlich, monatlich) im Probelauf prüfen.
- Ein Wiederherstellungsprogramm (Drill) mit einer LFS-Datei durchspielen.

## Voraussetzungen

Git ab 2.32 mit `git subtree` (Teil von Git; `git help subtree`), Git LFS, Module 01 bis 11. Skript Modul 12.

## Hintergrund

Eine **Migration** von Subversion nach Git ist mehr als Kopieren: Tags, Zweige, Autoren und Inhalte müssen nachgeprüft werden. **Monorepos** bündeln Repositories; mit `git subtree` bleibt die Historie erhalten. **BCDR** (Geschäftsfortführung und Wiederherstellung) hat messbare Ziele: **RPO** (wie viel Datenverlust ist tragbar) und **RTO** (wie schnell muss es wieder laufen). Eine Sicherung zählt erst, wenn die Wiederherstellung geübt wurde.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **RPO** | maximal tragbarer Datenverlust, gemessen in Zeit |
| **RTO** | maximal tragbare Dauer bis zur Wiederherstellung |
| **`git subtree`** | bindet ein Repository mit Historie als Unterverzeichnis ein |
| **Retention** | Aufbewahrungsregel für Sicherungen |
| **Drill** | geübte Wiederherstellung unter Testbedingungen |

## Material

Übungsordner `~/uebung12`.

## Aufgabe

### Aufgabe 1: Migration nachprüfen

Wandle leichte Tags in annotierte um und vergleiche Inhalte mit der Quelle.

### Aufgabe 2: Monorepo

Führe drei Repositories mit Historie zusammen und löse eines wieder heraus.

### Aufgabe 3: Aufbewahrung

Prüfe im Probelauf, welche Sicherungen bei 14/8/6 behalten werden.

### Aufgabe 4: Wiederherstellungs-Drill

Sichere ein Repository mit LFS-Datei, zerstöre das Original und stelle es wieder her.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Aufgaben 2 bis 4 liefen. Aufgabe 1 (SVN-Migration) wurde **nicht** ausgeführt, weil Subversion im Container fehlt; ausgeführt wurde nur die Umwandlung leichter in annotierte Tags und der Inhaltsvergleich an einem nachgebauten Importergebnis.*

### Vorbereitung

```bash
mkdir -p ~/uebung12 && cd ~/uebung12
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Migration nachprüfen

Der eigentliche Import mit `git svn` wurde **nicht ausgeführt** (Subversion fehlt im Container). Nach der Dokumentation sähe er so aus; die Adresse ist erfunden:

```text
git svn clone --stdlayout --authors-file=autoren.txt https://svn.example.invalid/projekt projekt-git
```

Ausgeführt wird die Nachprüfung an einem nachgebauten Importergebnis, in dem die SVN-Tags als leichte Tags angekommen sind:

```bash
cd ~/uebung12 && mkdir -p alt && echo "Version 1" > alt/datei.txt
git init -q imp && cd imp
cp ../alt/datei.txt . && git add . && git commit -q -m "Import r1"
git tag release-1.0
echo "Version 2" > datei.txt && git commit -q -am "Import r2"
git tag release-1.1
mkdir -p ../export-1.1 && cp datei.txt ../export-1.1/
echo "--- vorher:"; for t in $(git tag); do echo "$t: $(git cat-file -t $t)"; done
for t in $(git tag); do git tag -f -a -m "Import: $t" "$t" "$t^{commit}" > /dev/null; done
echo "--- nachher:"; for t in $(git tag); do echo "$t: $(git cat-file -t $t)"; done
mkdir ../neu-1.1 && git archive release-1.1 | tar -x -C ../neu-1.1
diff -r ../export-1.1 ../neu-1.1 && echo "Inhalt von release-1.1 gleich dem Export"
```
*Erwartet:* Vorher `commit` für beide Tags, nachher `tag`, und die Meldung `Inhalt von release-1.1 gleich dem Export`.

*Kontrolle:* Du nennst weitere Prüfungen einer echten Migration (Zahl der Commits, Autoren, Zweige, große Dateien).

### Aufgabe 2: Monorepo

```bash
cd ~/uebung12
for n in alpha beta gamma; do
  git init -q $n && (cd $n && echo "$n" > datei.txt && git add . && git commit -q -m "$n: Start" && echo mehr >> datei.txt && git commit -q -am "$n: Änderung")
done
git init -q mono && cd mono && git commit -q --allow-empty -m "Monorepo Start"
for n in alpha beta gamma; do git subtree add --prefix=$n ../$n main -m "$n einbinden" > /dev/null 2>&1; done
ls
echo neu >> alpha/datei.txt && git commit -q -am "alpha: weiter im Monorepo"
echo "--- Commits, die alpha/datei.txt direkt ändern:"; git log --oneline -- alpha/datei.txt | cut -d' ' -f2-
echo "--- Herkunft der Zeilen (blame):"; git blame --line-porcelain alpha/datei.txt | grep '^summary'
git subtree split -q --prefix=alpha -b alpha-neu > /dev/null
echo "--- herausgelöst:"; git log --oneline alpha-neu | cut -d' ' -f2-; git ls-tree --name-only alpha-neu
```
*Erwartet:* `ls` zeigt `alpha`, `beta`, `gamma`. `git log -- alpha/datei.txt` nennt nur `alpha: weiter im Monorepo` und `alpha einbinden`, weil der Pfad erst beim Einbinden entstand (`--follow` hilft hier nicht). `blame` ordnet die Zeilen dagegen den Ursprungscommits zu: `summary alpha: Start`, `summary alpha: Änderung`, `summary alpha: weiter im Monorepo`. `git subtree split` erzeugt den Zweig `alpha-neu` mit den drei Commits (`alpha: weiter im Monorepo`, `alpha: Änderung`, `alpha: Start`), und die Datei liegt dort wieder im Wurzelverzeichnis.

*Kontrolle:* Du erklärst, was `git subtree` gegenüber einem einfachen Kopieren erhält (die Historie).

*Hinweis:* Eine nachträgliche Umschreibung der Pfade in den alten Commits (damit sie unter `alpha/` stehen) braucht ein Werkzeug wie `git filter-repo`; das wurde nicht ausgeführt.

### Aufgabe 3: Aufbewahrung

```bash
mkdir -p ~/uebung12/ret && cd ~/uebung12/ret
for i in $(seq 0 399); do touch "sicherung-$(date -d "2026-12-14 - $i days" +%F).bundle"; done
ls | wc -l
cat > ~/uebung12/retention.sh <<'EOF'
#!/bin/bash
# Probelauf: zeigt, welche Sicherungen bei 14 täglichen, 8 wöchentlichen und 6 monatlichen behalten werden.
heute="${HEUTE:-$(date +%F)}"
for f in sicherung-*.bundle; do
  d=${f#sicherung-}; d=${d%.bundle}
  alter=$(( ( $(date -d "$heute" +%s) - $(date -d "$d" +%s) ) / 86400 ))
  tag=$(date -d "$d" +%d); wt=$(date -d "$d" +%u)
  if [ $alter -lt 14 ]; then echo "$f"
  elif [ $wt -eq 7 ] && [ $alter -lt 56 ]; then echo "$f"
  elif [ "$tag" = 01 ] && [ $alter -lt 183 ]; then echo "$f"
  fi
done | sort -u
EOF
HEUTE=2026-12-14 bash ~/uebung12/retention.sh > ../behalten.txt
echo "behalten: $(wc -l < ../behalten.txt), zu löschen: $(( $(ls | wc -l) - $(wc -l < ../behalten.txt) ))"
sed -n '1p;$p' ../behalten.txt
```
*Erwartet:* Zuerst `400`. Dann `behalten:` mit der Zahl aus dem Lauf und `zu löschen:` als Rest. Für `HEUTE=2026-12-14` lautet das Ergebnis `behalten: 24, zu löschen: 376`; die erste Zeile der Liste ist `sicherung-2026-07-01.bundle`, die letzte `sicherung-2026-12-14.bundle`.

Das Skript **löscht nichts**; es listet nur. Echtes Löschen baust du erst nach einem geprüften Probelauf ein.

*Kontrolle:* Du rechnest die Summe nach: 14 tägliche, dazu 6 Sonntage (25.10. bis 29.11.) und 4 Monatsersten (1.7., 1.8., 1.9., 1.10.). Der 1.11. ist zugleich Sonntag und zählt nur einmal; der 1.12. gehört schon zu den täglichen. Das ergibt 24.

### Aufgabe 4: Wiederherstellungs-Drill

```bash
cd ~/uebung12 && git init -q lf && cd lf
git lfs install --local > /dev/null 2>&1
git lfs track "*.bin" > /dev/null
head -c 1048576 /dev/urandom > daten.bin
SUMME=$(sha256sum daten.bin | cut -d' ' -f1)
git add .gitattributes daten.bin && git commit -q -m "mit LFS-Datei" && git tag -a v1 -m v1
cd ~/uebung12 && mkdir -p drill
cat > drill.sh <<'EOF'
#!/bin/bash
set -e
quelle="$1"; ziel="$2"; summe="$3"
git clone -q --mirror "$quelle" "$ziel/spiegel.git"
git -C "$ziel/spiegel.git" lfs fetch --all > /dev/null 2>&1
echo "Sicherung: $(git -C "$ziel/spiegel.git" lfs ls-files --all | wc -l) LFS-Objekt(e)"
mv "$quelle" "$quelle.zerstoert"
git clone -q "$ziel/spiegel.git" "$ziel/wiederhergestellt" 2> /dev/null
cd "$ziel/wiederhergestellt"
git lfs install --local > /dev/null 2>&1
git lfs pull > /dev/null 2>&1
[ "$(sha256sum daten.bin | cut -d' ' -f1)" = "$summe" ] && echo "LFS-Datei unverändert" || echo "LFS-Datei FEHLERHAFT"
git tag | tr '\n' ' '; echo
EOF
bash drill.sh ~/uebung12/lf ~/uebung12/drill "$SUMME"
ls ~/uebung12 | grep zerstoert
```
*Erwartet:* `Sicherung: 1 LFS-Objekt(e)`, `LFS-Datei unverändert` und der Tag `v1`. Das „zerstörte“ Original liegt als `lf.zerstoert` umbenannt daneben (statt es zu löschen).

*Kontrolle:* Du erklärst, was der Drill belegt (Wiederherstellbarkeit, Inhaltsprüfung per Prüfsumme) und was er nicht belegt (Zeit gegen das RTO, Wiederherstellung auf einem echten Server).

## Hinweise

- Die Wiederherstellung ist nur so gut wie der letzte Drill. Plane ihn regelmäßig ein und miss die Zeit gegen das RTO.
- Löschen von Sicherungen erst nach einem Probelauf, der die zu löschenden Dateien nennt.
- Die SVN-Migration, Plattform-Funktionen und echte Server-Sicherungen wurden nicht geprüft.

## Kontrollfragen

1. Nenne fünf Unterschiede zwischen SVN und Git, die bei einer Migration zählen.
2. Warum wählt man ein Pilotprojekt für die Migration?
3. Wie unterscheiden sich Sparse Checkout und Partial Clone?
4. Was sind RPO und RTO, und warum reicht der Klon eines Entwicklers nicht als Sicherung?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Alle Tags sind nachher `tag`; der Inhalt stimmt mit dem Export überein.

**Aufgabe 2:** Die drei Ordner sind im Monorepo, die Historie bleibt erhalten, `alpha-neu` enthält die Datei im Wurzelverzeichnis.

**Aufgabe 3:** Die Zahl der behaltenen Dateien steht in der Ausgabe.

**Aufgabe 4:** LFS-Datei und Tag sind wiederhergestellt.

**Kontrollfragen:** (1) Zum Beispiel zentral gegen verteilt, Zweige als Ordner gegen Zeiger, Revisionsnummern gegen Hashes, Rechte pro Pfad gegen pro Repository, Binärdateien und Tags. (2) Risiko begrenzen, Erfahrung sammeln; ein gutes Pilotprojekt ist klein, aber typisch. (3) Sparse Checkout begrenzt das Arbeitsverzeichnis, Partial Clone begrenzt, was heruntergeladen wird. (4) RPO: tragbarer Datenverlust; RTO: tragbare Ausfallzeit. Ein Klon enthält nicht alles (zum Beispiel keine Server-Einstellungen und möglicherweise nicht alle Zweige).

</details>

## Erweiterungen

- Ändere die Aufbewahrung auf 7/4/12 und rechne die erwartete Zahl vorher nach.
- Messe die Dauer des Drills mit `time` und vergleiche sie mit einem Beispiel-RTO von 30 Minuten.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 12.
- Git-Dokumentation: `git help subtree`, `git help bundle`, `git help clone` auf dem Übungssystem; Dokumentation von Git LFS (`git lfs help fetch`).
