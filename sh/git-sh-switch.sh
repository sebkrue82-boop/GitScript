#!/bin/bash
# ==============================================================================
# Script:      sh/git-sh-switch.sh
# Memo:        Zusatz-Zentraldatei für Switches
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Findet die git-env.sh dynamisch aus dem Unterordner heraus
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/../git-env.sh" ]; then
    source "$SCRIPT_DIR/../git-env.sh"
fi

# 1. SCHRITT: Prüfen, ob der eingegebene Branch existiert (dynamisches "-" wird ignoriert)
if [ -n "$1" ] && [ "$1" != "-" ] && [[ ! "$1" =~ ^- ]] && ! git rev-parse --verify "$1" >/dev/null 2>&1; then
    powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Der Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$1\" -NoNewline; Write-Host -ForegroundColor White '] existiert nicht. Öffne Auswahlmenü...'"
    set --  # Löscht das Argument, um im nächsten Schritt das Menü zu triggern
fi

# 2. SCHRITT: Der eigentliche Branch-Wechsel
if [ -z "$1" ]; then
    # Startet das interaktive Menü
    bash "$CENTRAL_SCRIPT_DIR/git-switch-branch.sh"
else
    # Prüfen, ob es sich um eine Option handelt (z.B. -c)
    if [[ "$1" =~ ^- ]] && [ "$1" != "-" ]; then
        # Syntax-Prüfung für neuen Branch (-c) mit fehlendem Namen
        if [[ ("$1" == "-c" || "$1" == "-C") && -z "$2" ]]; then
            powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Es wurde kein Name für den neuen Branch übergeben!'"
            powershell -Command "Write-Host 'Syntax: ' -ForegroundColor Cyan -NoNewline; Write-Host -ForegroundColor White 'git sw -c [Neuer_Branch_Name]'"
            bash "$CENTRAL_SCRIPT_DIR/sh/git-sh-branch.sh"
            exit 1
        fi
        powershell -Command "Write-Host '[git switch $@ ausgeführt]' -ForegroundColor Cyan"
        git switch --quiet "$@" > /dev/null 2>&1
    else
        # Das reine "-" oder ein normaler sauberer Branch wechselt hier
        powershell -Command "Write-Host '[git switch $@ ausgeführt]' -ForegroundColor Cyan"
        git switch --quiet "$@" > /dev/null 2>&1
    fi
    # Nutzt deine zentralen Skripte für den Status und die Branch-Übersicht
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" BrCo
    bash "$CENTRAL_SCRIPT_DIR/sh/git-sh-branch.sh"
fi
