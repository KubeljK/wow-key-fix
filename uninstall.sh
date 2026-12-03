#!/bin/bash
# Removes wow-key-fix and clears its key remap.
#
#   curl -fsSL https://raw.githubusercontent.com/KubeljK/wow-key-fix/main/uninstall.sh | bash
launchctl bootout "gui/$(id -u)/local.wowkeyfix" 2>/dev/null || true
hidutil property --set '{"UserKeyMapping":[]}' >/dev/null
rm -f "$HOME/Library/LaunchAgents/local.wowkeyfix.plist"
rm -rf "$HOME/Library/Application Support/WowKeyFix"
rm -f "$HOME/Library/Logs/wow-key-fix.log"
echo "wow-key-fix removed."
