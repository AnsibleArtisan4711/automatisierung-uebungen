#!/usr/bin/env bash
# Modul 2: Git-Abläufe und Hooks: zentrales (bare) Repository, Arbeitskopie, pre-receive prüft Commit-Meldungen, post-receive löst einen Lauf aus.
. "$(dirname "$0")/../lab.sh"
lab_up
cd "$W"
step "1. Zentrales Repository und Arbeitskopie anlegen"
git init -q --bare zentral.git; git clone -q zentral.git arbeit 2>&1 | grep -v 'empty repository'; cd arbeit
echo "print('hallo')" > app.py; git add app.py; git commit -q -m "ABC-1 Erste Fassung"; git push -q origin main 2>&1; echo "Push ok"
step "2. Hook pre-receive: Meldungen müssen mit einer Ticketnummer (ABC-<Zahl>) beginnen"
cat > "$W/zentral.git/hooks/pre-receive" <<'H'
#!/usr/bin/env bash
while read alt neu ref; do
  [ "$alt" = 0000000000000000000000000000000000000000 ] && continue
  for c in $(git rev-list "$alt..$neu"); do
    m=$(git log -1 --format=%s "$c")
    if ! echo "$m" | grep -Eq '^ABC-[0-9]+ '; then echo "ABGELEHNT: '$m' (Ticketnummer fehlt)" >&2; exit 1; fi
  done
done
H
chmod +x "$W/zentral.git/hooks/pre-receive"
echo "x = 1" >> app.py; git commit -q -am "schnelle Aenderung"
git push origin main 2>&1 | grep -E 'ABGELEHNT|rejected|error' | sed 's/^remote: //'
step "3. Meldung korrigieren (amend) und erneut pushen"
git commit -q --amend -m "ABC-2 Variable x ergaenzt"; git push -q origin main 2>&1; echo "Push ok"
step "4. Hook post-receive: löst nach jedem Push einen Lauf der Pipeline aus"
cat > "$W/zentral.git/hooks/post-receive" <<'H'
#!/usr/bin/env bash
while read alt neu ref; do echo "post-receive: Lauf für $(git rev-parse --short "$neu") auf ${ref#refs/heads/} gestartet" >> /tmp/p65/lauf.log; done
H
chmod +x "$W/zentral.git/hooks/post-receive"
echo "y = 2" >> app.py; git commit -q -am "ABC-3 Variable y"; git push -q origin main 2>&1
cat "$W/lauf.log" | sed 's/[0-9a-f]\{7\}/<hash>/'
step "5. Zweig, Merge und Verlauf"
git checkout -q -b funktion; echo "z = 3" >> app.py; git commit -q -am "ABC-4 Variable z"; git checkout -q main; git merge -q --no-ff funktion -m "ABC-5 Merge funktion"
git log --oneline --graph | sed 's/^\([* |\\/]*\) [0-9a-f]\{7\}/\1 <hash>/'
step "6. Hinweis"
echo "Die Hooks laufen auf dem Server und prüfen alle Pushes; clientseitige Hooks (pre-commit) lassen sich umgehen."
