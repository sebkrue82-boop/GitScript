#!/bin/bash
# ==============================================================================
# Script:      sh/git-sh-checkout.sh
# Memo:        Interaktives Checkout mit Abfragen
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

# Lokale Hilfsfunktionen für die Statusanzeige
print_status_header() {
    local b=$(git branch --show-current)
    local i=$(git rev-parse --short HEAD 2>/dev/null)
    local c=$(git log -1 --pretty=format:%s 2>/dev/null)
    local d=$(git log -1 --format='%cd' --date=format:'%Y_%m_%d %H:%M:%S' 2>/dev/null)
    powershell -Command "Write-Host 'Branch = [' -NoNewline; Write-Host '$b' -ForegroundColor Magenta -NoNewline; Write-Host '] ID=[' -NoNewline; Write-Host '$i' -ForegroundColor Yellow -NoNewline; Write-Host '] Commit=[' -NoNewline; Write-Host '$c' -ForegroundColor Green -NoNewline; Write-Host \"]  $d\""
}

check_workspace_before_direct_action() {
    local WORKSPACE_CHANGED=$(git status --porcelain 2>/dev/null | grep -v "null")
    
    if [ -n "$WORKSPACE_CHANGED" ]; then
        powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host -ForegroundColor White 'Sie haben ungesicherte Änderungen im Workspace!'"
        echo "1) Ja (Trotzdem wechseln)"
        echo "2) Nein nicht wechseln und Status anzeigen [git status]"
        powershell -Command "Write-Host '3) Abbrechen' -ForegroundColor Red"
        
        read -p "Auswahl (1-3): " STATUS_OPT
        
        if [ "$STATUS_OPT" = "1" ]; then
            FORCE_OPTION="-f"
        elif [ "$STATUS_OPT" = "2" ]; then
            git status
            exit 0
        else
            powershell -Command "Write-Host 'Wechsel abgebrochen. Änderungen nicht gesichert.' -ForegroundColor Cyan"
            git branch
            exit 0
        fi
    fi
}

# MAIN EXECUTION
if [ -z "$1" ]; then
    # Wenn kein Argument übergeben wurde, starte das interaktive Menü
    bash "$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh"
