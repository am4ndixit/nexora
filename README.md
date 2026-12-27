# Nexora.

<p align="center">
  <img src="assets/nexora-logo.jpg" alt="Nexora. Logo" width="120" />
</p>

<p align="center">
  <strong>Minimal, Apple Silicon–native compatibility launcher for macOS.</strong><br/>
  Run your own local Windows/console game dumps on Apple Silicon using MetalFX Temporal upscaling, Frame Generation, and a live floating HUD.
</p>

<p align="center">
  <a href="https://github.com/am4ndixit/nexora/releases/latest/download/Nexora.dmg"><strong>Download Nexora.dmg (Latest)</strong></a> ·
  <a href="#quick-setup">Quick Setup</a> ·
  <a href="#performance-apple-silicon">Benchmarks</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

> **Disclaimer & Asset Policy:** Nexora contains **zero** copyrighted game files, `.rpf` archives, executables, or proprietary assets. You must supply your own legally owned local game dump.

---

## Screenshots & Demo

* **[Watch Setup & Gameplay Demo (MP4)](assets/nexora-demo.mp4)**

![Nexora. Graphics](assets/nexora-graphics.jpg)
![Nexora. Live HUD](assets/nexora-hud.jpg)

---

## Key Features

* **120 Hz MetalFX Frame Generation:** Unlocks display pacing up to 120 Hz (`ProMotion`) with MetalFX Temporal reconstruction.
* **Built-in `Nexora.` Floating HUD:** Minimal `#0A0A0A` overlay showing live **FPS**, **GPU %**, and **RAM** usage—even in fullscreen.
* **Incremental Shader Cache:** Load pre-compiled shader folders (`Setup → Shaders → Load…`) without overwriting existing shaders, or export backups (`Export…`).
* **Minimalist UI:** Pure `#000000` / `#0A0A0A` / `#111111` surfaces with `1px` hairline borders, `#3B82F6` accents, and an animated 5-mode particle canvas.
* **Bundled Prebuilt Engine:** Ships with `Engine.tar.xz` ready to unpack—no 1-hour Homebrew source build required.

---

## Performance (Apple Silicon)

Tested on **MacBook Pro M5 · 16 GB Unified Memory** (plugged in):

| Preset | Internal Render | Output | Frame Gen | Typical FPS |
|---|---|---|---|---|
| **Smooth 1080** | `960 × 544` (50%) | `1080p` | MetalFX FG | **45 – 56+ FPS** |
| **Quality 1080** | `1152 × 656` (60%) | `1080p` | MetalFX FG | **35 – 44 FPS** |

---

## Quick Setup

### Option 1: Download `.dmg` (Recommended)
1. Download the latest disk image:
   **[https://github.com/am4ndixit/nexora/releases/latest/download/Nexora.dmg](https://github.com/am4ndixit/nexora/releases/latest/download/Nexora.dmg)**
2. Open `Nexora.dmg` and drag **Nexora.app** into **Applications**.
3. On first launch, if macOS Gatekeeper blocks the ad-hoc signed app:
   ```zsh
   xattr -cr /Applications/Nexora.app
   ```
   *(Or open **System Settings → Privacy & Security → Open Anyway**.)*
4. Launch **Nexora.**, select your local game folder/executable, and click **Play**.

### Option 2: Build from Source
```zsh
git clone https://github.com/am4ndixit/nexora.git
cd nexora/Nexora
./build.sh
```
Open the compiled `Nexora.app` from `Nexora/build/.staging.noindex/release.*/Silvex.app`.

---

## Tips for 16 GB Macs
* **Close heavy background apps** (browsers, Electron apps) before launching to avoid swap hitches.
* **Use `Smooth 1080`** (`50%` render scale) for the best balance of sharpness and 50+ FPS.
* **Play plugged in** on MacBook Pro for sustained boost clocks.

---

## Contributing
Pull requests and issue reports are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) to get started.
