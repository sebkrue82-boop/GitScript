#!/bin/bash
# ==============================================================================
# Script:      git-env.sh
# Memo:        Globale Pfad-Brücke
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================


# 1. DEIN ZENTRALER SKRIPT-ORDNER (NUR HIER WIRD BEI BEDARF ANGEPASST!)
export CENTRAL_SCRIPT_DIR="$USERPROFILE/git-script"

# AUTOMATISCHER ABGLEICH: Schreibt den obigen Pfad direkt in das Git-System,
# falls er dort noch nicht eingetragen ist. Das repariert die Aliase vollautomatisch.
if [ "$(git config --global export.scriptdir)" != "$CENTRAL_SCRIPT_DIR" ]; then
    git config --global export.scriptdir "$CENTRAL_SCRIPT_DIR"
fi

# 2. EDITOREN-PROGRAMME
export NOTEPAD_BIN="notepad.exe"
export VSCODE_BIN="$LOCALAPPDATA/Programs/Microsoft VS Code/Code.exe"

# Fallback-Schutz: Falls VS Code nicht am Standardort liegt
if [ ! -f "$VSCODE_BIN" ]; then
    export VSCODE_BIN="code"
fi

# =========================================================================
