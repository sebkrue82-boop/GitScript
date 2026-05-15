#!/bin/bash

# Lädt den zentralen Ordnerpfad aus der globalen git-env.sh Datei
if [ -f "$USERPROFILE/git-script/git-env.sh" ]; then
    source "$USERPROFILE/git-script/git-env.sh"
fi

# Fallback für die Variable, falls ohne Git gestartet
if [ -z "$CENTRAL_SCRIPT_DIR" ]; then
    CENTRAL_SCRIPT_DIR="$USERPROFILE/git-script"
fi

# Liest das übergebene Flag (-d oder -D) aus, Standard ist -d
DELETE_FLAG="${1:- -d}"
CURRENT_BR=$(git branch --show-current)

# Alle lokalen Branches außer dem aktuellen in ein Array einlesen
mapfile -t DEL_BRANCHES < <(git branch --format='%(refname:short)' | grep -v "^${CURRENT_BR}$")
TOTAL_DEL_BRANCHES=${#DEL_BRANCHES[@]}

if [ $TOTAL_DEL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine anderen Branches zum Löschen vorhanden.' -ForegroundColor Red"
    exit 0
fi

echo "Welchen Branch möchten Sie löschen?"
for i in "${!DEL_BRANCHES[@]}"; do
    echo "$((i+1))) ${DEL_BRANCHES[$i]}"
done
powershell -Command "Write-Host \"$((TOTAL_DEL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

# Eingabe abfragen und strikt auf gültigen Zahlenbereich prüfen
read -p "Auswahl (1-$(($TOTAL_DEL_BRANCHES+1))): " DEL_OPT

if [[ ! "$DEL_OPT" =~ ^([1-9]|[1-9][0-9])$ ]] || [ "$DEL_OPT" -lt 1 ] || [ "$DEL_OPT" -gt "$((TOTAL_DEL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    exit 1
fi

if [ "$DEL_OPT" -eq "$((TOTAL_DEL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    exit 0
fi

TARGET_DEL_BR="${DEL_BRANCHES[$((DEL_OPT-1))]}"
echo ""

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
git branch --color
