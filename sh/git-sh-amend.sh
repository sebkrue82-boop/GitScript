#!/bin/bash
# ==============================================================================
# Script:      sh/git-sh-amend.sh
# Memo:        Commit --Amend mit Textpruefung
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================

# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
elif [ -f "$SCRIPT_DIR/../git-env.sh" ]; then
    source "$SCRIPT_DIR/../git-env.sh"
fi

# Lokale Hilfsfunktion für die Statusanzeige
print_status_header() {
    local b=$(git branch --show-current)
    local i=$(git rev-parse --short HEAD 2>/dev/null)
    local c=$(git log -1 --pretty=format:%s 2>/dev/null)
    local d=$(git log -1 --format='%cd' --date=format:'%Y_%m_%d %H:%M:%S' 2>/dev/null)
    powershell -Command "Write-Host 'Branch = [' -NoNewline; Write-Host '$b' -ForegroundColor Magenta -NoNewline; Write-Host '] ID=[' -NoNewline; Write-Host '$i' -ForegroundColor Yellow -NoNewline; Write-Host '] Commit=[' -NoNewline; Write-Host '$c' -ForegroundColor Green -NoNewline; Write-Host \"]  $d\""
}

# Holt den Text und die ID des allerletzten Commits
OLD_MSG=$(git log -1 --pretty=format:%s 2>/dev/null)
CUR_ID=$(git rev-parse --short HEAD 2>/dev/null)
CUR_BR=$(git branch --show-current)

# FALL 1: Aufruf mit "-m" und übergebenem Text (z.B. git amend -m "Mein neuer Text")
if [ "$1" = "-m" ] && [ -n "$2" ]; then
    shift # Entfernt das "-m"
    PASSED_MSG="$*" # Sammelt den neuen Text ein
    
    # Zeile 1: ID (Gelb), aktueller Text (Grün)
    powershell -Command "Write-Host 'ID[' -NoNewline; Write-Host '$CUR_ID' -ForegroundColor Yellow -NoNewline; Write-Host '] aktueller Text[' -NoNewline; Write-Host '$OLD_MSG' -ForegroundColor Green -NoNewline; Write-Host ']'"
    
    # Zeile 2: Die dreistufige Abfrage
    echo "Möchten Sie den Commit-Text in [$PASSED_MSG] ändern?"
    echo "1) Ja"
    echo "2) Nein, text ändern"
    powershell -Command "Write-Host '3) Abbrechen' -ForegroundColor Red"
    
    read -p "Auswahl (1-3): " OPT_M
    OPT_M=$(echo "$OPT_M" | tr -d '\r')

    if [ "$OPT_M" = "1" ]; then
        powershell -Command "Write-Host '[git commit --amend -m ausgeführt]' -ForegroundColor Cyan"
        git commit --amend -m "$PASSED_MSG" | tail -n +2
        #print_status_header
        git st
    elif [ "$OPT_M" = "2" ]; then
        # SPRUNG ZUR TEXTEINGABE (Fall 2 Logik)
        read -e -i "$OLD_MSG" -p $'\e[33mCommit-Text ändern: \e[32m' NEW_MSG
        echo -ne '\e[0m'
        if [ -n "$NEW_MSG" ]; then
            powershell -Command "Write-Host '[git commit --amend -m ausgeführt]' -ForegroundColor Cyan"
            git commit --amend -m "$NEW_MSG" | tail -n +2
            #print_status_header
            git st
        else
            powershell -Command "Write-Host 'Commit-Text unverändert gelassen.' -ForegroundColor Cyan"
        fi
    else
        powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
        exit 0
    fi

# FALL 2: Reiner Aufruf von "git amend -m" (Direkte interaktive Textbearbeitung)
elif [ "$1" = "-m" ] && [ -z "$2" ]; then
    print_status_header
    read -e -i "$OLD_MSG" -p $'\e[33mCommit-Text ändern: \e[32m' NEW_MSG
    echo -ne '\e[0m'
    
    if [ -n "$NEW_MSG" ]; then
        powershell -Command "Write-Host '[git commit --amend -m ausgeführt]' -ForegroundColor Cyan"
        git commit --amend -m "$NEW_MSG" | tail -n +2
        #print_status_header
        git st
    else
        powershell -Command "Write-Host 'Commit-Text unverändert gelassen.' -ForegroundColor Cyan"
    fi

# FALL 3: Aufruf von "git amend" ohne Parameter (Erweiterte Abfrage)
else
    # Zeile 1: Branch (Magenta), ID (Gelb), aktueller Text (Grün)
    powershell -Command "Write-Host 'Branch [' -NoNewline; Write-Host \"$CUR_BR\" -ForegroundColor Magenta -NoNewline; Write-Host '] ID[' -NoNewline; Write-Host \"$CUR_ID\" -ForegroundColor Yellow -NoNewline; Write-Host '] aktueller Text[' -NoNewline; Write-Host \"$OLD_MSG\" -ForegroundColor Green -NoNewline; Write-Host ']'"
    
    # Zeile 2: Die vierstufige Abfrage
    powershell -Command "Write-Host 'Achtung: ' -ForegroundColor Red -NoNewline; Write-Host 'Sollen alle Änderungen gestaged und dem aktuellen Commit hinzugefügt werden?: ' -ForegroundColor White"
    echo "1) Ja [git add -A && git commit --amend --no-edit]"
    echo "2) Nein, und [git status]"
    echo "3) Nein, und den Commit-Text ändern [git amedn -m]"
    powershell -Command "Write-Host '4) Abbrechen' -ForegroundColor Red"
    
    read -p "Auswahl (1-4): " OPT_NO_M
    OPT_NO_M=$(echo "$OPT_NO_M" | tr -d '\r')

    if [ "$OPT_NO_M" = "1" ]; then
        powershell -Command "Write-Host '[git add -A && git commit --amend --no-edit ausgeführt]' -ForegroundColor Cyan"
        git add -A
        git commit --amend --no-edit | tail -n +2
        print_status_header
    elif [ "$OPT_NO_M" = "2" ]; then
        powershell -Command "Write-Host '[git status ausgeführt]' -ForegroundColor Cyan"
        print_status_header
        git status
    elif [ "$OPT_NO_M" = "3" ]; then
        # SPRUNG ZUR TEXTEINGABE (Startet direkt die Bearbeitung des alten Textes)
        read -e -i "$OLD_MSG" -p $'\e[33mCommit-Text ändern: \e[32m' NEW_MSG
        echo -ne '\e[0m'
        if [ -n "$NEW_MSG" ]; then
            powershell -Command "Write-Host '[git commit --amend -m ausgeführt]' -ForegroundColor Cyan"
            git commit --amend -m "$NEW_MSG" | tail -n +2
            print_status_header
        else
            powershell -Command "Write-Host 'Commit-Text unverändert gelassen.' -ForegroundColor Cyan"
        fi
    else
        powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
        exit 0
    fi
fi