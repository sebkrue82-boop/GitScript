#!/bin/bash
# ==============================================================================
# Script:      git-main.sh
# Memo:        Zentraldatei Teil 1
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Setzt das zentrale Skript-Verzeichnis aus der globalen Git-Konfiguration
CENTRAL_SCRIPT_DIR=$(git config --global export.scriptdir)

CMD="$1"
shift

print_status_header() {
    # Prüft, ob wir uns überhaupt in einem gültigen Git-Repository befinden
    if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        return 0
    fi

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
                
        # 1. SCHRITT: Führt git status leise aus, um zu prüfen, ob er "clean" ist
        STATUS_OUT=$(git status "$@" 2>&1)
        GIT_EXIT_CODE=$? 

        # 2. SCHRITT: Wenn ein Git-Fehler auftritt, färben wir die Ausgabe komplett ROT ein
        if [ $GIT_EXIT_CODE -ne 0 ]; then
            powershell -Command "Write-Host \"$STATUS_OUT\" -ForegroundColor Red"
        
        # 3. SCHRITT: Wenn alles OK ist UND der Status clean ist -> Häkchen anhängen
        elif [[ "$STATUS_OUT" =~ "nothing to commit, working tree clean" ]]; then
            echo "$STATUS_OUT" | while IFS= read -r line; do
                if [[ "$line" =~ "nothing to commit, working tree clean" ]]; then
                    powershell -Command "Write-Host 'nothing to commit, working tree clean  ' -NoNewline; Write-Host '✔' -ForegroundColor Green"
                else
                    echo "$line"
                fi
            done
        else
            # 4. SCHRITT: Wenn nicht clean (z.B. geänderte Dateien) -> Komplettes Original mit Git-Farben anzeigen!
            git status "$@"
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
