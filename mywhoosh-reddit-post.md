# [Guide] Got MyWhoosh HD running on Linux with full GPU accel — here's how

So I've been wanting to get back into indoor training for the winter, but I dropped Windows a while back and my bike app of choice (MyWhoosh HD) is a Microsoft Store app. UWP apps don't run on Linux, period. Or so I thought.

Spoiler: it DOES work. Rode today on my Kubuntu box with an RTX 3050, HR strap connected through my phone, game running at full res. No Windows VM, no dual boot, no janky ARM translation. Here's the whole journey and what finally worked.

## The rabbit holes I went down first (so you don't have to)

- **Waydroid (Android in a container)** — The Android version of MyWhoosh is arm64-only, Waydroid is x86_64. Needs libhoudini ARM translation. The LXC container also just refused to boot on Ubuntu 24.04's kernel. Dead end.
- **Android VM on Proxmox** — Same ARM problem. Also Proxmox doesn't do ARM VMs.
- **macOS route** — Apple dropped NVIDIA support years ago. My 3050 would be useless.
- **WinBoat** — beta, no GPU accel, RDP streaming = slideshow for a 3D game.

The breakthrough: **MyWhoosh HD isn't actually a pure UWP app.** It's a "Desktop Bridge" (Centennial) app — the game itself is a standard Unreal Engine 4 Win32 exe wrapped in an MSIX package. And that exe? Runs fine under GE-Proton.

## The working method

**1. Grab the .msix from the Microsoft Store**

Go to https://store.rg-adguard.net/ and paste the store URL:
- HD version: `https://apps.microsoft.com/detail/9nvdcph3xdz2`
- Standard: `https://apps.microsoft.com/detail/9ndh0f2vhzx2`

Select the x64 .msix (~900MB). It's just a ZIP.

**2. Extract it**

```bash
mkdir -p ~/mywhoosh && cd ~/mywhoosh
unzip /path/to/MyWhoosh*.Msix
```

**3. Kill the Bluetooth DLLs**

The game bundles `WindowsConnectivity.dll` which tries to load WinRT Bluetooth APIs that Wine/Proton doesn't have. Crashes at startup with a `TypeLoadException`. Fix is dead simple — rename them:

```bash
cd ~/mywhoosh/MyWhoosh/Content/Libraries/Win64
mv WindowsConnectivity.dll WindowsConnectivity.dll.bak
mv WindowsConnectivity10.dll WindowsConnectivity10.dll.bak
```

Safe because you won't be using PC Bluetooth anyway (see step 6).

**4. Install GE-Proton** (via Steam or ProtonUp-Qt)

**5. Launch**

```bash
cd ~/mywhoosh
STEAM_COMPAT_DATA_PATH=~/.proton-data \
STEAM_COMPAT_CLIENT_INSTALL_PATH=~/.steam/debian-installation \
~/.steam/debian-installation/compatibilitytools.d/GE-Proton11-3/proton \
run MyWhoosh/Binaries/Win64/MyWhoosh.exe
```

First launch takes 2-3 minutes (content download + shader compile). You'll get a bogus "graphics card out of date" warning — ignore it. It's a UE4 driver version string check, not an actual problem.

**6. Pair your trainer/HR via phone**

This is the neat part. MyWhoosh has a **Link app** for phones (Play Store). It pairs to your trainer + HR strap over BLE, then relays the data to the game over WiFi. So:

- Phone (BLE) ↔ trainer + HR strap
- Phone (WiFi) ↔ MyWhoosh on PC

Works perfectly. My HR showed up in-game within seconds of pairing.

## Performance

RTX 3050 6GB, 1080p:
- GPU util ~30-40%
- ~2GB VRAM
- 69°C
- D3D11 → Vulkan via DXVK, buttery smooth

## TL;DR

MS Store "UWP" cycling app = actually a Desktop Bridge UE4 exe → extract .msix → delete 2 Bluetooth DLLs → run with GE-Proton → pair devices via the MyWhoosh Link phone app. Done.

Full write-up with quick-start script here if anyone wants it: (https://github.com/tkump57/mywhoosh-hd-linux)

Anyone else gotten UWP/Store apps running this way? Feels like there's a whole class of "Windows-only" fitness/gaming apps that might work with this trick.
