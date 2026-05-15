#!/bin/bash

# Lädt alle zentralen Pfade und Systemvariablen (inklusive VSCODE_BIN)
if [ -f "$USERPROFILE/git-script/git-env.sh" ]; then
    source "$USERPROFILE/git-script/git-env.sh"
fi

# Absicherung, falls das Skript ohne Git-Umgebung gestartet wurde
if [ -z "$CENTRAL_SCRIPT_DIR" ]; then
    CENTRAL_SCRIPT_DIR="$USERPROFILE/git-script"
fi
if [ -z "$VSCODE_BIN" ]; then
    VSCODE_BIN="code"
fi

# Funktion zum physischen Öffnen der gewählten Datei(en) im Hintergrund
open_with_software() {
    local file="$1"
    if [ "$SOFT_OPT" = "1" ]; then
        if [ "$file" = "ALL" ]; then
            notepad "$CENTRAL_SCRIPT_DIR/.gitconfig" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-main.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-main2.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-env.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-alias-list.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-switch.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-switch-branch.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-rename-branch.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-detach-branch.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh" & sleep 0.4
            notepad "$CENTRAL_SCRIPT_DIR/git-open-all.sh" &
        else
            notepad "$file" &
        fi
    elif [ "$SOFT_OPT" = "2" ]; then
        if [ "$file" = "ALL" ]; then
            "$VSCODE_BIN" -r "$CENTRAL_SCRIPT_DIR/.gitconfig" "$CENTRAL_SCRIPT_DIR/git-main.sh" "$CENTRAL_SCRIPT_DIR/git-main2.sh" "$CENTRAL_SCRIPT_DIR/git-env.sh" "$CENTRAL_SCRIPT_DIR/git-alias-list.sh" "$CENTRAL_SCRIPT_DIR/git-switch.sh" "$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh" "$CENTRAL_SCRIPT_DIR/git-switch-branch.sh" "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$CENTRAL_SCRIPT_DIR/git-rename-branch.sh" "$CENTRAL_SCRIPT_DIR/git-detach-branch.sh" "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh" "$CENTRAL_SCRIPT_DIR/git-open-all.sh"
        else
            "$VSCODE_BIN" -r "$file"
        fi
    elif [ "$SOFT_OPT" = "3" ]; then
        if [ "$file" = "ALL" ]; then
            "$VSCODE_BIN" -n "$CENTRAL_SCRIPT_DIR/.gitconfig" "$CENTRAL_SCRIPT_DIR/git-main.sh" "$CENTRAL_SCRIPT_DIR/git-main2.sh" "$CENTRAL_SCRIPT_DIR/git-env.sh" "$CENTRAL_SCRIPT_DIR/git-alias-list.sh" "$CENTRAL_SCRIPT_DIR/git-switch.sh" "$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh" "$CENTRAL_SCRIPT_DIR/git-switch-branch.sh" "$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" "$CENTRAL_SCRIPT_DIR/git-rename-branch.sh" "$CENTRAL_SCRIPT_DIR/git-detach-branch.sh" "$CENTRAL_SCRIPT_DIR/git-merge-branch.sh" "$CENTRAL_SCRIPT_DIR/git-open-all.sh"
        else
            "$VSCODE_BIN" -n "$file"
        fi
    fi
}

