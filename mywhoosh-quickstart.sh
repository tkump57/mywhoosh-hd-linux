#!/bin/bash
# MyWhoosh HD quick start on Linux via GE-Proton
# Usage: ~/mywhoosh-quickstart.sh

GAME_DIR="$HOME/mywhoosh"
PROTON_DIR="$HOME/.steam/debian-installation/compatibilitytools.d"
PROTON_PATH="$PROTON_DIR/GE-Proton11-3/proton"

if [ ! -f "$GAME_DIR/MyWhoosh/Binaries/Win64/MyWhoosh.exe" ]; then
    echo "ERROR: MyWhoosh not found in $GAME_DIR"
    echo "Extract the MSIX first: mkdir -p ~/mywhoosh && cd ~/mywhoosh && unzip /path/to/MyWhoosh*.Msix"
    exit 1
fi

if [ ! -f "$PROTON_PATH" ]; then
    echo "ERROR: GE-Proton not found. Install it via Steam (Compatibility Tools)."
    echo "Looked for: $PROTON_PATH"
    exit 1
fi

# Ensure Bluetooth DLLs are renamed (prevents WinRT/Bluetooth crash)
BT_DIR="$GAME_DIR/MyWhoosh/Content/Libraries/Win64"
if [ -f "$BT_DIR/WindowsConnectivity.dll" ]; then
    echo "Renaming Bluetooth DLLs to prevent WinRT crash..."
    mv "$BT_DIR/WindowsConnectivity.dll" "$BT_DIR/WindowsConnectivity.dll.bak"
    mv "$BT_DIR/WindowsConnectivity10.dll" "$BT_DIR/WindowsConnectivity10.dll.bak"
    mv "$BT_DIR/WindowsConnectivity.pdb" "$BT_DIR/WindowsConnectivity.pdb.bak" 2>/dev/null
fi

echo "Launching MyWhoosh HD via GE-Proton..."
echo "TIP: First launch downloads content + shaders (2-3 min). Be patient!"
echo "TIP: Pair trainer via MyWhoosh Link app on your phone (BLE -> WiFi relay)."
echo ""

cd "$GAME_DIR"
export STEAM_COMPAT_DATA_PATH="$HOME/.proton-data"
export STEAM_COMPAT_CLIENT_INSTALL_PATH="$HOME/.steam/debian-installation"
export WINEDLLOVERRIDES="Windows.Devices.Bluetooth=d"
exec "$PROTON_PATH" run MyWhoosh/Binaries/Win64/MyWhoosh.exe