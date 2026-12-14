# Übung Modul 08: Security, Secrets und Supply Chain

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese. Alle „Geheimnisse“ sind erfunden. Verwende nie echte Zugangsdaten in einer Übung.

## Lernziele

- Einen Pre-commit-Hook gegen Geheimnisse bauen und seine Grenzen zeigen.
- Zeigen, dass ein gelöschtes Geheimnis in der Historie bleibt, und die Bereinigung beschreiben.
- Signierte und unsignierte Commits unterscheiden.
- Ein Prüfskript für Remote-URLs, ungepinnte Aktionen und `SECURITY.md` schreiben.

## Voraussetzungen

Git ab 2.32, GnuPG für Aufgabe 3, Module 01 bis 07. Skript Modul 08.

## Hintergrund

Ein Geheimnis im Repository ist ein Vorfall, sobald es gepusht wurde: Löschen reicht nicht, weil die Historie es behält. Deshalb gilt die Reihenfolge **widerrufen und erneuern, dann Historie bereinigen, dann alle Klone abgleichen**. Clientseitige Hooks sind eine Hilfe, aber keine Durchsetzung. Signaturen belegen die Herkunft, **Pinning** auf Commit-SHAs verhindert, dass eine Abhängigkeit unbemerkt verändert wird.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Pre-commit-Hook** | Skript, das vor dem Commit läuft und ihn abbrechen kann |
| **Secret** | Zugangsdaten, Token oder Schlüssel |
| **`git filter-repo`** | Werkzeug zum Umschreiben der Historie |
| **Pinning** | Abhängigkeit auf einen festen Commit-SHA festlegen |
| **`%G?`** | Signaturstatus in `git log`: `G` gut, `N` keine, `U` gültig aber nicht vertrauenswürdig |

## Material

Übungsordner `~/uebung08`.

## Aufgabe

### Aufgabe 1: Hook gegen Geheimnisse

Baue einen Pre-commit-Hook und umgehe ihn absichtlich.

### Aufgabe 2: Geheimnis in der Historie

Zeige, dass Löschen nicht reicht, und beschreibe die Bereinigung.

### Aufgabe 3: Signaturen prüfen

Signiere einen Commit und lies den Status mit `%G?` ab.

### Aufgabe 4: Prüfskript

Prüfe ein Repository auf drei Sicherheitsregeln.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Aufgaben 1, 3 und 4 liefen. In Aufgabe 2 lief die Prüfung der Historie; das Entfernen mit `git filter-repo` wurde **nicht ausgeführt** (nicht installiert). In Aufgabe 3 lief die GPG-Variante, die SSH-Variante wurde nicht ausgeführt (kein `ssh-keygen`).*

### Vorbereitung

```bash
mkdir -p ~/uebung08 && cd ~/uebung08
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Hook gegen Geheimnisse

```bash
cd ~/uebung08 && git init -q h && cd h
cat > .git/hooks/pre-commit <<'EOF'
#!/bin/bash
muster='(AKIA[0-9A-Z]{16}|password[[:space:]]*=[[:space:]]*[^[:space:]]+|postgres://[^:/[:space:]]+:[^@[:space:]]+@)'
if git diff --cached -U0 | grep -E '^\+' | grep -Eqi "$muster"; then
  echo "Commit abgebrochen: mögliches Geheimnis im Diff." >&2
  exit 1
