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

    "ch")
        if [ -z "$1" ]; then
            bash "$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh"
        else
            # 1. PRÜFUNG: Handelt es sich um einen Datei-Checkout aus einem Branch (enthält '--')?
            if [[ "$*" =~ "--" ]]; then
                # Extrahiert alles, was nach dem '--' steht (die Pfade)
                PATH_PARTS="${*#*--}"
                # Bereinigt führende/nachfolgende Leerzeichen
                PATH_PARTS=$(echo "$PATH_PARTS" | xargs)

                # Prüft, ob der Pfad existiert (egal ob konkrete Datei oder '.' für den aktuellen Ordner)
                if [ -e "$PATH_PARTS" ] || [ "$PATH_PARTS" = "." ]; then
                    powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host 'Sie sind im Begriff, lokale Dateien/Ordner durch den Stand aus dem Branch zu ÜBERSCHREIBEN!'"
                    read -p "Möchten Sie die betroffenen lokalen Daten wirklich überschreiben? (j/n): " CONFIRM
                    
                    if [[ ! "$CONFIRM" =~ ^[jJ] ]]; then
                        powershell -Command "Write-Host 'Vorgang abgebrochen.' -ForegroundColor Cyan"
                        exit 0
                    fi
                fi
            else
                # 2. STANDARD-PRÜFUNG: Normaler Branch-Wechsel ohne Datei-Pfadangabe
                if [[ ! "$1" =~ ^- ]]; then
                    FORCE_OPTION=""
                    check_workspace_before_direct_action
                fi
            fi

            # Ausführung des tatsächlichen Git-Befehls nach erfolgreicher Bestätigung
            powershell -Command "Write-Host '[git checkout $@ ausgeführt]' -ForegroundColor Cyan"
            git checkout $FORCE_OPTION --quiet "$@" > /dev/null 2>&1
            print_status_header
            git br
        fi
        ;;
    "st")
        if [ -z "$1" ]; then
            powershell -Command "Write-Host '[git status ausgeführt]' -ForegroundColor Cyan"
        else
            powershell -Command "Write-Host '[git status $@ ausgeführt]' -ForegroundColor Cyan"
        fi
        print_status_header
        git status "$@"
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
    "amend")
        # Holt den Text des allerletzten Commits
        OLD_MSG=$(git log -1 --pretty=format:%s 2>/dev/null)
        print_status_header
        
        # Zeigt die gelbe Frage an und schaltet das Eingabefeld auf Grün um
        read -e -i "$OLD_MSG" -p $'\e[33mCommit-Text ändern: \e[32m' NEW_MSG
        echo -ne '\e[0m' # Setzt die Terminalfarbe sofort wieder auf Standard zurück
        
        if [ -n "$NEW_MSG" ]; then
            powershell -Command "Write-Host '[git commit --amend ausgeführt]' -ForegroundColor Cyan"
            
            # Führt den Commit aus, schneidet die 1. Zeile ab und behält Zeile 2-3
            git commit --amend -m "$NEW_MSG" | tail -n +2
            
            # Setzt deine formatierte Statuszeile ganz oben drüber
            print_status_header
        else
            powershell -Command "Write-Host 'Commit-Text unverändert gelassen.' -ForegroundColor Cyan"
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
