# Nexora.

<p align="center">
  <img src="assets/nexora-logo.jpg" alt="Nexora. Logo" width="120" />
</p>

A minimal, Apple Silicon–native compatibility launcher for running your own local Windows/console game dumps on macOS via MetalFX Temporal upscaling and Frame Generation.

> **Disclaimer & Asset Policy:** Nexora contains **zero** copyrighted game files, `.rpf` archives, executables, or proprietary assets. You must supply your own legally owned local game dump.

![Nexora. Graphics](assets/nexora-graphics.jpg)
![Nexora. Live HUD](assets/nexora-hud.jpg)

---

## Performance (MacBook Pro M5 · 16 GB Unified Memory)

| Preset | Internal Render | Output | Frame Gen | Typical FPS |
|---|---|---|---|---|
| **Smooth 1080** | `960 × 544` (50%) | `1080p` | MetalFX FG | **45 – 56+ FPS** |
| **Quality 1080** | `1152 × 656` (60%) | `1080p` | MetalFX FG | **35 – 44 FPS** |

* **Live HUD:** Built-in `Nexora.` floating overlay displays **FPS**, **GPU %**, and **RAM** usage (even in fullscreen).
* **Incremental Shaders:** Load your own pre-compiled shader cache folder (`Setup → Shaders → Load…`) without overwriting existing shaders.

---

## Quick Setup

### Option 1: Download `.dmg`
1. Download `Nexora.dmg` from Releases, open it, and drag **Nexora.app** to **Applications**.
2. On first launch, if macOS Gatekeeper blocks it:
   ```zsh
   xattr -cr /Applications/Nexora.app
   ```
   *(Or go to **System Settings → Privacy & Security → Open Anyway**.)*
3. Open **Nexora.**, select your local game folder/executable, and click **Play**.

### Option 2: Build from Source
```zsh
git clone https://github.com/am4ndixit/nexora.git
cd nexora/Nexora
./build.sh
```
Open the built `Nexora.app` from `Silvex/build/.staging.noindex/release.*/Silvex.app`.

---

## Tips for 16 GB Macs
* Close heavy background apps (browsers, Electron apps) before launching.
* Keep **Draw Scale** at `0.50–0.60` and use **Smooth 1080** for the highest, smoothest FPS.
* Play plugged in on MacBook Pro for sustained boost clocks.
