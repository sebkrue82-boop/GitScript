#!/bin/bash
# ==============================================================================
# Script:      git-sh-edit.sh
# Memo:        Dieses Bearbeitungs-Skript
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Setzt das zentrale Skript-Verzeichnis aus der globalen Git-Konfiguration
CENTRAL_SCRIPT_DIR=$(git config --global export.scriptdir)


# Globale Zuweisungen für Editoren-Programme (Windows 10 Standard-Pfade)
export NOTEPAD_BIN="notepad.exe"
export VSCODE_BIN="$LOCALAPPDATA/Programs/Microsoft VS Code/Code.exe"

# Fallback-Schutz: Falls VS Code an einem untypischen Ort installiert ist
if [ ! -f "$VSCODE_BIN" ]; then
    export VSCODE_BIN="code"
fi


# ANDOCK-LOGIK: Übersetzt Windows-Pfadvariablen in Bash-Pfade (falls nötig)
if [ -n "$CENTRAL_SCRIPT_DIR" ]; then
    CENTRAL_SCRIPT_DIR=$(cygpath -u "$CENTRAL_SCRIPT_DIR")
fi

if [ -n "$VSCODE_BIN" ] && [[ "$VSCODE_BIN" == *":"* || "$VSCODE_BIN" == *"\\"* ]]; then
    VSCODE_BIN=$(cygpath -u "$VSCODE_BIN")
fi


# Native Bash-Farben für Windows Git Bash
CYAN='\033[0;36m'
RED='\033[0;31m'
GREEN='\033[0;32m'
BOLD='\033[1m'
NC='\033[0m'

# Funktion zum schnellen Extrahieren eines Memos
get_memo() {
    local file="$1"
    if [ -f "$file" ]; then
        local memo=$(grep -m 1 -E "^#[[:space:]]*Memo:" "$file" | sed -E 's/^#[[:space:]]*Memo:[[:space:]]*//')
        echo "$memo"
    else
        echo ""
    fi
}

# Funktion zum Zeichnen der mehrspaltigen Tabelle (Läuft stabil mit 12+ Dateien)
draw_multicolumn_table() {
    clear
    printf "${CYAN}[git script-edit läuft...]${NC}\n"
    echo "Welches Skript möchten Sie öffnen?"
    echo "--------------------------------------------------------------------------------------------------------------------------------------------"

    # Neues, dynamisches Zeilen-Layout für unendlich viele Dateien
    # Neues, absolut synchrones Zeilen-Layout mit festen Spaltenbreiten
    for ((i=0; i<total_files; i+=2)); do
        # 1. LINKE SEITE VORBEREITEN
        nr_l=$((i + 1))
        name_l="${FILE_NAMES[$i]}"
        memo_l="${FILE_MEMOS[$i]}"
        if [ "$name_l" = ".gitconfig" ]; then name_l="[.gitconfig]"; fi

        # 2. RECHTE SEITE VORBEREITEN
        idx_r=$((i + 1))
        nr_r=""
        name_r=""
        memo_r=""
        
        if [ $idx_r -lt $total_files ]; then
            nr_r=$((idx_r + 1))
            name_r="${FILE_NAMES[$idx_r]}"
            memo_r="${FILE_MEMOS[$idx_r]}"
            if [ "$name_r" = ".gitconfig" ]; then name_r="[.gitconfig]"; fi
        fi

        # 3. DIE EXAKTE AUSGABE (Garantiert immer gerade, egal wie lang der Name ist)
        # Aufbau: [Nr] Name_L (32 Zeichen) Memo_L (45 Zeichen) || [Nr] Name_R (32 Zeichen) Memo_R (verbleibend)
        if [ -n "$name_r" ]; then
            printf "[${BOLD}%2d${NC}] %-32s %-45s || [${BOLD}%2d${NC}] %-32s %s\n" \
                "$nr_l" "$name_l" "$memo_l" "$nr_r" "$name_r" "$memo_r"
        else
            # Einzeiliges Zeilenende falls die Gesamtanzahl ungerade ist (wie bei deiner 21)
            printf "[${BOLD}%2d${NC}] %-32s %-45s ||\n" \
                "$nr_l" "$name_l" "$memo_l"
        fi
    done


    echo "--------------------------------------------------------------------------------------------------------------------------------------------"
    # Deine exakt gemerkten Systemoptionen und Formatierungen am Ende
    printf "[${BOLD}%2d${NC}] %-25s | %s\n" "$opt_all" "[ALLE DATEIEN]" "Öffnet alle Skripte & beendet das Menü"
    printf "[${BOLD}%2d${NC}] %-25s | %s\n" "$opt_switch" "[SOFTWARE WECHSELN]" "Zurück zur Software-Auswahl"
    printf "${RED}[${BOLD}%2d${NC}${RED}] %-25s${NC} | ${RED}bricht das Script ab${NC}\n" "$opt_cancel" "Abbrechen"
    echo ""
}