else
    # 1. ABFANG-LOGIK: Prüft explizit auf den Datei-Checkout (enthält '--')
    if [[ "$*" =~ "--" ]]; then
        
        # Nutzen der exakten Variablen-Positionen (Unfehlbar getrennt!)
        SRC_PART="$1"
        FILE_PART="$3"
        
        # Bereinigt Leerzeichen und Windows-Steuerzeichen
        SRC_PART=$(echo "$SRC_PART" | tr -d '\r' | xargs)
        FILE_PART=$(echo "$FILE_PART" | tr -d '\r' | xargs)

        # Typ-Erkennung und Zuweisung der Farben für den ECHTEN Namen
        if [ -z "$SRC_PART" ] || [ "$SRC_PART" = "--" ]; then
            SRC_PART="HEAD"
            SRC_TYPE="HEAD"
            SRC_COLOR="Red"
            if [ "$1" = "--" ]; then FILE_PART="$2"; fi
        elif git show-ref --verify --quiet "refs/heads/$SRC_PART"; then
            SRC_TYPE="Branch"
            SRC_COLOR="Magenta"
        elif [[ "$SRC_PART" =~ ^[0-9a-f]{7,40}$ ]]; then
            SRC_TYPE="Commit-ID"
            SRC_COLOR="Yellow"
        elif [ "$SRC_PART" = "HEAD" ] || [[ "$SRC_PART" == HEAD* ]]; then
            SRC_TYPE="HEAD"
            SRC_COLOR="Red"
        else
            powershell -Command "Write-Host 'FEHLER: ' -ForegroundColor Red -NoNewline; Write-Host 'Die Quelle (Branch/Commit) [' -NoNewline; Write-Host '$SRC_PART' -ForegroundColor Red -NoNewline; Write-Host '] existiert nicht im Repository!' -ForegroundColor White"
            git br
            exit 1
        fi

        # Wenn der Pfad ein Punkt ist, wird das Wort "alle" genutzt, sonst der Dateiname
        if [ "$FILE_PART" = "." ] || [ -z "$FILE_PART" ]; then
            IS_ALL_FILES=true
            DISPLAY_FILE="alle"
        else
            IS_ALL_FILES=false
            DISPLAY_FILE="$FILE_PART"
        fi

        # Existenzprüfung der Datei in der Quelle (außer bei "alle")
        if [ "$IS_ALL_FILES" = false ]; then
            git cat-file -e "${SRC_PART}:${FILE_PART}" >/dev/null 2>&1
            if [ $? -ne 0 ]; then
                powershell -Command "Write-Host 'FEHLER: ' -ForegroundColor Red -NoNewline; Write-Host 'Die Datei [' -NoNewline; Write-Host '$FILE_PART' -ForegroundColor Yellow -NoNewline; Write-Host '] existiert nicht in $SRC_TYPE [' -NoNewline; Write-Host '$SRC_PART' -ForegroundColor $SRC_COLOR -NoNewline; Write-Host ']!' -ForegroundColor White"
                exit 1
            fi
        fi

        # ZEILE 1: Typ bleibt fest Magenta, der Inhalt bekommt die dynamische Wunschfarbe (Grün, Gelb oder Rot)
        powershell -Command "Write-Host '(Quelle) ' -NoNewline; Write-Host '$SRC_TYPE' -ForegroundColor $SRC_COLOR -NoNewline; Write-Host ' [' -NoNewline; Write-Host '$SRC_PART' -ForegroundColor White -NoNewline; Write-Host '] Datei [' -NoNewline; Write-Host '$DISPLAY_FILE' -ForegroundColor Yellow -NoNewline; Write-Host ']'"
        
        # Prüfung ob die Datei lokal existiert, um unnötige Warnungen zu vermeiden
        SHOW_WARNING=false
        if [ "$IS_ALL_FILES" = true ]; then
            SHOW_WARNING=true
        else
            if [ -f "$FILE_PART" ] || [ -d "$FILE_PART" ]; then
                SHOW_WARNING=true
            fi
        fi

        if [ "$SHOW_WARNING" = true ]; then
            # ZEILE 2: Nur das Wort WARNUNG in Rot, der Rest in Weiß
            powershell -Command "Write-Host 'WARNUNG: ' -ForegroundColor Red -NoNewline; Write-Host 'Sie sind im Begriff, lokale Dateien/Ordner zu ÜBERSCHREIBEN!' -ForegroundColor White"
            
            # ZEILE 3: Die Abfrage
            read -p "Möchten Sie die betroffenen lokalen Daten wirklich überschreiben? (j/n): " CONFIRM
            CONFIRM=$(echo "$CONFIRM" | tr -d '\r')

            if [[ ! "$CONFIRM" =~ ^[jJ] ]]; then
                powershell -Command "Write-Host 'Vorgang abgebrochen. Es wurde keine Datei verändert.' -ForegroundColor Cyan"
                exit 0
            fi
        else
            powershell -Command "Write-Host 'HINWEIS: Datei existiert lokal nicht. Wird neu erstellt.' -ForegroundColor Cyan"
        fi
    else
        # 2. STANDARD-PRÜFUNG: Normaler Branch-Wechsel ohne Datei-Pfadangabe
        if [[ ! "$1" =~ ^- ]]; then
            FORCE_OPTION=""
            check_workspace_before_direct_action
        fi
    fi

    # Ausführung des tatsächlichen Git-Befehls
    powershell -Command "Write-Host '[git checkout $@ ausgeführt]' -ForegroundColor Cyan"
    git checkout $FORCE_OPTION --quiet "$@" > /dev/null 2>&1
    print_status_header
    git branch
fi
