#!/usr/bin/env bash
# Modul 4: Push und Pull (Modell): Pull-Verzeichnis mit Konfiguration und Prüfsumme, Aktualisierung, Fehler. Modell (dscsim.py).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
web01_yaml
step "1. Push: die Konfiguration wird sofort auf den Knoten angewendet"
dsc compile web01.yaml push
dsc set push/web01.json
step "2. Pull: die Konfiguration liegt in einem Verzeichnis (Pull-Server-Modell), der Knoten holt sie ab"
dsc compile web01.yaml pull
mkdir -p "$W/pull-knoten"; cp pull/web01.json pull/web01.json.checksum "$W/pull-knoten/"
rm -rf "$DSC_ROOT"
dsc lcm-set web01 RefreshMode=Pull "PullDir=$W/pull-knoten" ConfigurationMode=ApplyAndAutoCorrect
dsc refresh web01
step "3. Nochmal abfragen: keine neue Konfiguration, kein Drift"
dsc refresh web01
step "4. Der Betreiber ändert die Konfiguration (neue Startseite) und stellt sie bereit"
sed -i 's/Hallo von web01/Hallo, neue Fassung/' web01.yaml
dsc compile web01.yaml pull
cp pull/web01.json pull/web01.json.checksum "$W/pull-knoten/"
dsc refresh web01
cat "$DSC_ROOT/knoten/web01/inetpub/index.html"
step "5. Beschädigte Konfiguration: die Prüfsumme stimmt nicht"
echo ' ' >> "$W/pull-knoten/web01.json"
dsc refresh web01
step "6. Konfiguration fehlt im Pull-Verzeichnis"
rm -f "$W/pull-knoten/web01.json" "$W/pull-knoten/web01.json.checksum"
dsc refresh web01
step "7. Pull im echten DSC 1.1 (Fachwissen, nicht ausgeführt)"
cat <<'TXT'
Als Pull-Quellen nennt die Dokumentation einen HTTP-Dienst (ConfigurationRepositoryWeb) oder eine SMB-Freigabe (ConfigurationRepositoryShare);
Module (ResourceRepository...) und Berichte (ReportServerWeb) haben eigene Einstellungen. Einrichtung des Pull-Servers, Zertifikate und
Registrierungsschlüssel sind hier nicht gezeigt und wurden nicht geprüft.
TXT
