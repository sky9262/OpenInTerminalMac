#!/bin/bash
set -euo pipefail

APP_NAME="OpenInTerminal"
APP_BUNDLE="OpenInTerminal.app"
APP_BUNDLE_ID="wang.jianing.app.OpenInTerminal"
FINDER_EXTENSION_ID="wang.jianing.app.OpenInTerminal.OpenInTerminalFinderExtension"
REPO_API="https://api.github.com/repos/Ji4n1ng/OpenInTerminal/releases/latest"
INSTALL_DIR="/Applications"
TMP_DIR="$(mktemp -d)"
LOG_FILE="$TMP_DIR/install-openinterminal.log"

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

say_step() {
  printf '\n==> %s\n' "$1"
}

fail() {
  printf '\nERROR: %s\n' "$1" >&2
  printf 'Log file: %s\n' "$LOG_FILE" >&2
  read -r -p "Press Enter to close..." _ || true
  exit 1
}

say_step "Installing $APP_NAME Finder shortcut"
printf 'This script downloads the official latest release from GitHub:\n%s\n\n' "https://github.com/Ji4n1ng/OpenInTerminal"

if ! command -v curl >/dev/null 2>&1; then
  fail "curl is not available on this Mac."
fi
if ! command -v ditto >/dev/null 2>&1; then
  fail "ditto is not available on this Mac."
fi

say_step "Finding latest release"
LATEST_JSON="$TMP_DIR/latest.json"
curl -fL --connect-timeout 20 --retry 3 -o "$LATEST_JSON" "$REPO_API" >>"$LOG_FILE" 2>&1 || fail "Could not reach GitHub release API."

DOWNLOAD_URL="$(/usr/bin/python3 - "$LATEST_JSON" <<'PY'
import json, sys
with open(sys.argv[1], 'r', encoding='utf-8') as f:
    data=json.load(f)
for asset in data.get('assets', []):
    name=asset.get('name','')
    url=asset.get('browser_download_url','')
    if name == 'OpenInTerminal.zip' and url:
        print(url)
        break
PY
)"

if [[ -z "$DOWNLOAD_URL" ]]; then
  fail "Could not find OpenInTerminal.zip in latest GitHub release."
fi
printf 'Download URL: %s\n' "$DOWNLOAD_URL"

say_step "Downloading app zip"
ZIP_FILE="$TMP_DIR/OpenInTerminal.zip"
curl -fL --connect-timeout 20 --retry 3 -o "$ZIP_FILE" "$DOWNLOAD_URL" >>"$LOG_FILE" 2>&1 || fail "Download failed."

say_step "Extracting"
EXTRACT_DIR="$TMP_DIR/extracted"
mkdir -p "$EXTRACT_DIR"
ditto -x -k "$ZIP_FILE" "$EXTRACT_DIR" >>"$LOG_FILE" 2>&1 || fail "Could not unzip the downloaded file."

FOUND_APP="$(/usr/bin/find "$EXTRACT_DIR" -maxdepth 3 -name "$APP_BUNDLE" -type d | /usr/bin/head -n 1)"
if [[ -z "$FOUND_APP" || ! -d "$FOUND_APP" ]]; then
  fail "OpenInTerminal.app was not found inside the downloaded zip."
fi

say_step "Checking app signature"
if command -v codesign >/dev/null 2>&1; then
  codesign --verify --deep --strict "$FOUND_APP" >>"$LOG_FILE" 2>&1 || printf 'Warning: strict codesign verification did not fully pass. Continuing, but macOS Gatekeeper may ask for confirmation.\n'
  codesign -dv "$FOUND_APP" 2>&1 | sed 's/^/  /' || true
fi

say_step "Installing into /Applications"
if [[ -d "$INSTALL_DIR/$APP_BUNDLE" ]]; then
  printf 'Existing %s found. Replacing it.\n' "$INSTALL_DIR/$APP_BUNDLE"
  rm -rf "$INSTALL_DIR/$APP_BUNDLE" 2>>"$LOG_FILE" || {
    printf 'Admin permission is needed to replace the existing app. macOS may ask for the password.\n'
    osascript -e "do shell script \"rm -rf '/Applications/OpenInTerminal.app'\" with administrator privileges" >>"$LOG_FILE" 2>&1 || fail "Could not remove existing app from /Applications."
  }
fi

cp -R "$FOUND_APP" "$INSTALL_DIR/" 2>>"$LOG_FILE" || {
  printf 'Admin permission is needed to copy into /Applications. macOS may ask for the password.\n'
  osascript -e "do shell script \"cp -R '$FOUND_APP' '/Applications/'\" with administrator privileges" >>"$LOG_FILE" 2>&1 || fail "Could not copy app into /Applications."
}

say_step "Removing quarantine flag if present"
xattr -dr com.apple.quarantine "$INSTALL_DIR/$APP_BUNDLE" 2>/dev/null || true

say_step "Launching app once"
open "$INSTALL_DIR/$APP_BUNDLE" || fail "Installed app, but could not launch it."
sleep 2

say_step "Trying to enable Finder extension"
/usr/bin/pluginkit -e use -i "$FINDER_EXTENSION_ID" >>"$LOG_FILE" 2>&1 || true
/usr/bin/pluginkit -m -A | grep -F "$FINDER_EXTENSION_ID" || true

say_step "Restarting Finder"
killall Finder >/dev/null 2>&1 || true

cat <<'EOF'

DONE.

If the icon does not appear in Finder automatically:
1. Open System Settings
2. Privacy & Security
3. Extensions
4. Finder Extensions
5. Enable OpenInTerminal
6. Restart Finder, or run: killall Finder

If you want the button in Finder toolbar:
1. Open any Finder window
2. Right-click the toolbar
3. Click Customize Toolbar
4. Drag the OpenInTerminal icon into the toolbar

EOF

osascript -e 'display dialog "OpenInTerminal is installed. If the Finder icon is not visible, enable OpenInTerminal under System Settings → Privacy & Security → Extensions → Finder Extensions." buttons {"OK"} default button "OK"' >/dev/null 2>&1 || true

read -r -p "Press Enter to close..." _ || true
