#!/bin/bash
set -euo pipefail

HELPER=com.pedroentringer.tampafechada.helper

sudo pmset -a disablesleep 0
if sudo launchctl print "system/$HELPER" >/dev/null 2>&1; then
  sudo launchctl bootout --wait "system/$HELPER"
fi
sudo rm -f "/Library/LaunchDaemons/$HELPER.plist" "/Library/PrivilegedHelperTools/$HELPER"
rm -rf "/Applications/Tampa Fechada.app"

echo "Removido. O Mac voltou a dormir com a tampa fechada."
