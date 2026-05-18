#!/bin/bash
# ==============================================================================
# Script:      git-delete-branch.sh
# Memo:        Interaktives Lösch-Menü
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# Liest das übergebene Flag (-d oder -D) und den optionalen Branch-Namen aus
DELETE_FLAG="${1:- -d}"
PROVIDED_ARG="$2"
CURRENT_BR=$(git branch --show-current)

# Hilfsfunktion für die Sicherheitsabfrage und den eigentlichen Löschbefehl
execute_branch_deletion() {
    local target="$1"
    
    if [ "$target" = "$CURRENT_BR" ]; then
        powershell -Command "Write-Host 'Fehler: Sie können den aktuell aktiven Branch nicht löschen!' -ForegroundColor Red"
        exit 1
    fi

#    powershell -Command "Write-Host 'WARNUNG: Sie sind im Begriff den Branch [' -NoNewline; Write-Host '$target' -ForegroundColor Green -NoNewline; Write-Host '] unwiderruflich zu löschen!'"
    powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host 'Sie sind im Begriff den Branch [' -NoNewline; Write-Host \"$target\" -ForegroundColor Green -NoNewline; Write-Host '] unwiderruflich zu löschen!'"
    read -p "Möchten Sie den Branch wirklich löschen? (j/n): " CONFIRM

    if [[ "$CONFIRM" =~ ^[jJ] ]]; then
        powershell -Command "Write-Host '[git branch $DELETE_FLAG $target ausgeführt]' -ForegroundColor Cyan"
        OUT=$(git branch "$DELETE_FLAG" "$target" 2>&1)
        
        if echo "$OUT" | grep -q "Deleted branch"; then
            powershell -Command "Write-Host \"$OUT\" -ForegroundColor Red"
        else
            echo "$OUT"
        fi
    else
        powershell -Command "Write-Host 'abgebrochen.' -ForegroundColor Cyan"
    fi
}

# INTELLIGENTE PRÜFUNG: Wenn ein Name übergeben wurde UND er existiert, direkt löschen
if [ -n "$PROVIDED_ARG" ] && git show-ref --verify --quiet "refs/heads/$PROVIDED_ARG"; then
    execute_branch_deletion "$PROVIDED_ARG"
    git branch
    exit 0
fi

# =========================================================================
# MENÜ-MODUS (Triggert, wenn kein Name übergeben wurde ODER der Name falsch war)
# =========================================================================

# Alle lokalen Branches für die Anzeige einlesen
mapfile -t ALL_BRANCHES < <(git branch --format='%(refname:short)')
TOTAL_ALL_BRANCHES=${#ALL_BRANCHES[@]}

if [ $TOTAL_ALL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine Branches zum Löschen vorhanden.' -ForegroundColor Red"
    exit 0
fi

# Falls ein falscher Branch eingegeben wurde, gib einen kurzen Hinweis vor dem Menü aus
if [ -n "$PROVIDED_ARG" ]; then
    powershell -Command "Write-Host 'Branch [$PROVIDED_ARG] nicht gefunden. Bitte wählen Sie aus der Liste:' -ForegroundColor Yellow"
fi

echo "Welchen Branch möchten Sie löschen?"
for i in "${!ALL_BRANCHES[@]}"; do
    BR_NAME="${ALL_BRANCHES[$i]}"
    if [ "$BR_NAME" = "$CURRENT_BR" ]; then
        powershell -Command "Write-Host \"$((i+1))) $BR_NAME (aktueller Branch)\" -ForegroundColor Green"
    else
        echo "$((i+1))) $BR_NAME"
    fi
done
powershell -Command "Write-Host \"$((TOTAL_ALL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

read -p "Auswahl (1-$(($TOTAL_ALL_BRANCHES+1))): " DEL_OPT

if [[ ! "$DEL_OPT" =~ ^[0-9]+$ ]] || [ "$DEL_OPT" -eq "$((TOTAL_ALL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    exit 0
elif [ "$DEL_OPT" -lt 1 ] || [ "$DEL_OPT" -gt "$TOTAL_ALL_BRANCHES" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    exit 1
fi

TARGET_DEL_BR="${ALL_BRANCHES[$((DEL_OPT-1))]}"
echo ""

execute_branch_deletion "$TARGET_DEL_BR"
git branch
