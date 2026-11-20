#!/usr/bin/env bash
# Modul 3: Local Configuration Manager (LCM) als Modell: RefreshMode, ConfigurationMode, RefreshFrequencyMins. Modell (dscsim.py).
. "$(dirname "$0")/../lab.sh"
lab_up; cd "$P"
step "1. Vorgabewerte des LCM-Modells eines Knotens"
dsc lcm-get web01
step "2. Einstellungen ändern"
dsc lcm-set web01 ConfigurationMode=ApplyAndAutoCorrect RefreshFrequencyMins=15
dsc lcm-get web01
step "3. Ungültige Werte werden abgewiesen"
dsc lcm-set web01 RefreshMode=Fetch
dsc lcm-set web01 ConfigurationMode=Immer
step "4. Was bedeuten die Einstellungen? (nach Microsoft Learn, Suchauszüge gelesen am 20.11.2026, und Fachwissen)"
cat <<'TXT'
RefreshMode (Dokumentation): Disabled, Push oder Pull. Push ist die Vorgabe; die Konfiguration wird mit Start-DscConfiguration
  sofort angewendet. Pull: der Knoten fragt regelmäßig einen Pull-Dienst oder eine SMB-Freigabe ab.
RefreshFrequencyMins (Dokumentation): Intervall der Abfrage und der Prüfung auf Drift; Vorgabe 30; wirkt nur im Pull-Modus.
ConfigurationMode (Fachwissen, nicht in den gelesenen Auszügen): ApplyOnly, ApplyAndMonitor, ApplyAndAutoCorrect.
Der LCM selbst ist in DSC 1.1 ein Teil von Windows PowerShell; Microsoft DSC 3.0 hat keinen LCM (siehe Modul 1).
TXT
step "5. So würde man den LCM in PowerShell einstellen (TEXT, NICHT ausgeführt, Syntax ungeprüft)"
cat <<'PS1'
[DSCLocalConfigurationManager()]
configuration LcmEinstellung {
    Node 'web01' {
        Settings {
            RefreshMode          = 'Pull'
            ConfigurationMode    = 'ApplyAndAutoCorrect'
            RefreshFrequencyMins = 30
        }
    }
}
# Set-DscLocalConfigurationManager -Path .\LcmEinstellung -Verbose
# Get-DscLocalConfigurationManager
PS1