# ÄUẞERE SCHLEIFE: Software-Auswahl
while true; do
    clear
    printf "${CYAN}[git script-edit ausgeführt]${NC}\n"
    echo "Mit welcher Software möchten Sie arbeiten?"

    SOFT_NAMES=()
    SOFT_DESCS=()
    SOFT_BINS=()
    SOFT_ARGS=()

    if [ -n "$NOTEPAD_BIN" ]; then
        SOFT_NAMES+=("Notepad")
        SOFT_DESCS+=("(Standard Windows Editor)")
        SOFT_BINS+=("$NOTEPAD_BIN")
        SOFT_ARGS+=("")
    fi

    if [ -n "$VSCODE_BIN" ]; then
        SOFT_NAMES+=("VS Code")
        SOFT_DESCS+=("(Visual Studio Code im selben Fenster)")
        SOFT_BINS+=("$VSCODE_BIN")
        SOFT_ARGS+=("-r")

        SOFT_NAMES+=("VS Code")
        SOFT_DESCS+=("(Visual Studio Code im neuen Fenster)")
        SOFT_BINS+=("$VSCODE_BIN")
        SOFT_ARGS+=("-n")
    fi

    total_soft=${#SOFT_NAMES[@]}
    for ((s=0; s<total_soft; s++)); do
        printf "  %d) [%-8s]   %s\n" "$((s+1))" "${SOFT_NAMES[$s]}" "${SOFT_DESCS[$s]}"
    done

    soft_cancel=$((total_soft + 1))
    printf "${RED}  %d) Abbrechen${NC}\n" "$soft_cancel"

    read -p "Auswahl (1-$soft_cancel): " SOFT_OPT
    SOFT_OPT=$(echo "$SOFT_OPT" | tr -d '\r')

    if [[ ! "$SOFT_OPT" =~ ^[0-9]+$ ]] || [ "$SOFT_OPT" -lt 1 ] || [ "$SOFT_OPT" -gt "$soft_cancel" ]; then
        printf "${RED}Ungültige Auswahl. Abgebrochen.${NC}\n"
        exit 1
    fi

    if [ "$SOFT_OPT" = "4" ] || [ "$SOFT_OPT" -eq "$soft_cancel" ]; then
        clear
        printf "${CYAN}Abgebrochen.${NC}\n"
        exit 0
    fi

    soft_idx=$((SOFT_OPT - 1))
    SELECTED_BIN="${SOFT_BINS[$soft_idx]}"
    SELECTED_ARG="${SOFT_ARGS[$soft_idx]}"
    SELECTED_NAME="${SOFT_NAMES[$soft_idx]}"

    # =========================================================================
    # ZWISCHENSCHRITT: LADE-MELDUNG ANZEIGEN
    # =========================================================================
    clear
    printf "${CYAN}[git script-edit läuft...]${NC}\n"
    echo "laden Daten ...."

    FILE_NAMES=()
    FILE_PATHS=()
    FILE_MEMOS=()

    # 1. Hauptordner einlesen (.gitconfig zuerst)
    if [ -f "$CENTRAL_SCRIPT_DIR/.gitconfig" ]; then
        FILE_NAMES+=(".gitconfig")
        FILE_PATHS+=("$CENTRAL_SCRIPT_DIR/.gitconfig")
    fi

    # Alle .sh-Skripte aus dem Hauptordner holen
    if [ -d "$CENTRAL_SCRIPT_DIR" ]; then
        while IFS= read -r -d '' file; do
            [ -z "$file" ] && continue
            FILE_NAMES+=($(basename "$file"))
            FILE_PATHS+=("$file")
        done < <(find "$CENTRAL_SCRIPT_DIR" -maxdepth 1 -type f -name "*.sh" -print0 | sort -z)
    fi

    # 2. Zusatzordner (sh/) einlesen
    if [ -d "$CENTRAL_SCRIPT_DIR/sh" ]; then
        while IFS= read -r -d '' file; do
            [ -z "$file" ] && continue
            FILE_NAMES+=("sh/$(basename "$file")")
            FILE_PATHS+=("$file")
        done < <(find "$CENTRAL_SCRIPT_DIR/sh" -maxdepth 1 -type f -name "*.sh" -print0 | sort -z)
    fi

    # 3. Vorlagenordner (git-temp/) einlesen (Erfasst txt- und sh-Dateien)
    if [ -d "$CENTRAL_SCRIPT_DIR/git-temp" ]; then
        while IFS= read -r -d '' file; do
            [ -z "$file" ] && continue
            FILE_NAMES+=("git-temp/$(basename "$file")")
            FILE_PATHS+=("$file")
        done < <(find "$CENTRAL_SCRIPT_DIR/git-temp" -maxdepth 1 -type f \( -name "*.txt" -o -name "*.sh" -o -name ".*" \) -print0 | sort -z)
    fi


    total_files=${#FILE_NAMES[@]}
    opt_all=$((total_files + 1))
    opt_switch=$((total_files + 2))
    opt_cancel=$((total_files + 3))

    # Memos gezielt einlesen
    for ((m=0; m<total_files; m++)); do
        FILE_MEMOS[$m]=$(get_memo "${FILE_PATHS[$m]}")
    done

    # Korrekter Aufruf der geänderten Tabellenfunktion
    draw_multicolumn_table

    # INNERE SCHLEIFE: Wartet statisch auf die Eingabe des Nutzers
    while true; do
        read -p "Auswahl (1-$opt_cancel): " FILE_OPT
        FILE_OPT=$(echo "$FILE_OPT" | tr -d '\r')

        if [[ ! "$FILE_OPT" =~ ^[0-9]+$ ]] || [ "$FILE_OPT" -lt 1 ] || [ "$FILE_OPT" -gt "$opt_cancel" ]; then
            printf "${RED}Ungültige Auswahl. Abgebrochen.${NC}\n"
            exit 1
        fi

        if [ "$FILE_OPT" -eq "$opt_cancel" ]; then
            clear
            printf "${CYAN}Menü beendet.${NC}\n"
            exit 0
        fi

        if [ "$FILE_OPT" -eq "$opt_switch" ]; then
            break 
        fi

        # Ziel-Dateien sammeln
        TARGET_PATHS=()
        if [ "$FILE_OPT" -eq "$opt_all" ]; then
            for p in "${FILE_PATHS[@]}"; do TARGET_PATHS+=("$p"); done
        else
            target_idx=$((FILE_OPT - 1))
            TARGET_PATHS+=("${FILE_PATHS[$target_idx]}")
        fi

        # KORRIGIERTE ÖFFNEN-LOGIK (Unterscheidung Notepad vs. VS Code)
        if [ "$SELECTED_NAME" = "Notepad" ]; then
            for path in "${TARGET_PATHS[@]}"; do
                "$SELECTED_BIN" "$path" &
                sleep 0.2
            done
        else
            if [ -n "$SELECTED_ARG" ]; then
                "$SELECTED_BIN" "$SELECTED_ARG" "${TARGET_PATHS[@]}" &
            else
                "$SELECTED_BIN" "${TARGET_PATHS[@]}" &
            fi
        fi

        if [ "$FILE_OPT" -eq "$opt_all" ]; then
            printf "${GREEN}Alle Dateien übergeben. Menü beendet.${NC}\n"
            exit 0
        fi
        
        draw_multicolumn_table
    done
done