# ÄUẞERE SCHLEIFE: Steuert die Software-Auswahl
while true; do
    clear
    powershell -Command "Write-Host '[git script-edit ausgeführt]' -ForegroundColor Cyan"
    echo "Mit welcher Software möchten Sie arbeiten?"

    # SCHRITT 1: Software-Auswahl
    printf "  1) %-12s %s\n" "[Notepad]" "(Standard Windows Editor)"
    printf "  2) %-12s %s\n" "[VS Code]" "(Visual Studio Code im selben Fenster)"
    printf "  3) %-12s %s\n" "[VS Code]" "(Visual Studio Code im neuen Fenster)"
    powershell -Command "Write-Host '  4) Abbrechen' -ForegroundColor Red"

    read -p "Auswahl (1, 2, 3 oder 4): " SOFT_OPT

    if [[ ! "$SOFT_OPT" =~ ^[1-4]$ ]]; then
        powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
        exit 1
    fi

    if [ "$SOFT_OPT" = "4" ]; then
        clear
        powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
        exit 0
    fi

    clear
    powershell -Command "Write-Host '[git script-edit läuft...]' -ForegroundColor Cyan"
    echo "Welches Skript möchten Sie öffnen?"
    printf "  1)  %-25s %s\n" "[.gitconfig]" "(Deine Haupt-Konfigurationsdatei)"
    printf "  2)  %-25s %s\n" "git-main.sh" "(Zentraldatei Teil 1)"
    printf "  3)  %-25s %s\n" "git-main2.sh" "(Zentraldatei Teil 2)"
    printf "  4)  %-25s %s\n" "git-env.sh" "(Globale Pfad-Brücke)"
    printf "  5)  %-25s %s\n" "git-alias-list.sh" "(Alias-Tabellen-Skript)"
    printf "  6)  %-25s %s\n" "git-switch.sh" "(Konfigurations-Umschalter)"
    printf "  7)  %-25s %s\n" "git-checkout-branch.sh" "(Interaktives Checkout-Menü)"
    printf "  8)  %-25s %s\n" "git-switch-branch.sh" "(Interaktives Switch-Menü)"
    printf "  9)  %-25s %s\n" "git-delete-branch.sh" "(Interaktives Lösch-Menü)"
    printf "  10) %-25s %s\n" "git-rename-branch.sh" "(Interaktives Umbenennungs-Menü)"
    printf "  11) %-25s %s\n" "git-detach-branch.sh" "(Interaktives Detach-Menü)"
    printf "  12) %-25s %s\n" "git-merge-branch.sh" "(Interaktives Merge-Menü)"
    printf "  13) %-25s %s\n" "git-open-all.sh" "(Dieses Bearbeitungs-Skript)"
    printf "  14) %-25s %s\n" "[ALLE DATEIEN]" "(Öffnet alle Skripte & beendet das Menü)"
    printf "  15) %-25s %s\n" "[SOFTWARE WECHSELN]" "(Zurück zur Software-Auswahl)"
    powershell -Command "Write-Host '  16) Abbrechen' -ForegroundColor Red"

    # EINMALIGES TEXT-LAYOUT VOR DEM SCHLEIFENSTART
    echo ""

    # INNERE SCHLEIFE: Endlosschleife für die Dateiauswahl
    while true; do
        read -p "Auswahl (1-16): " FILE_OPT

        if [[ ! "$FILE_OPT" =~ ^([1-9]|1[0-6])$ ]]; then
            powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
            exit 1
        fi

        if [ "$FILE_OPT" = "16" ]; then
            clear
            powershell -Command "Write-Host 'Menü beendet.' -ForegroundColor Cyan"
            exit 0
        fi

        if [ "$FILE_OPT" = "15" ]; then
            break
        fi

        case "$FILE_OPT" in
            1)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/.gitconfig" ;;
            2)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-main.sh" ;;
            3)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-main2.sh" ;;
            4)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-env.sh" ;;
            5)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-alias-list.sh" ;;
            6)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-switch.sh" ;;
            7)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-checkout-branch.sh" ;;
            8)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-switch-branch.sh" ;;
            9)  TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-delete-branch.sh" ;;
            10) TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-rename-branch.sh" ;;
            11) TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-detach-branch.sh" ;;
            12) TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-merge-branch.sh" ;;
            13) TARGET_FILE="$CENTRAL_SCRIPT_DIR/git-open-all.sh" ;;
            14) TARGET_FILE="ALL" ;;
        esac

        open_with_software "$TARGET_FILE"

        if [ "$FILE_OPT" = "14" ]; then
            powershell -Command "Write-Host 'Alle Dateien übergeben. Menü beendet.' -ForegroundColor Green"
            exit 0
        fi
        
        sleep 0.2
    done
done
