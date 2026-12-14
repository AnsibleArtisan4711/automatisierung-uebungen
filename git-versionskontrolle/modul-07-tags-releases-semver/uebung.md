# Übung Modul 07: Tags, Releases und Semantic Versioning

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese.

## Lernziele

- Leichte und annotierte Tags unterscheiden und Versionstags richtig sortieren.
- Aus Conventional Commits einen Changelog-Abschnitt erzeugen.
- Einen Tag signieren, prüfen und ein Gate-Skript darauf aufbauen.
- Reproduzierbare Archive aus einem Tag erzeugen und eine Version aus Git ableiten.

## Voraussetzungen

Git ab 2.34 (für SSH-Signaturen), GnuPG (`gpg`) für die ausgeführte Variante. Module 01 bis 06. Skript Modul 07.

## Hintergrund

Ein **Tag** gibt einem Commit einen dauerhaften Namen. Ein **annotierter** Tag ist ein eigenes Objekt mit Autor, Datum und Nachricht und kann signiert werden; ein **leichter** Tag ist nur ein Zeiger. **Semantic Versioning** (`MAJOR.MINOR.PATCH`) macht die Art einer Änderung an der Nummer sichtbar. Aus einem Tag lässt sich ein Archiv erzeugen, das sich prüfen lässt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Annotierter Tag** | Tag als eigenes Objekt mit Nachricht |
| **SemVer** | Versionsschema `MAJOR.MINOR.PATCH` |
| **Pre-Release** | Vorabversion wie `1.0.0-rc.1` |
| **Signierter Tag** | Tag mit digitaler Signatur |
| **`git describe`** | nennt den nächsten Tag und den Abstand dazu |

## Material

Übungsordner `~/uebung07`.

## Aufgabe

### Aufgabe 1: Tags und Sortierung

Lege leichte und annotierte Tags an und sortiere Versionen richtig.

### Aufgabe 2: Changelog aus Commits

Schreibe ein Skript, das aus den Commits zwischen zwei Tags einen Changelog erzeugt.

### Aufgabe 3: Signierter Tag und Gate

Signiere einen Tag und lehne unsignierte ab.

### Aufgabe 4: Archiv und Version

Erzeuge zweimal dasselbe Archiv, lies den Commit aus und leite die Version ab.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Aufgaben 1, 2 und 4 liefen. In Aufgabe 3 lief die GPG-Variante; die SSH-Variante wurde **nicht ausgeführt**, weil im Container `ssh-keygen` fehlt.*

### Vorbereitung

```bash
mkdir -p ~/uebung07 && cd ~/uebung07
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Tags und Sortierung

```bash
cd ~/uebung07 && git init -q t && cd t
git commit -q --allow-empty -m "Start"
git tag leicht
git tag -a v1.0.0 -m "Release 1.0.0"
git commit -q --allow-empty -m "weiter"
git tag -a v1.0.0-rc.1 -m "Release Candidate"
git tag -a v1.1.0 -m "Release 1.1.0"
echo "leicht: $(git cat-file -t leicht), v1.0.0: $(git cat-file -t v1.0.0)"
echo "--- Standard:"; git tag --sort=version:refname
echo "--- mit versionsort.suffix:"; git -c versionsort.suffix=-rc tag --sort=version:refname
```
*Erwartet:* `leicht: commit, v1.0.0: tag`. Ohne Einstellung sortiert `v1.0.0-rc.1` **hinter** `v1.0.0`; mit `versionsort.suffix=-rc` davor.

*Kontrolle:* Du erklärst, warum Releases annotierte Tags brauchen (Autor, Datum, Nachricht, Signatur) und wie man die Sortierung der Vorabversionen behebt.

### Aufgabe 2: Changelog aus Commits

```bash
cd ~/uebung07 && git init -q cl && cd cl
git commit -q --allow-empty -m "chore: Start" && git tag v0.1.0
git commit -q --allow-empty -m "feat: Login hinzufügen"
git commit -q --allow-empty -m "fix: Absturz beim Start beheben"
git commit -q --allow-empty -m "docs: README ergänzen"
git commit -q --allow-empty -m "feat: Export als CSV"
git tag v0.2.0
cat > ~/uebung07/changelog.sh <<'EOF'
#!/bin/bash
# Nutzung: changelog.sh <von-tag> <bis-tag>
von="$1"; bis="$2"
echo "## $bis"
echo
echo "### Added"
git log --format=%s "$von..$bis" | sed -n 's/^feat: /- /p'
echo
echo "### Fixed"
git log --format=%s "$von..$bis" | sed -n 's/^fix: /- /p'
EOF
chmod +x ~/uebung07/changelog.sh
~/uebung07/changelog.sh v0.1.0 v0.2.0
```
*Erwartet:* Ein Abschnitt `## v0.2.0` mit `### Added` (`- Export als CSV`, `- Login hinzufügen`) und `### Fixed` (`- Absturz beim Start beheben`). Der `docs:`-Commit erscheint nicht.

*Kontrolle:* Du nennst, was das Skript nicht kann (zum Beispiel `feat!:` für Brüche oder Bereiche wie `feat(ui):`).

### Aufgabe 3: Signierter Tag und Gate

Die ausgeführte Variante nutzt GnuPG mit einem Wegwerfschlüssel in einem eigenen Ordner:

