#!/bin/bash
# ==============================================================================
# Script:      sh/git-sh-merge.sh
# Memo:        Zusatz-Zentraldatei für Merges
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Findet die git-env.sh dynamisch aus dem Unterordner heraus
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/../git-env.sh" ]; then
    source "$SCRIPT_DIR/../git-env.sh"
fi

# 1. FALL: "git me [quatsch]" -> Prüfen, ob der eingegebene Branch existiert
if [ -n "$1" ] && ! git rev-parse --verify "$1" >/dev/null 2>&1; then
    powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Der Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$1\" -NoNewline; Write-Host -ForegroundColor White '] existiert nicht. Öffne Auswahlmenü...'"
    set --  # Löscht das falsche Argument, um im nächsten Schritt das Menü zu triggern
fi

# 2. FALL: "git me" (oder nach Tippfehler umgeleitet) -> Auswahlmenü starten
if [ -z "$1" ]; then
    bash "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh"
else
    # 3. FALL: "git me [GÜLTIGER_BRANCH]" -> Vorab die Sicherheitsabfrage
    CURRENT_BR=$(git branch --show-current)
    powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Sie sind im Begriff den Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$1\" -NoNewline; Write-Host -ForegroundColor White \"] in [\" -NoNewline; Write-Host -ForegroundColor Green \"$CURRENT_BR\" -NoNewline; Write-Host -ForegroundColor White '] einfließen zu lassen (Merge)!'"
    
    read -p "Möchten Sie diesen Merge wirklich ausführen? (j/n): " CONFIRM
    if [[ "$CONFIRM" =~ ^[jJ]$ || "$CONFIRM" =~ ^[jJ][aA]$ ]]; then
        bash "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh" "$1"
    else
        powershell -Command "Write-Host 'Merge-Vorgang abgebrochen.' -ForegroundColor Cyan"
        bash "$CENTRAL_SCRIPT_DIR/sh/git-sh-branch.sh"
        exit 0
    fi
fi
