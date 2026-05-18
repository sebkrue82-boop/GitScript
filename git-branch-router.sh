#!/bin/bash

# Lädt die globalen Variablen und Pfade
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# 1. FALL: REINES "git br" (keine Parameter übergeben)
if [ -z "$1" ]; then
    powershell -Command "Write-Host '[git branch ausgeführt]' -ForegroundColor Cyan"
    git branch

# 2. FALL: Löschen OHNE Branch-Name (z.B. git br -d) -> Direkt ins Menü
elif [[ ("$1" == "-d" || "$1" == "-D") && -z "$2" ]]; then
    # Springt direkt ins Menü, blockiert den Cyan-Header
    bash "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$1"

# 3. FALL: Löschen MIT Branch-Namen (Prüfung auf Existenz)
elif [[ ("$1" == "-d" || "$1" == "-D") && -n "$2" ]]; then
    # Prüft die Existenz des lokalen Branches fehlerfrei
    if ! git show-ref --verify --quiet "refs/heads/$2"; then
        powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Der zu löschende Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$2\" -NoNewline; Write-Host -ForegroundColor White '] existiert nicht. Öffne Auswahlmenü...'"
        bash "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$1"
    else
        # SICHERHEITSABFRAGE: Wenn der Branch existiert, erst nachfragen!
        powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Sie sind im Begriff den Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$2\" -NoNewline; Write-Host -ForegroundColor White '] unwiderruflich zu löschen!'"
        
        read -p "Möchten Sie diesen Branch wirklich löschen? (j/n): " CONFIRM
        if [[ "$CONFIRM" =~ ^[jJ]$ || "$CONFIRM" =~ ^[jJ][aA]$ ]]; then
            powershell -Command "Write-Host '[git branch $1 $2 ausgeführt]' -ForegroundColor Cyan"
            bash "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$1" "$2"
        else
            powershell -Command "Write-Host 'Löschvorgang abgebrochen.' -ForegroundColor Cyan"
            exit 0
        fi
    fi

# 4. FALL: Kopieren oder sonstige Flags
else
    # Überprüfung für Kopieren (-c/-C) mit falschem Quell-Branch
    if [[ "$1" == "-c" || "$1" == "-C" || "$2" == "-c" || "$2" == "-C" ]]; then
        local SOURCE_BR="$2"
        if [[ "$1" != -* && "$1" != "" ]]; then SOURCE_BR="$1"; fi
        
        if [ -n "$SOURCE_BR" ] && ! git rev-parse --verify "$SOURCE_BR" >/dev/null 2>&1; then
            powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Der Quell-Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$SOURCE_BR\" -NoNewline; Write-Host -ForegroundColor White '] existiert nicht. Öffne Auswahlmenü...'"
            bash "$CENTRAL_SCRIPT_DIR/git-switch-branch.sh"
            exit 1
        fi
    fi

    # Standard-Ausführung für Umbenennen (-m) oder reguläre Git-Befehle
    powershell -Command "Write-Host '[git branch $@ ausgeführt]' -ForegroundColor Cyan"
    if [ "$1" = "-m" ] && [ -z "$2" ]; then
        bash "$CENTRAL_SCRIPT_DIR/git-rename-branch.sh"
    else
        OUT=$(git branch "$@" 2>&1)
        if [ "$1" = "-m" ] || [ "$2" = "-m" ]; then 
            powershell -Command "Write-Host 'Branch erfolgreich umbenannt' -ForegroundColor Magenta"
            echo ""; bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
        elif [ "$1" = "-c" ] || [ "$1" = "-C" ] || [ "$2" = "-c" ] || [ "$2" = "-C" ]; then 
            powershell -Command "Write-Host 'Branch erfolgreich kopiert' -ForegroundColor Green"
            echo ""; bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
        elif [[ ! "$1" =~ ^- ]]; then 
            bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
        else 
            echo "$OUT"
        fi
    fi
fi