fi
EOF
chmod +x .git/hooks/pre-commit
echo 'name = test' > ok.txt && git add ok.txt && git commit -q -m "harmlos"; echo "rc=$?"
echo 'url = postgres://admin:geheim@db.example.invalid/x' > cfg.txt && git add cfg.txt
git commit -q -m "mit Geheimnis"; echo "rc=$?"
git commit -q --no-verify -m "Hook umgangen"; echo "rc=$?"
```
*Erwartet:* `rc=0` für den harmlosen Commit. Der zweite Commit bricht mit `Commit abgebrochen: mögliches Geheimnis im Diff.` ab (`rc=1`). Mit `--no-verify` geht er durch (`rc=0`).

*Kontrolle:* Du erklärst, warum ein Hook allein nicht reicht: Er lässt sich umgehen und liegt nicht im Repository. Zusätzlich braucht es eine serverseitige Prüfung und das Widerrufen gefundener Geheimnisse.

### Aufgabe 2: Geheimnis in der Historie

```bash
cd ~/uebung08 && git init -q s && cd s
echo 'token=abc123' > cfg.txt && git add . && git commit -q -m "mit Token"
git rm -q cfg.txt && git commit -q -m "Datei gelöscht"
echo "--- Suche in der Historie:"
git log --oneline -S abc123
echo "--- alter Stand:"
git show HEAD~1:cfg.txt
```
*Erwartet:* `git log -S` findet zwei Commits (Einführung und Löschung des Tokens), und `git show HEAD~1:cfg.txt` zeigt `token=abc123`: Das Geheimnis ist weiter lesbar.

Die Bereinigung mit `git filter-repo` hast du so durchzuführen (**nicht ausgeführt**, das Werkzeug ist im Container nicht installiert; die Syntax ist nach der Dokumentation des Werkzeugs zu prüfen):

```text
# 1. Geheimnis widerrufen und erneuern (zuerst!)
# 2. in einem frischen Klon:
git filter-repo --invert-paths --path cfg.txt
# 3. prüfen:
git log --oneline -S abc123      # darf nichts mehr finden
# 4. neue Historie veröffentlichen und alle Beteiligten neu klonen lassen
```

*Kontrolle:* Du nennst die richtige Reihenfolge und begründest, warum das Widerrufen zuerst kommt (das Geheimnis kann längst kopiert sein).

### Aufgabe 3: Signaturen prüfen

```bash
cd ~/uebung08 && git init -q sg && cd sg
export GNUPGHOME=$(mktemp -d); chmod 700 "$GNUPGHOME"
gpg --batch --pinentry-mode loopback --passphrase '' --quick-gen-key "Test Person <test@example.invalid>" default default never 2> /dev/null
KEY=$(gpg --list-secret-keys --with-colons | awk -F: '/^fpr/{print $10; exit}')
git config user.signingkey "$KEY"
echo 1 > a.txt && git add a.txt && git commit -q -S -m "signiert"
echo 2 > a.txt && git commit -q -a -m "unsigniert"
git log --format='%G? %s'
git verify-commit HEAD~1 2>&1 | grep 'Good signature'
gpg --batch --yes --delete-secret-and-public-key "$KEY" 2> /dev/null
git log --format='%G? %s'
gpgconf --kill gpg-agent
```
*Erwartet:* Zuerst `N unsigniert` und `G signiert`. Nach dem Löschen des Schlüssels meldet die Prüfung für den signierten Commit `E` (Signatur nicht prüfbar, Schlüssel fehlt). `U` entsteht, wenn die Signatur gültig ist, der Schlüssel aber nicht als vertrauenswürdig gilt.

Die SSH-Variante (`gpg.format ssh`, `allowed_signers`) steht in Modul 07 und wurde **nicht ausgeführt**.

*Kontrolle:* Du erklärst den Unterschied zwischen **gültig** (die Signatur passt zu den Daten) und **vertrauenswürdig** (der Schlüssel gehört einer akzeptierten Person).

### Aufgabe 4: Prüfskript

```bash
cd ~/uebung08 && git init -q rp && cd rp
git remote add origin https://user:token@example.invalid/x.git
mkdir -p .github/workflows
cat > .github/workflows/ci.yml <<'EOF'
jobs:
  b:
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@0123456789abcdef0123456789abcdef01234567
EOF
cat > ~/uebung08/pruefe.sh <<'EOF'
#!/bin/bash
fehler=0
if git remote -v | grep -Eq '://[^/@ ]+:[^/@ ]+@'; then echo "FEHLER: Remote-URL mit Zugangsdaten"; fehler=1; fi
if grep -rhE 'uses: *[^ ]+@' .github/workflows 2>/dev/null | grep -Evq '@[0-9a-f]{40}( |$)'; then echo "FEHLER: Aktion nicht auf Commit-SHA festgelegt"; fehler=1; fi
[ -f SECURITY.md ] || { echo "FEHLER: SECURITY.md fehlt"; fehler=1; }
exit $fehler
EOF
bash ~/uebung08/pruefe.sh; echo "rc=$?"
git remote set-url origin https://example.invalid/x.git
sed -i 's#actions/checkout@v4#actions/checkout@aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa#' .github/workflows/ci.yml
echo "# Sicherheit" > SECURITY.md
bash ~/uebung08/pruefe.sh; echo "rc=$?"
```
*Erwartet:* Beim ersten Lauf drei Meldungen (Zugangsdaten in der URL, `checkout@v4` nicht gepinnt, `SECURITY.md` fehlt) und `rc=1`. Nach der Korrektur keine Meldung und `rc=0`.

*Kontrolle:* Du erklärst, warum man Aktionen auf einen Commit-SHA festlegt (ein Tag wie `v4` kann später auf anderen Code zeigen).

## Hinweise

- Die Muster im Hook sind Beispiele; echte Werkzeuge zur Geheimnissuche sind gründlicher. Der Test dieser Übung prüft nur die gezeigten Muster.
- Die Prüfung `grep … '@[0-9a-f]{40}'` kennt nur das gezeigte Schema (`uses: name@sha`); andere Schreibweisen erkennt sie nicht.
- Ein einmal veröffentlichtes Geheimnis gilt als kompromittiert, auch nach der Bereinigung der Historie.

## Kontrollfragen

1. Welche Schichten helfen gegen Secret-Leaks?
2. Warum widerrufst du ein Geheimnis vor dem Umschreiben der Historie?
3. Was bedeuten die Statuszeichen `G`, `N`, `U` und `E` bei `%G?`?
4. Warum schützt `receive.denyDeletes` Release-Tags nicht?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `rc=0`, `rc=1`, `rc=0`.

**Aufgabe 2:** Das Token ist in zwei Commits sichtbar.

**Aufgabe 3:** `N`, `G`, nach dem Löschen des Schlüssels `E`.

**Aufgabe 4:** Drei Meldungen, dann keine.

**Kontrollfragen:** (1) Hooks, serverseitige Prüfung, Suche in der Historie, Widerruf. (2) Weil das Geheimnis schon kopiert sein kann. (3) `G` gültig, `N` ohne Signatur, `U` gültig ohne Vertrauen, `E` nicht prüfbar. (4) Es verbietet das Löschen, nicht das Verschieben (Force-Push auf einen bestehenden Tag); dafür braucht es einen `update`-Hook (Modul 05).

</details>

## Erweiterungen

- Erweitere den Hook um das Muster `AKIA…` und teste mit einem **erfundenen** Schlüssel der Form `AKIA` plus 16 Großbuchstaben.
- Ergänze `pruefe.sh` um eine Prüfung auf eine vorhandene `CODEOWNERS`-Datei.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 08.
- Git-Dokumentation: `git help githooks`, `git help log` (Platzhalter `%G?`); `git filter-repo` laut Dokumentation des Werkzeugs, nicht ausgeführt.
