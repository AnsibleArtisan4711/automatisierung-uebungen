# Übung Modul 11: Enterprise Git, Plattformen und Governance

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. Die Übungen laufen in leeren Testordnern unter `~/uebungNN` und ändern nur diese. Plattformen und Identitätsdienste werden nicht verwendet; die Aufgaben bilden die Prinzipien mit lokalen Mitteln nach.

## Lernziele

- Push-Optionen in einem serverseitigen Hook auswerten.
- Eine Richtlinienprüfung mit befristeter Ausnahme bauen.
- Benutzerlisten aus Identitätsdienst und Plattform vergleichen.
- Eine gewichtete Entscheidungsmatrix mit Sensitivitätsprüfung aufstellen.

## Voraussetzungen

Git ab 2.32, Python 3 für Aufgabe 4, Module 01 bis 10. Skript Modul 11.

## Hintergrund

In Unternehmen sind Repositories in Ebenen gegliedert (Organisation, Team, Repository). Regeln gelten besser **zentral** als in jedem Repository einzeln. **Governance** heißt: Regeln prüfen, Ausnahmen befristen und Zugänge im Lebenszyklus der Benutzer pflegen (Einstellen, Wechseln, Ausscheiden). Die Auswahl einer Plattform ist eine **Entscheidung** mit Kriterien und Gewichten, deren Ergebnis man auf Stabilität prüft.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Push-Option** | Zusatzangabe `git push -o …`, die der Server auswerten kann |
| **Richtlinie** | prüfbare Regel für Repositories |
| **Ausnahme** | befristete Abweichung von einer Regel |
| **Verwaiste Konten** | Konten auf der Plattform ohne Entsprechung im Identitätsdienst |
| **Sensitivitätsprüfung** | Test, ob sich das Ergebnis bei geänderten Gewichten ändert |

## Material

Übungsordner `~/uebung11`.

## Aufgabe

### Aufgabe 1: Push-Optionen

Werte `-o ticket=…` in einem `post-receive`-Hook aus.

### Aufgabe 2: Richtlinienprüfung mit Ausnahme

Prüfe Regeln und erlaube eine befristete Ausnahme.

### Aufgabe 3: Konten abgleichen

Vergleiche die Benutzerlisten und erzeuge drei Ergebnislisten.

### Aufgabe 4: Entscheidungsmatrix

Bewerte drei erfundene Plattformen und prüfe die Stabilität des Ergebnisses.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Git 2.43.0, Bash 5) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut, Hashes und Zeiten können auf deinem System abweichen. Alle Aufgaben liefen. Plattformen (GitHub, GitLab, Azure DevOps, Jenkins) und Identitätsdienste wurden **nicht** verwendet; die Aufgaben bilden nur die Prinzipien lokal nach.*

### Vorbereitung

```bash
mkdir -p ~/uebung11 && cd ~/uebung11
export GIT_CONFIG_GLOBAL="$PWD/gitconfig"
git config --global user.name "Test Person"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global advice.detachedHead false
```

Mit `GIT_CONFIG_GLOBAL` liegt die „globale“ Konfiguration dieser Übung in einer eigenen Datei; deine echte `~/.gitconfig` bleibt unberührt. Die Variable gilt nur in dieser Shell-Sitzung. Öffnest du ein neues Terminal, setze sie erneut.

### Aufgabe 1: Push-Optionen

