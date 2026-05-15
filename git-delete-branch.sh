#!/bin/bash

# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# Liest das übergebene Flag (-d oder -D) aus, Standard ist -d
DELETE_FLAG="${1:- -d}"
CURRENT_BR=$(git branch --show-current)

# Alle lokalen Branches außer dem aktuellen in ein Array einlesen
mapfile -t DEL_BRANCHES < <(git branch --format='%(refname:short)' | grep -v "^${CURRENT_BR}$")
TOTAL_DEL_BRANCHES=${#DEL_BRANCHES[@]}

# FEHLER 1 BEHOBEN: Wir holen ALLE lokalen Branches für die Anzeige, damit wir den aktuellen Branch farbig markieren können
mapfile -t ALL_BRANCHES < <(git branch --format='%(refname:short)')
TOTAL_ALL_BRANCHES=${#ALL_BRANCHES[@]}

if [ $TOTAL_ALL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine Branches zum Löschen vorhanden.' -ForegroundColor Red"
    exit 0
fi

echo "Welchen Branch möchten Sie löschen?"
for i in "${!ALL_BRANCHES[@]}"; do
    BR_NAME="${ALL_BRANCHES[$i]}"
    # FEHLER 1 BEHOBEN: Zeigt den aktuellen Branch in Magenta mit Hinweistext an
    if [ "$BR_NAME" = "$CURRENT_BR" ]; then
        powershell -Command "Write-Host \"$((i+1))) $BR_NAME (aktueller Branch)\" -ForegroundColor Magenta"
    else
        echo "$((i+1))) $BR_NAME"
    fi
done
powershell -Command "Write-Host \"$((TOTAL_ALL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

# Eingabe abfragen
read -p "Auswahl (1-$(($TOTAL_ALL_BRANCHES+1))): " DEL_OPT

# FEHLER 4 BEHOBEN: Prüft strikt, ob die Eingabe NUR eine gültige Zahl im Menübereich ist
if [[ ! "$DEL_OPT" =~ ^[0-9]+$ ]] || [ "$DEL_OPT" -eq "$((TOTAL_ALL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    exit 0
elif [ "$DEL_OPT" -lt 1 ] || [ "$DEL_OPT" -gt "$TOTAL_ALL_BRANCHES" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    exit 1
fi

TARGET_DEL_BR="${ALL_BRANCHES[$((DEL_OPT-1))]}"
echo ""

# Sicherheitsabfrage: Verhindert das direkte Löschen des aktiven Branches über das Menü
if [ "$TARGET_DEL_BR" = "$CURRENT_BR" ]; then
    powershell -Command "Write-Host 'Fehler: Sie können den aktuell aktiven Branch nicht löschen!' -ForegroundColor Red"
    exit 1
fi

# Sicherheitsabfrage vor dem Löschen
powershell -Command "Write-Host 'WARNUNG: Sie sind im Begriff den Branch [' -NoNewline; Write-Host '$TARGET_DEL_BR' -ForegroundColor green -NoNewline; Write-Host '] unwiderruflich zu löschen!'"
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
    powershell -Command "Write-Host 'Löschvorgang abgebrochen.' -ForegroundColor Cyan"
fi

# Automatische Anzeige der aktualisierten Liste am Ende
git branch
