#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

HELPER=com.pedroentringer.tampafechada.helper
PRODUCTS=build/Build/Products/Release
APP="/Applications/Tampa Fechada.app"

xcodebuild -project TampaFechada.xcodeproj -scheme "Tampa Fechada" -configuration Release -derivedDataPath build -quiet build

echo "A senha de administrador é usada para instalar o helper."
sudo install -d -o root -g wheel -m 755 /Library/PrivilegedHelperTools
sudo install -o root -g wheel -m 755 "$PRODUCTS/$HELPER" "/Library/PrivilegedHelperTools/$HELPER"
sudo install -o root -g wheel -m 644 "Config/$HELPER.plist" "/Library/LaunchDaemons/$HELPER.plist"

if sudo launchctl print "system/$HELPER" >/dev/null 2>&1; then
  sudo launchctl bootout --wait "system/$HELPER"
fi
sudo launchctl bootstrap system "/Library/LaunchDaemons/$HELPER.plist"

rm -rf "$APP"
ditto "$PRODUCTS/Tampa Fechada.app" "$APP"
rm -rf "$PRODUCTS/Tampa Fechada.app" "$PRODUCTS/Controle.appex"
open "$APP"

echo "Pronto. Abra a Central de Controle > Editar Controles e procure por \"Tampa fechada\"."