```bash
cd ~/uebung11 && git init -q --bare po.git
git -C po.git config receive.advertisePushOptions true
cat > po.git/hooks/post-receive <<'EOF'
#!/bin/bash
n="${GIT_PUSH_OPTION_COUNT:-0}"
for ((i=0; i<n; i++)); do
  opt="GIT_PUSH_OPTION_$i"; opt="${!opt}"
  case "$opt" in
    ticket=*)
      t="${opt#ticket=}"
      if [[ "$t" =~ ^[A-Z]+-[0-9]+$ ]]; then echo "Ticket $t vermerkt."; else echo "Warnung: '$t' ist keine gültige Ticketnummer."; fi ;;
  esac
done
EOF
chmod +x po.git/hooks/post-receive
git clone -q po.git pa 2> /dev/null && cd pa
git commit -q --allow-empty -m "Start"
git push -o ticket=ABC-123 origin main 2>&1 | grep -E 'Ticket|Warnung'
git commit -q --allow-empty -m "weiter"
git push -o ticket=abc origin main 2>&1 | grep -E 'Ticket|Warnung'
```
*Erwartet:* `remote: Ticket ABC-123 vermerkt.` beim ersten Push, `remote: Warnung: 'abc' ist keine gültige Ticketnummer.` beim zweiten. Der Push gelingt in beiden Fällen, weil ein `post-receive`-Hook nur meldet.

*Kontrolle:* Du erklärst, wie du die Ablehnung erreichst: mit einem `pre-receive`-Hook (Modul 09).

### Aufgabe 2: Richtlinienprüfung mit Ausnahme

```bash
cd ~/uebung11 && git init -q pol && cd pol
echo "# Test" > README.md && git add . && git commit -q -m "Start"
cat > ~/uebung11/policy-check.sh <<'EOF'
#!/bin/bash
# Prüft Regeln im aktuellen Repository. HEUTE=JJJJ-MM-TT setzt das Datum (für Tests).
heute="${HEUTE:-$(date +%F)}"
ausnahme() {
  local regel="$1" bis
  bis=$(awk -v r="$regel" '$1==r {sub("bis=","",$2); print $2}' .policy-ausnahmen 2>/dev/null)
  [ -n "$bis" ] && [[ ! "$heute" > "$bis" ]]
}
fehler=0
pruefe() {
  if ! eval "$2"; then
    if ausnahme "$1"; then echo "AUSNAHME: $1 (gültig)"; else echo "VERLETZT: $1"; fehler=1; fi
  else echo "ok: $1"; fi
}
pruefe readme "[ -f README.md ]"
pruefe gitignore "[ -f .gitignore ]"
exit $fehler
EOF
echo "--- ohne Ausnahme:"; bash ~/uebung11/policy-check.sh; echo "rc=$?"
echo "gitignore bis=2026-12-31" > .policy-ausnahmen
echo "--- vor Ablauf (20.12.2026):"; HEUTE=2026-12-20 bash ~/uebung11/policy-check.sh; echo "rc=$?"
echo "--- nach Ablauf (05.01.2027):"; HEUTE=2027-01-05 bash ~/uebung11/policy-check.sh; echo "rc=$?"
```
*Erwartet:* Ohne Ausnahme `ok: readme`, `VERLETZT: gitignore`, `rc=1`. Vor dem Ablauf `AUSNAHME: gitignore (gültig)` und `rc=0`. Nach dem Ablauf wieder `VERLETZT` und `rc=1`.

*Kontrolle:* Du erklärst, warum Ausnahmen ein Ablaufdatum brauchen (sonst werden sie zur Dauerlösung).

### Aufgabe 3: Konten abgleichen

```bash
cd ~/uebung11
printf 'anna\nben\ncem\ndora\n' | sort > idp.txt
printf 'anna\nben\nbot-ci\nerik\n' | sort > plattform.txt
printf 'bot-ci\n' > dienstkonten.txt
comm -13 idp.txt plattform.txt | grep -vxFf dienstkonten.txt > verwaist.txt
comm -23 idp.txt plattform.txt > fehlend.txt
comm -12 idp.txt plattform.txt > beide.txt
for f in verwaist fehlend beide; do echo "$f: $(tr '\n' ' ' < $f.txt)"; done
```
*Erwartet:* `verwaist: erik`, `fehlend: cem dora`, `beide: anna ben`. Das Dienstkonto `bot-ci` steht in keiner Liste, weil es als bekannt gilt.

*Kontrolle:* Du erklärst, was mit jeder Liste zu tun ist (verwaiste Konten sperren, fehlende anlegen, Dienstkonten gesondert verwalten).

