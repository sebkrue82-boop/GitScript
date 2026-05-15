#!/bin/bash

# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# CYAN-VORAB-MELDUNG
powershell -Command "Write-Host '[git merge ausgeführt]' -ForegroundColor Cyan"

CURRENT_BR=$(git branch --show-current)

# Alle lokalen Branches außer dem aktuellen in ein Array einlesen
mapfile -t BRANCHES < <(git branch --format='%(refname:short)' | grep -v "^${CURRENT_BR}$")
TOTAL_BRANCHES=${#BRANCHES[@]}

if [ $TOTAL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine anderen Branches zum Zusammenführen gefunden.' -ForegroundColor Red"
    exit 1
fi

# FRAGESATZ MIT GRÜNEM BRANCH
powershell -Command "Write-Host 'Welchen Branch möchten Sie in [' -NoNewline; Write-Host '$CURRENT_BR' -ForegroundColor Green -NoNewline; Write-Host '] einfließen lassen (Merge)?'"

for i in "${!BRANCHES[@]}"; do
    echo "$((i+1))) ${BRANCHES[$i]}"
done
powershell -Command "Write-Host \"$((TOTAL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

# Identifikationsprüfung und strikte Nummernsperre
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

# Spezifische Merge-Aktion in Cyan signalisieren
powershell -Command "Write-Host '[git merge $TARGET_BR ausgeführt]' -ForegroundColor Cyan"

# Führt den Merge aus und fängt Fehlermeldungen ab
MERGE_OUT=$(git merge "$TARGET_BR" 2>&1)
echo "$MERGE_OUT"

# PRÜFUNG AUF MERGE-KONFLIKT
if echo "$MERGE_OUT" | grep -q "CONFLICT"; then
    echo ""
    
    # NATIVE POWERSHELL-SCHLEIFE (Inklusive Übergabe von NOTEPAD_BIN und VSCODE_BIN)
    powershell -Command "
    \$code = \"$VSCODE_BIN\"
    \$notepad = \"$NOTEPAD_BIN\"
    
    \$files = (git diff --name-only --diff-filter=U)
    if (\$files.Count -eq 0) { break }

    Write-Host 'WARNUNG: Konflikt erkannt! Womit möchten Sie die Konflikte lösen?' -ForegroundColor Red
    Write-Host '  1) [Notepad]    (Standard Windows Editor - öffnet nur die Konflikt-Dateien)'
    Write-Host '  2) [VS Code]    (Visual Studio Code im selben Fenster)'
    Write-Host '  3) [VS Code]    (Visual Studio Code in einem neuen Fenster)'
    Write-Host '  4) Später manuell lösen / Beenden' -ForegroundColor Red
    
    while (\$true) {
        \$currentFiles = (git diff --name-only --diff-filter=U)
        if (\$currentFiles.Count -eq 0) {
            Write-Host 'Keine unaufgelösten Konfliktdateien mehr gefunden.' -ForegroundColor Yellow
            break
        }

        \$soft = Read-Host 'Auswahl (1, 2, 3 oder 4)'
        
        if (\$soft -notmatch '^[1-4]$') {
            Write-Host 'Ungültige Auswahl.' -ForegroundColor Red
            continue
        }

        if (\$soft -eq '4') {
            Write-Host 'Konflikt-Modus aktiv. Lösen Sie die Dateien manuell.' -ForegroundColor Yellow
            break
        }

        switch (\$soft) {
            '1' {
                foreach (\$f in \$currentFiles) { Start-Process \$notepad -ArgumentList \$f }
            }
            '2' {
                Start-Process \$code -ArgumentList \"-r\", (\$currentFiles -join ' ')
            }
            '3' {
                Start-Process \$code -ArgumentList \"-n\", (\$currentFiles -join ' ')
            }
        }
    }
    "
fi

# AUTOMATISCHER FOLGEBEFEHL
bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
