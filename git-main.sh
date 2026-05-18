#!/bin/bash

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
# Zentrale Prüfungsfunktion für ungesicherte Änderungen bei Direktaufrufen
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
    "br")
        # REPARIERT: Übergibt alle verbleibenden Argumente gesammelt an den Router
        bash "$CENTRAL_SCRIPT_DIR/git-branch-router.sh" "$@"
        ;;
    "ch")
        if [ -z "$1" ]; then
            bash "$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh"
        else
            if [[ ! "$1" =~ ^- ]]; then
                # REPARIERT: Setzt die Variable vor der Abfrage auf leer zurück
                FORCE_OPTION=""
                check_workspace_before_direct_action
            fi
            powershell -Command "Write-Host '[git checkout $@ ausgeführt]' -ForegroundColor Cyan"
            # REPARIERT: Übergibt die Force-Variable (-f) an Git, falls Option 1 gewählt wird
            git checkout $FORCE_OPTION --quiet "$@" > /dev/null 2>&1
            print_status_header
            git br
        fi
        ;;
    "sw")
        # Prüfen, ob der eingegebene Branch existiert. Das reine "-" wird ignoriert!
        if [ -n "$1" ] && [ "$1" != "-" ] && [[ ! "$1" =~ ^- ]] && ! git rev-parse --verify "$1" >/dev/null 2>&1; then
            powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Der Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$1\" -NoNewline; Write-Host -ForegroundColor White '] existiert nicht. Öffne Auswahlmenü...'"
            set --  
        fi # <- Dieses fi schließt die Existenzprüfung sauber ab

        if [ -z "$1" ]; then
            bash "$CENTRAL_SCRIPT_DIR/git-switch-branch.sh"
        else
            # Schließt das reine "-" aus den Optionen aus, damit es wie ein Branch behandelt wird
            if [[ "$1" =~ ^- ]] && [ "$1" != "-" ]; then
                # Prüfen, ob nach -c / -C der Branch-Name fehlt
                if [[ ("$1" == "-c" || "$1" == "-C") && -z "$2" ]]; then
                    powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Es wurde kein Name für den neuen Branch übergeben!'"
                    powershell -Command "Write-Host 'Syntax: ' -ForegroundColor Cyan -NoNewline; Write-Host -ForegroundColor White 'git sw -c [Neuer_Branch_Name]'"
                    git br
                    exit 1
                fi
                
                powershell -Command "Write-Host '[git switch $@ ausgeführt]' -ForegroundColor Cyan"
                git switch --quiet "$@" > /dev/null 2>&1
            else
                # Variable leeren, Abfrage starten, und $FORCE_OPTION beim switch mitgeben!
                FORCE_OPTION=""
                check_workspace_before_direct_action
                powershell -Command "Write-Host '[git switch $@ ausgeführt]' -ForegroundColor Cyan"
                git switch $FORCE_OPTION --quiet "$@" > /dev/null 2>&1
            fi
            #print_status_header
            git br
        fi
        ;;
    "me")
        # 1. Fall: "git me [quatsch]" -> Prüfen, ob der eingegebene Branch existiert
        if [ -n "$1" ] && ! git rev-parse --verify "$1" >/dev/null 2>&1; then
            powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Der Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$1\" -NoNewline; Write-Host -ForegroundColor White '] existiert nicht. Öffne Auswahlmenü...'"
            set --  # Löscht das falsche Argument, um in das Menü zu springen
        fi

        # 2. Fall: "git me" (oder nach Tippfehler umgeleitet) -> Auswahlmenü starten
        if [ -z "$1" ]; then
            bash "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh"
        else
            # 3. Fall: "git me [GÜLTIGER_BRANCH]" -> Vorab die Sicherheitsabfrage wie beim Löschen!
            CURRENT_BR=$(git branch --show-current)
            powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Sie sind im Begriff den Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$1\" -NoNewline; Write-Host -ForegroundColor White \"] in [\" -NoNewline; Write-Host -ForegroundColor Green \"$CURRENT_BR\" -NoNewline; Write-Host -ForegroundColor White '] einfließen zu lassen (Merge)!'"
            
            read -p "Möchten Sie diesen Merge wirklich ausführen? (j/n): " CONFIRM
            if [[ "$CONFIRM" =~ ^[jJ]$ || "$CONFIRM" =~ ^[jJ][aA]$ ]]; then
                bash "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh" "$1"
            else
                powershell -Command "Write-Host 'Merge-Vorgang abgebrochen.' -ForegroundColor Cyan"
                git br
                exit 0
            fi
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
