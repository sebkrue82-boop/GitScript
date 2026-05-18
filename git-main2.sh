#!/bin/bash
# ==============================================================================
# Script:      git-main2.sh
# Memo:        Zentraldatei Teil 2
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

case "$CMD" in
    "hard")
        powershell -Command "Write-Host '[git reset --hard ausgeführt]' -ForegroundColor Cyan"
        git reset --hard
        ;;
    "last")
        powershell -Command "Write-Host '[git log -1 HEAD ausgeführt]' -ForegroundColor Cyan"
        OUT=$(git log -1 HEAD)
        REST=$(echo "$OUT" | tail -n +2)
        HASH=$(git rev-parse --short HEAD)
        BR=$(git branch --show-current)
        MSG=$(git log -1 --pretty=format:%s)
        powershell -Command "Write-Host \"[$HASH] \" -ForegroundColor Yellow -NoNewline; Write-Host \"[$BR] \" -ForegroundColor Magenta -NoNewline; Write-Host \"[$MSG]\" -ForegroundColor Green"
        echo "$REST"
        ;;
    "aa")
        git add -A
        powershell -Command "Write-Host '[git add -A ausgeführt]' -ForegroundColor Cyan"
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
        ;;
    "acm")
        IS_AMEND=false
        if [ "$1" = "-am" ] || [ "$1" = "-m" ]; then shift; fi
        RAW_ARGS="$*"
        if [[ "$RAW_ARGS" == *"--amend"* ]]; then
            IS_AMEND=true
            MSG=$(echo "$RAW_ARGS" | sed 's/--amend//g' | xargs)
        else
            MSG="$RAW_ARGS"
        fi
        if [ -z "$MSG" ]; then powershell -Command "Write-Host 'Aborting commit due to empty commit message.' -ForegroundColor Red"
        else
            if [ "$IS_AMEND" = true ]; then
                powershell -Command "Write-Host '[git add -A && git commit --amend ausgeführt]' -ForegroundColor Cyan"
                git add -A
                OUT=$(git commit --amend -m "$MSG" 2>&1)
            else
                powershell -Command "Write-Host '[git add -A && git commit -m ausgeführt]' -ForegroundColor Cyan"
                git add -A
                OUT=$(git commit -m "$MSG" 2>&1)
            fi
            if echo "$OUT" | grep -q "nothing to commit"; then echo "$OUT"
            else
                REST=$(echo "$OUT" | tail -n +2); HASH=$(git rev-parse --short HEAD); BR=$(git branch --show-current)
                CLEAN_MSG=$(echo "$MSG" | sed 's/\[/\\[/g; s/\]/\\]/g')
                powershell -Command "Write-Host '[' -NoNewline; Write-Host '$HASH' -ForegroundColor Yellow -NoNewline; Write-Host '] [' -NoNewline; Write-Host '$BR' -ForegroundColor Magenta -NoNewline; Write-Host '] [' -NoNewline; Write-Host \"$CLEAN_MSG\" -ForegroundColor Green -NoNewline; Write-Host ']'"
                echo "$REST"; echo ""; bash "$CENTRAL_SCRIPT_DIR/git-main2.sh" "ls" "-8"
            fi
        fi
        ;;
    "cm-ned")
        powershell -Command "Write-Host '[git add -A && git commit --amend --no-edit ausgeführt]' -ForegroundColor Cyan"
        git add -A
        OUT=$(git commit --amend --no-edit 2>&1)
        REST=$(echo "$OUT" | tail -n +2); HASH=$(git rev-parse --short HEAD); BR=$(git branch --show-current); MSG=$(git log -1 --pretty=format:%s)
        powershell -Command "Write-Host \"[$HASH] \" -ForegroundColor Yellow -NoNewline; Write-Host \"[$BR] \" -ForegroundColor Magenta -NoNewline; Write-Host \"[$MSG]\" -ForegroundColor Green"
        echo "$REST"
        ;;
    "lg")
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" BrCo
        git log --color --graph --pretty=format:'%C(yellow)%h%Creset - %Cgreen%d%Creset%s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit "$@"
        ;;
    "ls")
        powershell -Command "Write-Host '[git log --graph (formatiert) ausgeführt]' -ForegroundColor Cyan"
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" BrCo
        git log --pretty=format:"%C(yellow)%h %C(green)%ad %Cred%d %Creset%s %Cblue [%cn]" --decorate --date=format:"%Y_%m_%d %H:%M" --graph "$@"
        ;;
    "lo")
        # KORREKTUR: Der doppelte powershell-Aufruf für Commit und Datum wurde restlos entfernt
        bash "$CENTRAL_SCRIPT_DIR/git-main.sh" BrCo
        git log --oneline "$@"
        ;;
    "gone")
        powershell -Command "Write-Host '[git fetch --all --prune ausgeführt]' -ForegroundColor Cyan"
        git fetch --all --prune
        git branch -vv | awk '/: gone]/{print $1}' | xargs git branch -D
        ;;
    "b")
        powershell -Command "Write-Host '[git for-each-ref sortiert ausgeführt]' -ForegroundColor Cyan"
        git for-each-ref --sort='-authordate' --format='%(authordate)%09%(objectname:short)%09%(refname)' refs/heads | sed -e 's-refs/heads/--'
        ;;
    "alias")
        bash "$CENTRAL_SCRIPT_DIR/git-alias-list.sh"
        ;;
esac
