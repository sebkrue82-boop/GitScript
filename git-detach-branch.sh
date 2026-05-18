#!/bin/bash
# ==============================================================================
# Script:      git-detach-branch.sh
# Memo:        Interaktives Detach-Menü
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

DELETE_FLAG="${1:- -d}"
CURRENT_BR=$(git branch --show-current)

# Alle lokalen Branches außer dem aktuellen in ein Array einlesen
mapfile -t DEL_BRANCHES < <(git branch --format='%(refname:short)' | grep -v "^${CURRENT_BR}$")
TOTAL_DEL_BRANCHES=${#DEL_BRANCHES[@]}

# Alle lokalen Branches für die Anzeige einlesen
mapfile -t ALL_BRANCHES < <(git branch --format='%(refname:short)')
TOTAL_ALL_BRANCHES=${#ALL_BRANCHES[@]}

if [ $TOTAL_ALL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine anderen Branches zum Löschen vorhanden.' -ForegroundColor Red"
    exit 0
fi

echo "Welchen Branch möchten Sie lÖschen?"
for i in "${!ALL_BRANCHES[@]}"; do
    BR_NAME="${ALL_BRANCHES[$i]}"
    # KORREKTUR: Aktueller Branch in der Auswahlliste leuchtet STRIKT GRÜN
    if [ "$BR_NAME" = "$CURRENT_BR" ]; then
        powershell -Command "Write-Host \"$((i+1))) $BR_NAME (aktueller Branch)\" -ForegroundColor Green"
    else
        echo "$((i+1))) $BR_NAME"
    fi
done
powershell -Command "Write-Host \"$((TOTAL_ALL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

# Eingabe abfragen und strikt auf gültigen Zahlenbereich prüfen
read -p "Auswahl (1-$(($TOTAL_ALL_BRANCHES+1))): " DEL_OPT

# ABSTURZ-SCHUTZ: Fängt Falscheingaben wie "234" oder Buchstaben sicher ab
if [[ ! "$DEL_OPT" =~ ^[0-9]+$ ]] || [ "$DEL_OPT" -eq "$((TOTAL_ALL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    exit 0
elif [ "$DEL_OPT" -lt 1 ] || [ "$DEL_OPT" -gt "$TOTAL_ALL_BRANCHES" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    exit 1
fi

TARGET_DEL_BR="${ALL_BRANCHES[$((DEL_OPT-1))]}"
echo ""

if [ "$TARGET_DEL_BR" = "$CURRENT_BR" ]; then
    powershell -Command "Write-Host 'Fehler: Sie können den aktuell aktiven Branch nicht löschen!' -ForegroundColor Red"
    exit 1
fi

# WARNUNG MIT GRÜNEM BRANCH: Über PowerShell farblich aufgeteilt
powershell -Command "Write-Host 'WARNUNG: Sie sind im Begriff den Branch [' -NoNewline; Write-Host '$TARGET_DEL_BR' -ForegroundColor Green -NoNewline; Write-Host '] unwiderruflich zu löschen!'"
read -p "Möchten Sie den Branch wirklich löschen? (j/n): " CONFIRM

if [[ "$CONFIRM" =~ ^[jJ] ]]; then
    powershell -Command "Write-Host '[git branch $DELETE_FLAG $TARGET_DEL_BR ausgeführt]' -ForegroundColor Cyan"
    OUT=$(git branch "$DELETE_FLAG" "$TARGET_DEL_BR" 2>&1)
    
    if echo "$OUT" | grep -q "Deleted branch"; then
        powershell -Command "Write-Host \"$OUT\" -ForegroundColor Red"
    else
        echo "$OUT"
    fi
else
    powershell -Command "Write-Host 'abgebrochen.' -ForegroundColor Cyan"
fi

# Zeigt am Ende automatisch die aktualisierte Liste über das zentrale Hauptskript an
bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
