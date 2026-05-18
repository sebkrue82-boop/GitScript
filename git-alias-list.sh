#!/bin/bash
# ==============================================================================
# Script:      git-alias-list.sh
# Memo:        Alias-Tabellen-Skript
# Author:      Sebastian <Sebastian@kruedewagen.de>
# Status:      Freie Software / Ohne Lizenzbeschränkung
# ==============================================================================

# Findet die git-env.sh dynamisch im selben Ordner wie dieses Skript
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
if [ -f "$SCRIPT_DIR/git-env.sh" ]; then
    source "$SCRIPT_DIR/git-env.sh"
fi

# Vorab-Aktion in Cyan ausgeben
powershell -Command "Write-Host '[git log ausgeführt]' -ForegroundColor Cyan"
echo "Alias Git-Befehle"

# Führt die gesamte Tabelle in einem einzigen, optimierten PowerShell-Block aus
powershell -Command "
\$a = @(
    @('ch', '[checkout]', '- Shortcuts'),
    @('sw', '[switch]', '- Shortcuts'),
    @('st', '[status]', '- verbesserter Status mit Branch und Commit'),
    @('aa', '[add]', '- add -A und dann verbesserter Status'),
    '-------------------------------------------------------------------------',
    @('cm', '[commit]', '- verbesserter Commit mit (cm = mit -m // cm -m // cm -am)'),
    @('acm', '[commit]', '- [add -A] + [Commit -m \"\"] + verbessertem Text'),
    @('cm-ned', '[commit]', '- [add -A] + [amend --no-edit] bei Löschungen/Änderungen'),
    @('amend', '[commit]', '- verbesserter Commit --amend mit Text-Hiltestellung'),
    '-------------------------------------------------------------------------',
    @('lg', '[log]', '- Übersicht Commits mit Alter und Ersteller'),
    @('ls', '[log]', '- Übersicht Commits mit Datum und Ersteller'),
    @('lo', '[log]', '- log --oneline verbesserte Darstellung'),
    @('last', '[log]', '- verbesserte Ansicht letzter Commit [log -1 HEAD]'),
    @('DataTree', '[ls-tree]', '- list von Dateien von Branches oder IDs [ls-tree --name-only]'),
    '-------------------------------------------------------------------------',
    @('br', '[branch]', '- Shortcuts'),
    @('b', '[branch]', '- Anzeigen der Branches nach Datum sortiert'),
    @('gone', '[branch]', '- Remove gone branches (no longer on remote)'),
    @('me', '[merge]', '- Interaktives Merge-Menü mit Konflikt-Assistent'),
    '-------------------------------------------------------------------------',
    @('back', '[reset]', '- Soft reset letzter Commit [reset --soft HEAD~1]'),
    @('alias', '[skript]', '- Liste der Aliase anzeigen'),
    @('go-con', '[bash]', '- Interaktives Konfigurations-Menü ändert die [.gitconfig]'),
    @('ed', '[skript]', '- Alle externen Skripte im Editor öffnen')
);

foreach (\$row in \$a) {
    if (\$row -is [string]) {
        Write-Output \$row
    } else {
        \$val1 = \$row[0];
        \$val2 = \$row[1];
        \$val3 = \$row[2];

        \$col1 = \$val1.PadRight(12);
        \$col2 = \$val2.PadRight(12);
        \$col3 = \$val3;
        
        Write-Host '  ' -NoNewline;
        Write-Host \$col1 -ForegroundColor Yellow -NoNewline;
        Write-Host \$col2 -NoNewline;
        Write-Host \$col3
    }
}
"