### Aufgabe 4: Entscheidungsmatrix

```bash
cd ~/uebung11
cat > matrix.py <<'EOF'
w = {"Preis": 3, "Betrieb": 2, "Sicherheit": 3, "Integration": 2, "Skalierung": 1}
p = {"A": {"Preis": 4, "Betrieb": 3, "Sicherheit": 4, "Integration": 3, "Skalierung": 2},
     "B": {"Preis": 3, "Betrieb": 4, "Sicherheit": 4, "Integration": 4, "Skalierung": 3},
     "C": {"Preis": 5, "Betrieb": 2, "Sicherheit": 3, "Integration": 2, "Skalierung": 4}}
def punkte(g):
    return {n: sum(g[k] * v[k] for k in g) for n, v in p.items()}
print("Basis:", sorted(punkte(w).items(), key=lambda x: -x[1]))
for k in w:
    for d in (-1, 1):
        g = dict(w); g[k] = max(0, g[k] + d)
        sieger = max(punkte(g).items(), key=lambda x: x[1])[0]
        print(f"{k} {d:+d}: Sieger {sieger}")
EOF
python3 matrix.py
```
*Erwartet:* `Basis: [('B', 40), ('A', 38), ('C', 36)]`. Danach zehn Zeilen mit dem Sieger bei jeder Gewichtsänderung um ±1. In diesem Beispiel bleibt `B` bei jeder Änderung Sieger: Das Ergebnis ist stabil. Die Plattformen `A`, `B`, `C` und ihre Bewertungen sind **erfunden**.

*Kontrolle:* Du erklärst, was die Sensitivitätsprüfung zeigt (ob das Ergebnis robust ist) und formulierst in drei Sätzen eine Empfehlung mit Begründung.

## Hinweise

- Die Plattformfunktionen (Rulesets, SSO, SCIM) wurden hier nicht ausprobiert; die Aufgaben bilden nur die Prinzipien nach.
- `post-receive` kann einen Push nicht mehr verhindern, er läuft danach. Für die Ablehnung braucht man `pre-receive` oder `update`.
- Die Beispielbewertungen der Matrix sind erfunden und keine Aussage über echte Produkte.

## Kontrollfragen

1. Wozu dienen SSO, SCIM und Gruppen-Synchronisierung?
2. Was bewirken die drei Enforcement-Stufen eines Rulesets, und wie führst du eine neue Regel sicher ein?
3. Warum ist das Polling bei Jenkins in kurzen Abständen problematisch?
4. Wozu dient eine Sensitivitätsprüfung?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Meldung `Ticket ABC-123 vermerkt.`, dann die Warnung.

**Aufgabe 2:** `VERLETZT` ohne Ausnahme, `AUSNAHME` vor dem Ablauf, `VERLETZT` danach.

**Aufgabe 3:** `erik`; `cem dora`; `anna ben`.

**Aufgabe 4:** `B` mit 40 Punkten vor `A` mit 38 und `C` mit 36.

**Kontrollfragen:** (1) SSO: Anmeldung über einen Identitätsdienst; SCIM: automatisches Anlegen und Entfernen von Konten; Gruppen-Synchronisierung: Zuordnung zu Teams. (2) Üblich sind Aus, Testlauf (nur melden) und Durchsetzen; neue Regeln erst im Testlauf prüfen. (3) Es erzeugt Last und Verzögerung; ein Webhook meldet Ereignisse sofort. (4) Sie zeigt, ob eine kleine Änderung der Gewichte das Ergebnis kippt.

</details>

## Erweiterungen

- Ergänze `policy-check.sh` um die Regel „`LICENSE` vorhanden“.
- Erweitere `matrix.py` so, dass es die Gewichte um ±2 verändert und meldet, ab wann sich der Sieger ändert.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 11.
- Git-Dokumentation: `git help githooks` (Push-Optionen), `git help push`; die Plattform-Themen stammen aus dem Skript und wurden nicht ausprobiert.
