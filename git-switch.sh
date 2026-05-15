#!/bin/bash

# Lädt den zentralen Ordnerpfad aus der globalen git-env.sh Datei
source "$USERPROFILE/git-script/git-env.sh"

# Variablen aus der aktuellen Git-Konfiguration auslesen
V=$(git config --global configversion.active)
F=$(git config --global configversion.filename)

# Aktuellen Status farbig anzeigen
if [ "$V" = "PERFORMANCE" ]; then
    powershell -Command "Write-Host 'Aktuell geladen: [PERFORMANCE] (Datei: git-script/.gitconfig_perf)' -ForegroundColor Green"
else
    powershell -Command "Write-Host 'Aktuell geladen: [STANDARD] (Datei: git-script/.gitconfig_standard)' -ForegroundColor Yellow"
fi

# Menü anzeigen
echo "Wähle eine Option:"
echo "1) Standard-Konfiguration laden"
echo "2) Performance-Konfiguration laden"
echo "3) Abbrechen"

read -p "Auswahl (1, 2 oder 3): " OPT

if [ "$OPT" = "1" ]; then
    if [ "$V" = "STANDARD" ]; then
        powershell -Command "Write-Host 'STANDARD ist bereits aktiv. Keine Aktion nötig.' -ForegroundColor Yellow"
    else
        # Werte sichern, umschalten und Windows-CRLF-Format erzwingen
        cp ~/.gitconfig "$CENTRAL_SCRIPT_DIR/.gitconfig_perf"
        sed -i 's/\r$//; s/$/\r/' "$CENTRAL_SCRIPT_DIR/.gitconfig_perf"
        
        cp "$CENTRAL_SCRIPT_DIR/.gitconfig_standard" ~/.gitconfig
        sed -i 's/\r$//; s/$/\r/' ~/.gitconfig
        
        powershell -Command "Write-Host '-> Werte in git-script/.gitconfig_perf gesichert & gewechselt zu [STANDARD] (Format: CRLF)' -ForegroundColor Yellow"
    fi
elif [ "$OPT" = "2" ]; then
    if [ "$V" = "PERFORMANCE" ]; then
        powershell -Command "Write-Host 'PERFORMANCE ist bereits aktiv. Keine Aktion nötig.' -ForegroundColor Green"
    else
        # Werte sichern, umschalten und Windows-CRLF-Format erzwingen
        cp ~/.gitconfig "$CENTRAL_SCRIPT_DIR/.gitconfig_standard"
        sed -i 's/\r$//; s/$/\r/' "$CENTRAL_SCRIPT_DIR/.gitconfig_standard"
        
        cp "$CENTRAL_SCRIPT_DIR/.gitconfig_perf" ~/.gitconfig
        sed -i 's/\r$//; s/$/\r/' ~/.gitconfig
        
        powershell -Command "Write-Host '-> Werte in git-script/.gitconfig_standard gesichert & gewechselt zu [PERFORMANCE] (Format: CRLF)' -ForegroundColor Green"
    fi
elif [ "$OPT" = "3" ]; then
    powershell -Command "Write-Host 'Abgebrochen. Nichts verändert.' -ForegroundColor Cyan"
else
    echo "Ungültige Auswahl. Abgebrochen."
fi
