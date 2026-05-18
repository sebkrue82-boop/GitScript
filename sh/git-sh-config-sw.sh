#!/bin/bash
# ==============================================================================
# Script:      git-sh-config-sw.sh
# Memo:        Konfigurations-Umschalter
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# Variablen aus der aktuellen Git-Konfiguration auslesen
V=$(git config --global configversion.active)

if [ "$V" = "PERFORMANCE" ]; then
    powershell -Command "Write-Host 'Aktuell geladen: [PERFORMANCE]' -ForegroundColor Green"
else
    powershell -Command "Write-Host 'Aktuell geladen: [STANDARD]' -ForegroundColor Yellow"
fi

echo "Wähle eine Option:"
echo "1) Standard-Konfiguration laden"
echo "2) Performance-Konfiguration laden"
powershell -Command "Write-Host '3) Abbrechen' -ForegroundColor red"

read -p "Auswahl (1, 2 oder 3): " OPT

if [ "$OPT" = "1" ]; then
    if [ "$V" = "STANDARD" ]; then
        powershell -Command "Write-Host 'STANDARD ist bereits aktiv. Keine Aktion nötig.' -ForegroundColor Yellow"
    else
        # Profile unter Verwendung der zentralen Variable kopieren
        cp ~/.gitconfig "$CENTRAL_SCRIPT_DIR/.gitconfig_perf"
        sed -i 's/\r$//; s/$/\r/' "$CENTRAL_SCRIPT_DIR/.gitconfig_perf"
        
        cp "$CENTRAL_SCRIPT_DIR/.gitconfig_standard" ~/.gitconfig
        sed -i 's/\r$//; s/$/\r/' ~/.gitconfig
        
        # Setzt die globale Brücken-Variable für die neue Konfiguration neu
        git config --global export.scriptdir "$CENTRAL_SCRIPT_DIR"
        powershell -Command "Write-Host '-> Werte in git-script/.gitconfig_perf gesichert & gewechselt zu [STANDARD] (Format: CRLF)' -ForegroundColor Yellow"
    fi
elif [ "$OPT" = "2" ]; then
    if [ "$V" = "PERFORMANCE" ]; then
        powershell -Command "Write-Host 'PERFORMANCE ist bereits aktiv. Keine Aktion nötig.' -ForegroundColor Green"
    else
        # Profile unter Verwendung der zentralen Variable kopieren
        cp ~/.gitconfig "$CENTRAL_SCRIPT_DIR/.gitconfig_standard"
        sed -i 's/\r$//; s/$/\r/' "$CENTRAL_SCRIPT_DIR/.gitconfig_standard"
        
        cp "$CENTRAL_SCRIPT_DIR/.gitconfig_perf" ~/.gitconfig
        sed -i 's/\r$//; s/$/\r/' ~/.gitconfig
        
        # Setzt die globale Brücken-Variable für die neue Konfiguration neu
        git config --global export.scriptdir "$CENTRAL_SCRIPT_DIR"
        powershell -Command "Write-Host '-> Werte in git-script/.gitconfig_standard gesichert & gewechselt zu [PERFORMANCE] (Format: CRLF)' -ForegroundColor Green"
    fi
elif [ "$OPT" = "3" ]; then
    powershell -Command "Write-Host 'Abgebrochen. Nichts verändert.' -ForegroundColor Cyan"
else
    echo "Ungültige Auswahl. Abgebrochen."
fi
