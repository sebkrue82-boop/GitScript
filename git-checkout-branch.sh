#!/bin/bash
# ==============================================================================
# Script:      git-checkout-branch.sh
# Memo:        Interaktives Checkout-Menü
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================

# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# Alle lokalen Branches in ein Array einlesen
mapfile -t BRANCHES < <(git branch --format='%(refname:short)')
TOTAL_BRANCHES=${#BRANCHES[@]}

if [ $TOTAL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine Branches zum Wechseln gefunden.' -ForegroundColor Red"
    exit 1
fi

echo "Zu welchem Branch möchten Sie wechseln (Checkout)?"
for i in "${!BRANCHES[@]}"; do
    BR_NAME="${BRANCHES[$i]}"
    # Aktuellen Branch einheitlich in Magenta anzeigen
    if [ "$BR_NAME" = "$(git branch --show-current)" ]; then
        powershell -Command "Write-Host \"$((i+1))) $BR_NAME (aktueller Branch)\" -ForegroundColor Magenta"
    else
        echo "$((i+1))) $BR_NAME"
    fi
done

# Abbrechen in Rot
powershell -Command "Write-Host \"$((TOTAL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

# Eingabe abfragen
read -p "Auswahl (1-$(($TOTAL_BRANCHES+1))): " OPT

# FEHLER 4 BEHOBEN: Prüft strikt, ob die Eingabe NUR eine gültige Zahl im Menübereich ist
if [[ ! "$OPT" =~ ^[0-9]+$ ]] || [ "$OPT" -eq "$((TOTAL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    exit 0
elif [ "$OPT" -lt 1 ] || [ "$OPT" -gt "$TOTAL_BRANCHES" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    exit 1
fi

TARGET_BR="${BRANCHES[$((OPT-1))]}"

# INTELLIGENTE KONTROLLE MIT OPTIONEN 1, 2, 3
if [ -n "$(git status --porcelain)" ]; then
    echo ""
    powershell -Command "Write-Host 'WARNUNG: Sie haben ungesicherte Änderungen im Workspace!' -ForegroundColor Red"
    echo "1) Ja (Trotzdem wechseln)"
    echo "2) Status (Änderungen anzeigen)"
    powershell -Command "Write-Host '3) Abbrechen' -ForegroundColor Red"
    
    read -p "Auswahl (1-3): " STATUS_OPT
    
    if [ "$STATUS_OPT" = "1" ]; then
        echo "Wechsle trotz Änderungen..."
    elif [ "$STATUS_OPT" = "2" ]; then
        echo ""
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
        exit 0
    else
        powershell -Command "Write-Host 'Wechsel abgebrochen. Änderungen nicht gesichert.' -ForegroundColor Cyan"
        exit 0
    fi
fi

# Checkout ausführen
git checkout "$TARGET_BR"

# AUTOMATISCHE FOLGEBEFEHLE (OHNE LEERE ZEILEN)
bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
