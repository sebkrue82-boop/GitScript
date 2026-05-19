#!/bin/bash
# ==============================================================================
# Script:      git-main.sh
# Memo:        Zentraldatei Teil 1
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

CMD="$1"
shift

print_status_header() {
    local b=$(git branch --show-current)
    local i=$(git rev-parse --short HEAD 2>/dev/null)
    local c=$(git log -1 --pretty=format:%s 2>/dev/null)
    local d=$(git log -1 --format='%cd' --date=format:'%Y_%m_%d %H:%M:%S' 2>/dev/null)
    powershell -Command "Write-Host 'Branch = [' -NoNewline; Write-Host '$b' -ForegroundColor Magenta -NoNewline; Write-Host '] ID=[' -NoNewline; Write-Host '$i' -ForegroundColor Yellow -NoNewline; Write-Host '] Commit=[' -NoNewline; Write-Host '$c' -ForegroundColor Green -NoNewline; Write-Host \"]  $d\""
}

# Zentrale Prüfungsfunktion für ungesicherte Änderungen bei Direktaufrufen
check_workspace_before_direct_action() {
    # REPARIERT: Holt den Status und filtert ungültige "null"-Dateien unter Windows fehlerfrei heraus
    local WORKSPACE_CHANGED=$(git status --porcelain 2>/dev/null | grep -v "null")
    
    if [ -n "$WORKSPACE_CHANGED" ]; then
        powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Sie haben ungesicherte Änderungen im Workspace!'"
        echo "1) Ja (Trotzdem wechseln)"
        echo "2) Nein nicht wechsel und Status anzeigen [git status]"
        powershell -Command "Write-Host '3) Abbrechen' -ForegroundColor Red"
        
        read -p "Auswahl (1-3): " STATUS_OPT
        
        if [ "$STATUS_OPT" = "1" ]; then
            FORCE_OPTION="-f"
        elif [ "$STATUS_OPT" = "2" ]; then
            git status
            exit 0
        else
            powershell -Command "Write-Host 'Wechsel abgebrochen. Änderungen nicht gesichert.' -ForegroundColor Cyan"
            git br
            exit 0
        fi
    fi
}

case "$CMD" in
    "st")
        if [ -z "$1" ]; then
            powershell -Command "Write-Host '[git status ausgeführt]' -ForegroundColor Cyan"
        else
            powershell -Command "Write-Host '[git status $@ ausgeführt]' -ForegroundColor Cyan"
        fi
        
        print_status_header
        powershell -Command "Write-Host '✔' -ForegroundColor Green -NoNewline;"
        # 1. SCHRITT: Führt git status aus und speichert die Ausgabe
        STATUS_OUT=$(git status "$@")
        GIT_EXIT_CODE=$? # Sichert sofort den Erfolgsstatus (0 = OK)
        
        # Gibt den echten Git-Status auf dem Bildschirm aus
        echo "$STATUS_OUT"

        # 2. SCHRITT: Entscheide erst, wenn der Befehl fehlerfrei war (Code 0)
        if [ $GIT_EXIT_CODE -eq 0 ]; then
            if [[ "$STATUS_OUT" =~ "nothing to commit, working tree clean" ]]; then
                printf "\n"
                powershell -Command "Write-Host '✔' -ForegroundColor Green -NoNewline; Write-Host ' everything is safe & clean' -ForegroundColor White"
            fi
        fi
        ;;


    "cm")
        if [ -z "$1" ]; then
            powershell -Command "Write-Host '[git commit ausgeführt]' -ForegroundColor Cyan"
            git commit
        else
            powershell -Command "Write-Host '[git commit $@ ausgeführt]' -ForegroundColor Cyan"
            git commit "$@"
        fi
        ;;
    "BrCo")
        print_status_header
        ;;
    "back")
        powershell -Command "Write-Host '[git reset --soft HEAD~1 ausgeführt]' -ForegroundColor Cyan"
        git reset --soft HEAD~1
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
        ;;
esac
