#!/bin/bash

# Alle lokalen Branches in ein Array einlesen
mapfile -t BRANCHES < <(git branch --format='%(refname:short)')
TOTAL_BRANCHES=${#BRANCHES[@]}

if [ $TOTAL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine Branches zum Umbenennen gefunden.' -ForegroundColor Red"
    exit 1
fi

echo "Welchen Branch möchten Sie umbenennen?"
for i in "${!BRANCHES[@]}"; do
    BR_NAME="${BRANCHES[$i]}"
    # Aktuellen Branch einheitlich in Magenta anzeigen
    if [ "$BR_NAME" = "$(git branch --show-current)" ]; then
        powershell -Command "Write-Host \"$((i+1))) $BR_NAME (aktueller Branch)\" -ForegroundColor Magenta"
    else
        echo "$((i+1))) $BR_NAME"
    fi
done

# Abbrechen-Option in Rot anzeigen
powershell -Command "Write-Host \"$((TOTAL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

# Eingabe der Option
read -p "Auswahl (1-$(($TOTAL_BRANCHES+1))): " OPT

# Prüfen auf Abbrechen oder leere Eingabe
if [ -z "$OPT" ] || [ "$OPT" -eq "$((TOTAL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    git st
    git br
    exit 0
elif [ "$OPT" -lt 1 ] || [ "$OPT" -gt "$TOTAL_BRANCHES" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    git st
    git br
    exit 1
fi

# Ausgewählten Branch ermitteln
TARGET_BR="${BRANCHES[$((OPT-1))]}"

echo ""
powershell -Command "Write-Host 'verändere den Namen des Branches und bestätige' -ForegroundColor Red"

# Interaktive Eingabe mit Vorausfüllung
read -e -i "$TARGET_BR" -p "Branch-Name ändern: " NEW_BR

# Umbenennung ausführen
if [ -n "$NEW_BR" ] && [ "$NEW_BR" != "$TARGET_BR" ]; then
    git branch -m "$TARGET_BR" "$NEW_BR"
    powershell -Command "Write-Host 'Branch erfolgreich umbenannt' -ForegroundColor Magenta"
    git st
    git br
else
    powershell -Command "Write-Host 'Abgebrochen. Name nicht verändert.' -ForegroundColor Cyan"
    git st
    git br
fi
