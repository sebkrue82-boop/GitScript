#!/bin/bash
# ==============================================================================
# Script:      sh/git-sh-init.sh
# Memo:        Zusatz-Zentraldatei für Initialisierungen (git neu)
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================

# Findet die git-env.sh dynamisch aus dem Unterordner heraus
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/../git-env.sh" ]; then
    source "$SCRIPT_DIR/../git-env.sh"
fi

# 1. SCHRITT: Master-Pfad sicher definieren
MASTER_FILE="$CENTRAL_SCRIPT_DIR/git-temp/gitignore.txt"

# [TEST-ANZEIGE]: Zeigt den gesuchten Pfad im Terminal an. 
# (Du kannst die folgende Zeile später einfach mit # auskommentieren)
echo "Suche Master-Vorlage unter: $MASTER_FILE"

# 2. SCHRITT: Prüfen, ob die Master-Textvorlage existiert
if [ ! -f "$MASTER_FILE" ]; then
    echo "❌ Status: Datei NICHT gefunden!"
    powershell -Command "Write-Host '❌ FEHLER: ' -ForegroundColor Red -NoNewline; Write-Host 'Master-Vorlage gitignore.txt wurde im Temp-Ordner nicht gefunden!' -ForegroundColor White"
    exit 1
else
    echo "🔍 Status: Datei erfolgreich gefunden!"
fi

# 3. SCHRITT: Git vor Ort initialisieren
git init

# 4. SCHRITT: Falls vorhanden, die alte .gitignore mit Zeitstempel sichern
if [ -f .gitignore ]; then
    ZEIT=$(date +%Y%m%d-%H%M%S)
    mv .gitignore "[${ZEIT}] [gitignore].txt"
    powershell -Command "Write-Host '📦 Bestehende .gitignore gesichert als: ' -ForegroundColor Yellow -NoNewline; Write-Host '[${ZEIT}] [gitignore].txt' -ForegroundColor White"
fi

# 5. SCHRITT: Vorlage reinkopieren und Erfolg melden
cp "$MASTER_FILE" ./.gitignore
powershell -Command "Write-Host '✔ [.gitignore-Vorlage] ' -ForegroundColor Green -NoNewline; Write-Host 'erfolgreich reinkopiert!' -ForegroundColor White"
