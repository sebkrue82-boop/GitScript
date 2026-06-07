#!/bin/bash
# ==============================================================================
# Script:      git-sh-config-sw.sh
# Memo:        Konfigurations-Umschalter
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Setzt das zentrale Skript-Verzeichnis aus der globalen Git-Konfiguration
CENTRAL_SCRIPT_DIR=$(git config --global export.scriptdir)


# Variablen aus der aktuellen Git-Konfiguration auslesen
V=$(git config --global configversion.active)

if [ "$V" = "PERFORMANCE" ]; then
    powershell -Command "Write-Host 'Aktuell geladen: [' -ForegroundColor White -NoNewline; Write-Host 'PERFORMANCE' -ForegroundColor Green -NoNewline; Write-Host ']' -ForegroundColor White"
else
    powershell -Command "Write-Host 'Aktuell geladen: [' -ForegroundColor White -NoNewline; Write-Host 'STANDARD' -ForegroundColor Yellow -NoNewline; Write-Host ']' -ForegroundColor White"
fi


echo "Wähle eine Option:"
powershell -Command "Write-Host '1) [' -ForegroundColor White -NoNewline; Write-Host 'Standard' -ForegroundColor Yellow -NoNewline; Write-Host ']-Konfiguration laden' -ForegroundColor White"
powershell -Command "Write-Host '2) [' -ForegroundColor White -NoNewline; Write-Host 'Performance' -ForegroundColor Green -NoNewline; Write-Host ']-Konfiguration laden' -ForegroundColor White"
powershell -Command "Write-Host '3) Abbrechen' -ForegroundColor Red"

read -p "Auswahl (1, 2 oder 3): " OPT

if [ "$OPT" = "1" ]; then
    if [ "$V" = "STANDARD" ]; then
        powershell -Command "Write-Host 'STANDARD ist bereits aktiv. Keine Aktion nötig.' -ForegroundColor Yellow"
    else
        # Profile unter Verwendung der zentralen Variable kopieren
        cp ~/.gitconfig "$CENTRAL_SCRIPT_DIR/git-temp/.gitconfig_perf"
        sed -i 's/\r$//; s/$/\r/' "$CENTRAL_SCRIPT_DIR/git-temp/.gitconfig_perf"
        
        cp "$CENTRAL_SCRIPT_DIR/git-temp/.gitconfig_standard" ~/.gitconfig
        sed -i 's/\r$//; s/$/\r/' ~/.gitconfig
        
        # Setzt die globale Brücken-Variable für die neue Konfiguration neu
        git config --global export.scriptdir "$CENTRAL_SCRIPT_DIR"
        powershell -Command "Write-Host '[STANDARD]' -ForegroundColor Yellow -NoNewline; Write-Host ' -> Werte in git-script/git-temp/.gitconfig_perf gesichert & gewechselt' -ForegroundColor White"
    fi
elif [ "$OPT" = "2" ]; then
    if [ "$V" = "PERFORMANCE" ]; then
        powershell -Command "Write-Host 'PERFORMANCE ist bereits active. Keine Aktion nötig.' -ForegroundColor Green"
    else
        # Profile unter Verwendung der zentralen Variable kopieren
        cp ~/.gitconfig "$CENTRAL_SCRIPT_DIR/git-temp/.gitconfig_standard"
        sed -i 's/\r$//; s/$/\r/' "$CENTRAL_SCRIPT_DIR/git-temp/.gitconfig_standard"
        
        cp "$CENTRAL_SCRIPT_DIR/git-temp/.gitconfig_perf" ~/.gitconfig
        sed -i 's/\r$//; s/$/\r/' ~/.gitconfig
        
        # Setzt die globale Brücken-Variable für die neue Konfiguration neu
        git config --global export.scriptdir "$CENTRAL_SCRIPT_DIR"
        powershell -Command "Write-Host '[PERFORMANCE]' -ForegroundColor Green -NoNewline; Write-Host ' -> Werte in git-script/git-temp/.gitconfig_standard gesichert & gewechselt' -ForegroundColor White"
    fi
elif [ "$OPT" = "3" ]; then
    powershell -Command "Write-Host 'Abgebrochen. Nichts verändert.' -ForegroundColor Cyan"
else
    echo "Ungültige Auswahl. Abgebrochen."
fi
