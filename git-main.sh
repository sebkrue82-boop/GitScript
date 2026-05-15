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
check_workspace_before_direct_action() {
    if [ -n "$(git status --porcelain)" ]; then
        echo ""
        powershell -Command "Write-Host 'WARNUNG: Sie haben ungesicherte Änderungen im Workspace!' -ForegroundColor Red"
        echo "1) Ja (Trotzdem wechseln)"
        echo "2) Status (Änderungen anzeigen)"
        powershell -Command "Write-Host '3) Abbrechen' -ForegroundColor Red"
        
        read -p "Auswahl (1-3): " STATUS_OPT
        
        if [ "$STATUS_OPT" = "2" ]; then
            echo ""
            print_status_header
            git status
            exit 0
        elif [ "$STATUS_OPT" = "3" ]; then
            powershell -Command "Write-Host 'Wechsel abgebrochen. Änderungen nicht gesichert.' -ForegroundColor Cyan"
            exit 0
        fi
    fi
}

case "$CMD" in
    "br")
        # INTELLIGENTE BR-WEICHE FÜR ALLE 4 FÄLLE
        if [ -z "$1" ]; then
            powershell -Command "Write-Host '[git branch ausgeführt]' -ForegroundColor Cyan"
            git branch
        elif [[ ("$1" == "-d" || "$1" == "-D") && -z "$2" ]]; then
            bash "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$1"
        elif [[ ("$1" == "-d" || "$1" == "-D") && -n "$2" ]]; then
            bash "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$1" "$2"
        else
            powershell -Command "Write-Host '[git branch $@ ausgeführt]' -ForegroundColor Cyan"
            if [ "$1" = "-m" ] && [ -z "$2" ]; then
                bash "$CENTRAL_SCRIPT_DIR/git-rename-branch.sh"
            else
                OUT=$(git branch "$@" 2>&1)
                if [ "$1" = "-m" ] || [ "$2" = "-m" ]; then 
                    powershell -Command "Write-Host 'Branch erfolgreich umbenannt' -ForegroundColor Magenta"
                    echo ""; git branch
                elif [ "$1" = "-c" ] || [ "$1" = "-C" ] || [ "$2" = "-c" ] || [ "$2" = "-C" ]; then 
                    powershell -Command "Write-Host 'Branch erfolgreich kopiert' -ForegroundColor Green"
                    echo ""; git branch
                elif [[ ! "$1" =~ ^- ]]; then 
                    git branch
                else 
                    echo "$OUT"
                fi
            fi
        fi
        ;;
    "ch")
        if [ -z "$1" ]; then
            bash "$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh"
        else
            if [[ ! "$1" =~ ^- ]]; then
                check_workspace_before_direct_action
            fi
            powershell -Command "Write-Host '[git checkout $@ ausgeführt]' -ForegroundColor Cyan"
<<<<<<< HEAD
            # Schaltet alle nativen Ausgaben stumm (> /dev/null)
=======
>>>>>>> test
            git checkout --quiet "$@" > /dev/null 2>&1
            print_status_header
            git branch
        fi
        ;;
    "sw")
        if [ -z "$1" ]; then
            bash "$CENTRAL_SCRIPT_DIR/git-switch-branch.sh"
        else
            if [[ "$1" =~ ^- ]]; then
                powershell -Command "Write-Host '[git switch $@ ausgeführt]' -ForegroundColor Cyan"
<<<<<<< HEAD
                # Schaltet alle nativen Ausgaben stumm (> /dev/null)
=======
>>>>>>> test
                git switch --quiet "$@" > /dev/null 2>&1
            else
                check_workspace_before_direct_action
                powershell -Command "Write-Host '[git switch $@ ausgeführt]' -ForegroundColor Cyan"
<<<<<<< HEAD
                # Schaltet alle nativen Ausgaben stumm (> /dev/null)
=======
>>>>>>> test
                git switch --quiet "$@" > /dev/null 2>&1
            fi
            print_status_header
            git branch
        fi
        ;;
    "me")
        if [ -z "$1" ]; then
            bash "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh"
        else
            powershell -Command "Write-Host '[git merge $@ ausgeführt]' -ForegroundColor Cyan"
            git merge "$@"
            bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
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
        # KORREKTUR: Ermöglicht die interaktive Texteingabe im Terminal-Editor zum Umbenennen
        if [ -z "$1" ]; then
            powershell -Command "Write-Host '[git commit --amend ausgeführt]' -ForegroundColor Cyan"
            git commit --amend
        else
            powershell -Command "Write-Host '[git commit --amend $@ ausgeführt]' -ForegroundColor Cyan"
            git commit --amend "$@"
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
