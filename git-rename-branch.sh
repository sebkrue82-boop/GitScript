#!/bin/bash
# ==============================================================================
# Script:      git-rename-branch.sh
# Memo:        Interaktives Umbenennungs-Menü
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# Alle lokalen Branches in ein Array einlesen
mapfile -t BRANCHES < <(git branch --format='%(refname:short)')
TOTAL_BRANCHES=${#BRANCHES[@]}

if [ $TOTAL_BRANCHES -eq 0 ]; then
    powershell -Command "Write-Host 'Keine Branches zum Umbenennen gefunden.' -ForegroundColor Red"
    exit 1
fi

echo "Welchen Branch möchten Sie umbenennen?"
for i in "${!BRANCHES[@]}"; do
    BR_NAME="${BRANCHES[$i]}"
    # Aktuellen Branch einheitlich in Magenta anzeigen
    if [ "$BR_NAME" = "$(git branch --show-current)" ]; then
        powershell -Command "Write-Host \"$((i+1))) $BR_NAME (aktueller Branch)\" -ForegroundColor green"
    else
        echo "$((i+1))) $BR_NAME"
    fi
done

# Abbrechen-Option in Rot anzeigen
powershell -Command "Write-Host \"$((TOTAL_BRANCHES+1))) Abbrechen\" -ForegroundColor Red"

# Eingabe der Option
read -p "Auswahl (1-$(($TOTAL_BRANCHES+1))): " OPT

# 1. Schritt: Prüfen, ob die Eingabe KEINE Zahl ist -> FEHLER (Rot)
if [[ ! "$OPT" =~ ^[0-9]+$ ]]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
    exit 1
# 2. Schritt: Prüfen, ob es die reguläre Abbrechen-Nummer ist -> ABBRUCH (Cyan)
elif [ "$OPT" -eq "$((TOTAL_BRANCHES+1))" ]; then
    powershell -Command "Write-Host 'Abgebrochen.' -ForegroundColor Cyan"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
    exit 0
# 3. Schritt: Prüfen, ob die Zahl außerhalb der Branch-Liste liegt -> FEHLER (Rot)
elif [ "$OPT" -lt 1 ] || [ "$OPT" -gt "$TOTAL_BRANCHES" ]; then
    powershell -Command "Write-Host 'Ungültige Auswahl. Abgebrochen.' -ForegroundColor Red"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" br
    exit 1
fi

# Ausgewählten Branch ermitteln
TARGET_BR="${BRANCHES[$((OPT-1))]}"

# Zeigt deine formatierte Meldung an (Text weiß, Branch in eckigen Klammern grün)
powershell -Command "Write-Host 'aktueller Branch [' -NoNewline; Write-Host -ForegroundColor Green \"$TARGET_BR\" -NoNewline; Write-Host -ForegroundColor White '] umbenennen in ..'"

# Die Eingabeaufforderung ist gelb, das Tippfeld wird sofort grün eingefärbt
read -e -i "$TARGET_BR" -p $'\e[33mBranch-Name ändern: \e[32m' NEW_BR
echo -ne '\e[0m' # Setzt die Terminalfarbe nach dem Enter sofort wieder auf Standard zurück


# Umbenennung ausführen
if [ -n "$NEW_BR" ] && [ "$NEW_BR" != "$TARGET_BR" ]; then
    git branch -m "$TARGET_BR" "$NEW_BR"
    powershell -Command "Write-Host 'Branch erfolgreich umbenannt' -ForegroundColor cyan"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
    git branch
else
    powershell -Command "Write-Host 'Abgebrochen. Name nicht verändert.' -ForegroundColor Cyan"
    bash "$CENTRAL_SCRIPT_DIR/git-main.sh" st
    git branch
fi