```bash
cd ~/uebung07 && git init -q sg && cd sg
export GNUPGHOME=$(mktemp -d); chmod 700 "$GNUPGHOME"
gpg --batch --pinentry-mode loopback --passphrase '' --quick-gen-key "Test Person <test@example.invalid>" default default never 2> /dev/null
KEY=$(gpg --list-secret-keys --with-colons | awk -F: '/^fpr/{print $10; exit}')
git config user.signingkey "$KEY"
git commit -q --allow-empty -m "Start"
git tag -s -m "signiert" v1.0.0
git tag -a -m "unsigniert" v1.0.1
cat > ~/uebung07/gate.sh <<'EOF'
#!/bin/bash
if git tag -v "$1" > /dev/null 2>&1; then echo "$1: signiert, akzeptiert"; else echo "$1: NICHT akzeptiert"; exit 1; fi
EOF
bash ~/uebung07/gate.sh v1.0.0
bash ~/uebung07/gate.sh v1.0.1
git tag -v v1.0.0 2>&1 | grep 'Good signature'
gpgconf --kill gpg-agent
```
*Erwartet:* `v1.0.0: signiert, akzeptiert`, `v1.0.1: NICHT akzeptiert` und die Zeile `gpg: Good signature from "Test Person <test@example.invalid>"`.

Die SSH-Variante (Git ab 2.34) sieht nach der Git-Dokumentation so aus. **Nicht ausgeführt**, weil im Container `ssh-keygen` fehlt:

```text
ssh-keygen -t ed25519 -N '' -f ~/uebung07/testschluessel -C test@example.invalid
git config gpg.format ssh
git config user.signingkey ~/uebung07/testschluessel.pub
echo "test@example.invalid $(cat ~/uebung07/testschluessel.pub)" > ~/uebung07/allowed_signers
git config gpg.ssh.allowedSignersFile ~/uebung07/allowed_signers
git tag -s -m "signiert" v1.0.0
git tag -v v1.0.0
```

*Kontrolle:* Du erklärst, warum das Gate unsignierte Tags ablehnt, und nennst den Unterschied zwischen einer **gültigen** und einer **vertrauenswürdigen** Signatur.

### Aufgabe 4: Archiv und Version

```bash
cd ~/uebung07 && git init -q ar && cd ar
echo v1 > app.txt && git add app.txt && git commit -q -m "Release"
git tag -a v1.0.0 -m "Release 1.0.0"
git archive --format=tar --prefix=app-1.0.0/ v1.0.0 > ../a1.tar
sleep 1
git archive --format=tar --prefix=app-1.0.0/ v1.0.0 > ../a2.tar
echo "verschiedene Prüfsummen: $(sha256sum ../a1.tar ../a2.tar | awk '{print $1}' | sort -u | wc -l)"
git get-tar-commit-id < ../a1.tar
git rev-parse 'v1.0.0^{commit}'
cat > ../version.sh <<'EOF'
#!/bin/bash
if v=$(git describe --tags --exact-match 2>/dev/null); then echo "${v#v}"; else echo "dev-$(git rev-parse --short HEAD)"; fi
EOF
chmod +x ../version.sh
echo "auf dem Tag: $(../version.sh)"
echo x >> app.txt && git commit -q -am "weiter"
echo "danach: $(../version.sh)"
git clone -q --depth 1 "file://$PWD" flach
cd flach
echo "flacher Klon, Tags: $(git tag | wc -l)"
git fetch -q --unshallow --tags
echo "nach unshallow, Tags: $(git tag | wc -l)"
```
*Erwartet:* `verschiedene Prüfsummen: 1` (beide Archive sind gleich, weil `git archive` die Zeit des Commits verwendet). `get-tar-commit-id` und `rev-parse` nennen denselben Hash. `version.sh` meldet `1.0.0` auf dem Tag, danach `dev-` und einen kurzen Hash. Im flachen Klon sind **0** Tags sichtbar, nach `fetch --unshallow --tags` **1**.

*Kontrolle:* Du erklärst, warum eine Pipeline mit flachem Klon die Version falsch ermitteln kann.

## Hinweise

- Der GPG-Schlüssel dieser Übung liegt in einem Wegwerf-Ordner (`GNUPGHOME`) und berührt deinen echten Schlüsselbund nicht.
- Verschobene Tags sind Gift für Reproduzierbarkeit: Veröffentlichte Tags nie ändern, sondern eine neue Version erzeugen.
- Die Prüfsummen des Archivs sind nur gleich, solange Git-Version und Archivoptionen gleich bleiben.

## Kontrollfragen

1. Worin unterscheiden sich leichte und annotierte Tags?
2. Wie ändert sich die Nummer 2.3.1 bei Fehlerfix, neuer abwärtskompatibler Funktion und entfernter öffentlicher Funktion?
3. Warum liefert `git tag --contains` nach einem Cherry-Pick keinen Release-Tag?
4. Warum ist ein flacher Klon für `git describe` problematisch?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Leicht: `commit`, annotiert: `tag`; mit `versionsort.suffix=-rc` kommt der Release-Candidate vor dem Release.

**Aufgabe 2:** Der Changelog enthält Added und Fixed, aber keinen `docs:`-Eintrag.

**Aufgabe 3:** Das Gate akzeptiert nur `v1.0.0`.

**Aufgabe 4:** Beide Archive sind gleich; im flachen Klon fehlt der Tag.

**Kontrollfragen:** (1) Annotiert: eigenes Objekt mit Nachricht und Signaturmöglichkeit; leicht: nur Zeiger. (2) 2.3.2, 2.4.0, 3.0.0. (3) Der Cherry-Pick hat einen neuen Hash; der Tag enthält den Original-Commit nicht. Dokumentiere den Backport mit `-x`. (4) Weil Tags und Vorgänger-Commits fehlen können.

</details>

## Erweiterungen

- Erweitere `changelog.sh` um `feat!:` als Abschnitt „Breaking“.
- Zeige mit `git tag --contains` und `git branch --contains`, in welchen Releases ein Fix steckt.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 07.
- Git-Dokumentation: `git help tag`, `git help archive`, `git help describe`; Semantic Versioning 2.0.0 (semver.org), nicht gelesen, Schema aus dem Skript.
