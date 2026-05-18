#!/bin/bash
# ==============================================================================
# Script:      git-switch-branch.sh
# Memo:        Interaktives Switch-Menü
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

echo "Zu welchem Branch möchten Sie wechseln?"
for i in "${!BRANCHES[@]}"; do
    BR_NAME="${BRANCHES[$i]}"
    # FEHLER BEHOBEN: Erzwingt Grün über PowerShell für den exakten Match des aktuellen Branches
    if [ "$BR_NAME" = "$(git branch --show-current)" ]; then
        powershell -Command "Write-Host \"$((i+1))) $BR_NAME (aktueller Branch)\" -ForegroundColor green"
    else
        echo "$((i+1))) $BR_NAME"
    fi
done

powershell -Command "Write-Host \"$((TOTAL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

read -p "Auswahl (1-$(($TOTAL_BRANCHES+1))): " OPT

# 1. Schritt: Prüfen, ob die Eingabe KEINE Zahl ist. Wenn ja -> FEHLER (Rot)
if [[ ! "$OPT" =~ ^[0-9]+$ ]]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
    exit 1
# 2. Schritt: Prüfen, ob es die reguläre Abbrechen-Nummer ist -> ABBRUCH (Cyan)
elif [ "$OPT" -eq "$((TOTAL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
    exit 0
# 3. Schritt: Prüfen, ob die Zahl außerhalb der Branch-Liste liegt -> FEHLER (Rot)
elif [ "$OPT" -lt 1 ] || [ "$OPT" -gt "$TOTAL_BRANCHES" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
    exit 1
fi


TARGET_BR="${BRANCHES[$((OPT-1))]}"

# NEU: Platzhalter für die Force-Option beim Wechseln
FORCE_FLAG=""

if [ -n "$(git status --porcelain)" ]; then
    echo ""
    # REPARIERT: Nur "WARNUNG:" rot, Rest weiß
    powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Sie haben ungesicherte Änderungen im Workspace!'"
    echo "1) Ja (Trotzdem wechseln)"
    echo "2) Nein, nicht wechseln und Status (Änderungen anzeigen)"
    # REPARIERT: Option 3 formatiert
    powershell -Command "Write-Host '3) ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Abbrechen'"
    
    read -p "Auswahl (1-3): " STATUS_OPT
    
    if [ "$STATUS_OPT" = "1" ]; then
        echo "Wechsle trotz Änderungen..."
        FORCE_FLAG="-f" # NEU: Aktiviert den erzwungenen Wechsel
    elif [ "$STATUS_OPT" = "2" ]; then
        echo ""
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
        exit 0
    else
        powershell -Command "Write-Host 'Wechsel abgebrochen. Änderungen nicht gesichert.' -ForegroundColor Cyan"
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br # NEU: Zeigt deine Branches beim Abbruch an
        exit 0
    fi
fi

# REPARIERT: Nutzt das FORCE_FLAG für Auswahl 1
git switch $FORCE_FLAG "$TARGET_BR"
bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
