#!/usr/bin/env bash
# Modul 6: Ansible Vault (Geheimnisse verschlüsseln). Das Kennwort der Übung steht in einer Datei im Arbeitsordner.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"; mkdir -p group_vars
echo 'UebungsKennwort-nicht-verwenden' > $W/vault.pass; chmod 600 $W/vault.pass
cat > group_vars/db.yml <<'EOF'
db_benutzer: appuser
db_kennwort: Geheim-123
EOF
step "1. Klartext-Variablendatei verschlüsseln"
cmd ansible-vault encrypt group_vars/db.yml --vault-password-file $W/vault.pass
head -1 group_vars/db.yml
echo "Zeilen der Datei: $(wc -l < group_vars/db.yml); enthält das Kennwort im Klartext: $(grep -c 'Geheim-123' group_vars/db.yml)"
step "2. Ansehen und Playbook-Lauf mit Kennwortdatei"
ansible-vault view group_vars/db.yml --vault-password-file $W/vault.pass
cat > geheim.yml <<'EOF'
---
- hosts: db01
  gather_facts: false
  tasks:
    - name: Zugangsdatei schreiben (Kennwort nicht in der Ausgabe)
      ansible.builtin.copy:
        dest: "{{ ziel_wurzel }}/db01/zugang.cfg"
        content: "user={{ db_benutzer }}\npassword={{ db_kennwort }}\n"
        mode: "0600"
      no_log: true
EOF
ansible-playbook geheim.yml --vault-password-file $W/vault.pass 2>&1 | grep -E '^(TASK|changed)|^db01 +:' | sed -E 's/ \*+$//; s/  +/ /g'
echo "Rechte und Inhalt auf dem Ziel: $(stat -c %a $Z/db01/zugang.cfg)"; cat $Z/db01/zugang.cfg
step "3. Ohne Kennwort und mit falschem Kennwort"
ansible-playbook geheim.yml 2>&1 | grep -E 'ERROR|Attempting' | sed -E 's/^\[ERROR\]: //' | cut -c1-120 | head -2
echo 'falsch' > $W/falsch.pass
ansible-playbook geheim.yml --vault-password-file $W/falsch.pass 2>&1 | grep -E 'ERROR|decrypt' | sed -E 's/^\[ERROR\]: //' | cut -c1-120 | head -2
step "4. Nur einen Wert verschlüsseln (encrypt_string) statt der ganzen Datei"
ansible-vault encrypt_string 'Nur-Dieser-Wert' --name 'api_token' --vault-password-file $W/vault.pass 2>&1 | sed -n '1,2p' | sed -E 's/^( +)[0-9a-f]{20,}/\1<Chiffretext>/'
step "5. Kennwort wechseln (rekey) und Klartext wieder herstellen (decrypt)"
echo 'NeuesKennwort-nur-Uebung' > $W/neu.pass
cmd ansible-vault rekey group_vars/db.yml --vault-password-file $W/vault.pass --new-vault-password-file $W/neu.pass
ansible-vault view group_vars/db.yml --vault-password-file $W/vault.pass 2>&1 | head -1 | cut -c1-80
cmd ansible-vault decrypt group_vars/db.yml --vault-password-file $W/neu.pass
cat group_vars/db.yml
step "6. Kennwortdatei aus der Versionsverwaltung ausschließen"
printf '%s\n' '*.pass' 'vault.pass' > .gitignore; cat .gitignore
