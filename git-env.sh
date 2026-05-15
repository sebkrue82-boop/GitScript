#!/bin/bash
# =========================================================================
# GLOBAL ENVIRONMENTAL FALLBACK (ZENTRALE PFAD-PFLEGE)
# =========================================================================

# 1. DEIN ZENTRALER SKRIPT-ORDNER (Nutze $USERPROFILE statt Sebastian)
# export sorgt dafür, dass alle Unter-Skripte (wie git-delete-branch.sh) 
# den Pfad automatisch erben, ohne dass er dort hardcodiert sein muss.
export CENTRAL_SCRIPT_DIR="$USERPROFILE/git-script"

# 2. DEIN VS-CODE STANDARDPFAD
export VSCODE_BIN="$LOCALAPPDATA/Programs/Microsoft VS Code/Code.exe"

# Fallback-Schutz: Falls VS Code an dem obigen Ort nicht gefunden wird
if [ ! -f "$VSCODE_BIN" ]; then
    export VSCODE_BIN="code"
fi

# =========================================================================
