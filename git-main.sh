#!/bin/bash

# (Absolut pfadfrei - CENTRAL_SCRIPT_DIR kommt direkt aus der Git-Konsole)

CMD="$1"
shift

print_status_header() {
    local b=$(git branch --show-current)
    local i=$(git rev-parse --short HEAD 2>/dev/null)
    local c=$(git log -1 --pretty=format:%s 2>/dev/null)
    local d=$(git log -1 --format='%cd' --date=format:'%Y_%m_%d %H:%M:%S' 2>/dev/null)
    powershell -Command "Write-Host 'Branch = [' -NoNewline; Write-Host '$b' -ForegroundColor Magenta -NoNewline; Write-Host '] ID=[' -NoNewline; Write-Host '$i' -ForegroundColor Yellow -NoNewline; Write-Host '] Commit=[' -NoNewline; Write-Host '$c' -ForegroundColor Green -NoNewline; Write-Host \"]  $d\""
}

case "$CMD" in
    "br")
        if [[ "$1" == "-d" || "$1" == "-D" ]]; then
            # Reicht die Variable CENTRAL_SCRIPT_DIR sicher an das Löschskript weiter
            bash "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$1"
        else
            if [ -z "$1" ]; then
                powershell -Command "Write-Host '[git branch ausgeführt]' -ForegroundColor Cyan"
                git branch --color
            else
                powershell -Command "Write-Host '[git branch $@ ausgeführt]' -ForegroundColor Cyan"
                if [ "$1" = "-m" ] && [ -z "$2" ]; then
                    bash "$CENTRAL_SCRIPT_DIR/git-rename-branch.sh"
                else
                    OUT=$(git branch --color "$@" 2>&1)
                    if [ "$1" = "-m" ] || [ "$2" = "-m" ]; then 
                        powershell -Command "Write-Host 'Branch erfolgreich umbenannt' -ForegroundColor Magenta"
                        echo ""; git branch --color
                    elif [ "$1" = "-c" ] || [ "$1" = "-C" ] || [ "$2" = "-c" ] || [ "$2" = "-C" ]; then 
                        powershell -Command "Write-Host 'Branch erfolgreich kopiert' -ForegroundColor Green"
                        echo ""; git branch --color
                    elif [[ ! "$1" =~ ^- ]]; then 
                        git branch --color
                    else 
                        echo "$OUT"
                    fi
                fi
            fi
        fi
        ;;
    # ... (restliche Cases wie ch, sw, st, cm bleiben gleich) ...
esac
