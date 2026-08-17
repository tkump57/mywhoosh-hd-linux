# Running MyWhoosh HD on Linux (via GE-Proton)

**Last tested:** August 2026 — MyWhoosh HD 5.8.2, Kubuntu 24.04, NVIDIA RTX 3050, GE-Proton11-3

A complete guide to running MyWhoosh HD — a Microsoft Store / UWP cycling app — on Linux using GE-Proton. No Windows VM, no dual boot, no ARM translation. Full GPU acceleration.

---

## How This Works

MyWhoosh HD is packaged as a **Desktop Bridge (Centennial)** app. Unlike pure UWP apps, the actual game is a standard **Unreal Engine 4 x64 Win32 executable**. It ships inside a `.msix` package but the game binary (`MyWhoosh.exe`) is a regular Windows exe. GE-Proton (Steam's game compatibility tool) can run it with full GPU acceleration.

Bundled DLLs that depend on the Windows Runtime (WinRT) for Bluetooth need to be disabled since Wine/Proton doesn't implement WinRT Bluetooth APIs. Bluetooth is handled via the **MyWhoosh Link phone app** instead — the phone pairs with your trainer/HR monitor via BLE and relays the data to MyWhoosh on PC over WiFi.

---

## Prerequisites

- **Linux distro:** Ubuntu 24.04 / Kubuntu (should work on any distro with Steam)
- **GPU:** NVIDIA RTX 3050 (tested) — works via DXVK/Vulkan. Other GPUs likely work too.
- **NVIDIA driver:** 595+ (must support Vulkan)
- **Steam:** with GE-Proton11-3 installed as a compatibility tool
- **Storage:** ~3GB free for the extracted game + shader cache

---

## Step 1: Get the MyWhoosh HD Installer (.msix)

Since MyWhoosh HD is distributed through the Microsoft Store, use https://store.rg-adguard.net/ to download the installer package:

1. Go to https://store.rg-adguard.net/
2. Paste this URL: `https://apps.microsoft.com/detail/9nvdcph3xdz2`
   (For the standard version: `https://apps.microsoft.com/detail/9ndh0f2vhzx2`)
3. Select "Slow" ring
4. Find the **.msix** or **.msixbundle** for **x64** (it will be ~900MB)
5. Download it to your Linux machine

You'll get a file named something like:
`MyWhooshTechnologyService.644173E064ED2_5.8.2.0_x64__eps1123pz0kt0.Msix`

## Step 2: Extract the Game

The `.msix` file is just a ZIP archive:

```bash
mkdir -p ~/mywhoosh
cd ~/mywhoosh
unzip /path/to/MyWhoosh*.Msix
```

This extracts the game engine files, assets, and the main executable.

## Step 3: Install GE-Proton

GE-Proton is a community-maintained compatibility layer based on Wine, with improved game support.

1. Open **Steam** on your Linux machine
2. Go to **Library** → **Steam Play** → **Advanced**
3. Add a compatibility tool (or install GE-Proton11-3 manually)
   - If you don't see GE-Proton, install it from GitHub:
   ```bash
   # Or use ProtonUp-Qt from Flathub
   flatpak install net.davidotek.pupgui2
   ```
   Point it to your Steam installation and install GE-Proton11-3

After installation, verify GE-Proton exists:
```bash
ls ~/.steam/debian-installation/compatibilitytools.d/
```
You should see a `GE-Proton11-3` or similar directory.

## Step 4: Fix the Bluetooth Crash

MyWhoosh bundles `WindowsConnectivity.dll` — a .NET assembly that depends on the Windows Runtime Bluetooth API. Wine/Proton doesn't implement this, so the game crashes on startup trying to init Bluetooth.

**The fix:** rename the Bluetooth DLLs so the game skips loading them:

```bash
cd ~/mywhoosh/MyWhoosh/Content/Libraries/Win64
mv WindowsConnectivity.dll WindowsConnectivity.dll.bak
mv WindowsConnectivity10.dll WindowsConnectivity10.dll.bak
mv WindowsConnectivity.pdb WindowsConnectivity.pdb.bak 2>/dev/null
```

This is safe because trainer/HR pairing goes through the MyWhoosh Link phone app anyway (see Step 6).

## Step 5: Launch the Game

Run MyWhoosh HD with GE-Proton:

```bash
cd ~/mywhoosh
STEAM_COMPAT_DATA_PATH=~/.proton-data \
STEAM_COMPAT_CLIENT_INSTALL_PATH=~/.steam/debian-installation \
~/.steam/debian-installation/compatibilitytools.d/GE-Proton11-3/proton \
run MyWhoosh/Binaries/Win64/MyWhoosh.exe
```

### First Launch Tips

- **First launch takes 2-3 minutes** — the game downloads content and compiles shaders
- You'll see `fsync: up and running` — this is fine, wait for the window
- You may see a **"graphics card out of date"** warning — ignore it, your GPU works fine
- The game will prompt you to download extra content on the first login — let it finish

### Quick-Start Script

Save this as `~/mywhoosh-quickstart.sh` and make it executable:

```bash
#!/bin/bash
GAME_DIR="$HOME/mywhoosh"
PROTON_DIR="$HOME/.steam/debian-installation/compatibilitytools.d"
PROTON_PATH="$PROTON_DIR/GE-Proton11-3/proton"

# Rename Bluetooth DLLs if needed
BT_DIR="$GAME_DIR/MyWhoosh/Content/Libraries/Win64"
if [ -f "$BT_DIR/WindowsConnectivity.dll" ]; then
    mv "$BT_DIR/WindowsConnectivity.dll" "$BT_DIR/WindowsConnectivity.dll.bak"
    mv "$BT_DIR/WindowsConnectivity10.dll" "$BT_DIR/WindowsConnectivity10.dll.bak"
fi

cd "$GAME_DIR"
export STEAM_COMPAT_DATA_PATH="$HOME/.proton-data"
export STEAM_COMPAT_CLIENT_INSTALL_PATH="$HOME/.steam/debian-installation"
exec "$PROTON_PATH" run MyWhoosh/Binaries/Win64/MyWhoosh.exe
```

## Step 6: Pair Devices (Phone Bridge)

MyWhoosh HD uses BLE for trainer/HR connectivity. Since GE-Proton doesn't support the Windows Bluetooth runtime, you use a **phone relay**:

1. Install **MyWhoosh Link** app from Google Play on your phone
2. Pair your devices (trainer, HR strap) to the Link app via standard BLE
3. Inside MyWhoosh HD on your PC, go to the pairing screen and scan
4. The Link app on your phone will appear as a device
5. Select it — your devices' data (power, cadence, HR) will relay over WiFi

**The relay chain:** Trainer/HR strap → (BLE) → Phone Link app → (WiFi) → MyWhoosh HD on PC

## Known Issues

| Issue | Cause | Workaround |
|---|---|---|
| "Graphics card out of date" | UE4 driver version check | Ignore — performance is fine |
| Black screen on launch | Missing shader compile | Wait 2-3 minutes on first launch |
| "Could not load type" Bluetooth error | WinRT not available in Wine | Rename WindowsConnectivity DLLs (Step 4) |
| No BLE trainer pairing | WinRT Bluetooth not implemented | Use MyWhoosh Link phone app as relay |

## Performance

Tested on **NVIDIA RTX 3050 (6GB)** at 1080p:
- **GPU utilization:** 30-40%
- **VRAM usage:** ~2GB
- **Temperature:** ~69°C
- **Rendering:** Full D3D11 → Vulkan via DXVK

## Updating

To update MyWhoosh HD to the latest version:

1. Download the new .msix from https://store.rg-adguard.net/ using the same Microsoft Store URL
2. Extract over your existing `~/mywhoosh/` directory
3. Re-run the Bluetooth DLL rename (Step 4)
4. Launch the game — your settings and login are preserved

## The Technical Details

MyWhoosh HD is packaged as an **MSIX Desktop Bridge app** — confirmed by `EntryPoint="Windows.FullTrustApplication"` in the manifest. This means it runs as a regular Win32 process, not a sandboxed UWP app.

The Bluetooth crash origins from `.NET` assemblies (`WindowsConnectivity.dll`) that reference `Windows.Devices.Bluetooth` WinRT APIs. By removing these DLLs, the game runs without Bluetooth initialization — and the phone Link app provides BLE pairing instead.

The game is an **Unreal Engine 4.27** title, rendering through **D3D11**.
GE-Proton translates D3D11 → Vulkan via **DXVK**. The NVIDIA driver handles Vulkan natively.

---

*This guide is based on real testing. MyWhoosh works great on Linux with this setup.*