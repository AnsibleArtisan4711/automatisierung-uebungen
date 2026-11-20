#!/usr/bin/env bash
# Modul 7 (Priorität 2): Windows-Hosts per WinRM. Es gibt hier KEIN Windows: geprüft werden nur Inventar, Syntax, Modul-Dokumentation
# und das Fehlerbild bei nicht erreichbarem Ziel. Die WinRM-Einrichtung auf Windows ist Text und nicht ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"; mkdir -p group_vars
step "1. Windows-Gruppe im Inventar: Verbindungsart winrm statt ssh"
cat >> inventar.ini <<'EOF'

[windows]
win01 ansible_host=127.0.0.1
EOF
cat > group_vars/windows.yml <<'EOF'
ansible_connection: winrm
ansible_port: 5986
ansible_winrm_scheme: https
ansible_winrm_transport: ntlm
ansible_winrm_server_cert_validation: ignore   # nur im Labor mit selbstsigniertem Zertifikat
ansible_user: Administrator
ansible_password: "{{ vault_win_kennwort }}"
ansible_winrm_operation_timeout_sec: 5
ansible_winrm_read_timeout_sec: 8
EOF
cat group_vars/windows.yml
ansible-inventory --host win01 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print({k:d[k] for k in sorted(d) if k!='ansible_password'})"
step "2. Das Python-Paket pywinrm und die Windows-Sammlungen sind vorhanden (ansible.windows)"
python3 -c "import winrm; print('pywinrm importierbar')"
ansible-galaxy collection list 2>/dev/null | grep -E '^ansible.windows ' | awk '{print $1, "(Version vorhanden)"}'
step "3. Modul-Dokumentation lesen (offline): Parameter von ansible.windows.win_feature"
ansible-doc -t module ansible.windows.win_feature --json 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); o=list(d.values())[0]['doc']['options']; print('Parameter:', ', '.join(sorted(o)))"
step "4. Playbook für Windows-Server: Syntaxprüfung (ohne Verbindung)"
cat > win.yml <<'EOF'
---
- name: Windows-Server grundlegend einrichten
  hosts: windows
  gather_facts: false
  tasks:
    - name: Erreichbarkeit prüfen
      ansible.windows.win_ping:

    - name: Rolle installieren
      ansible.windows.win_feature:
        name: Web-Server
        state: present
        include_management_tools: true
      register: rolle

    - name: Neu starten, wenn nötig
      ansible.windows.win_reboot:
      when: rolle.reboot_required | default(false)

    - name: Verzeichnis anlegen
      ansible.windows.win_file:
        path: C:\Daten\Web
        state: directory

    - name: Dienst starten
      ansible.windows.win_service:
        name: W3SVC
        state: started
        start_mode: auto
EOF
cmd ansible-playbook win.yml --syntax-check
ansible-playbook win.yml --list-tasks 2>&1 | grep -E '^ +[A-Z]' | sed -E 's/^ +/  /; s/\tTAGS: \[\]//'
step "5. Fehlerbild: Ziel nicht erreichbar (kein WinRM-Dienst auf dem Port)"
ansible win01 -m ansible.windows.win_ping -e vault_win_kennwort=nur-uebung 2>&1 | grep -E 'UNREACHABLE' | sed -E 's/(win01 \| UNREACHABLE!).*/\1/'
ansible win01 -m ansible.windows.win_ping -e vault_win_kennwort=nur-uebung 2>&1 | grep -oE 'ntlm: HTTPSConnectionPool|Connection refused' | sort -u | sed 's/^/Hinweis im Fehlertext: /'
ansible win01 -m ansible.windows.win_ping -e vault_win_kennwort=nur-uebung >/dev/null 2>&1; echo "Rückgabecode: $?"
