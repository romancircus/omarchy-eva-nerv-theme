# EVA-NERV v5.6.0 (`IREUL`) for Omarchy

A grim, industrial *Neon Genesis Evangelion* Episode 13 (`使徒、侵入` / *"Lilliputian Hitcher"*) 1995 CRT theme and live Quickshell MAGI telemetry HUD for [Omarchy](https://omarchy.org).

![EVA-NERV v5.6.0 IREUL Preview](preview.png)

Built with a restrained, desaturated military CRT palette — pure `#000000` void, burnt NERV amber (`#E07200`), gunmetal steel-blue monoliths (`#1E556E`), dried-blood crimson (`#8F080C`), dark industrial teal rules (`#1B7D5D`), unified amber LED meters, `0px` sharp geometry, zero compositor blur, and zero drop shadows.

## What Is Included

### Theme Files
- **`colors.toml`** — True 4-color NERV CRT palette (remaps ANSI blue to phosphor gold-amber `#ffd066` and magenta to vermilion-orange `#ff5c1a`).
- **`alacritty.toml`** — Matching translucent CRT terminal (`opacity = 0.78`).
- **`hyprland.lua`** — `2px` amber active borders, `0px` corners, blur disabled, shadows disabled, and theme-scoped terminal opacity (`0.85 0.78 override`).
- **`shell.toml`** — Opaque `#000000` top bar, crisp amber popups, launcher, menus, and lock screen.
- **`btop.theme` / `chromium.theme` / `t3code.json`** — Coordinated CRT palettes across system monitor, browser chrome, and T3 Code.
- **`fleet.example.json`** — Abstracted config template for the optional Tailscale fleet health monitor.
- **`backgrounds/`** — 3 text-free Episode 13 wallpapers (`2560×1440` landscape + `1440×2560` portrait twins):
  1. `1-ireul-magi-breach.jpg` — CRT MAGI triad with crimson/black digital-virus fracture clusters
  2. `2-ireul-at-field-fracture.jpg` — Nested crimson hexagonal A.T. Field cluster & tactical reticle
  3. `3-pribnow-box-monoliths.jpg` — Underground Central Dogma / Pribnow Box server monoliths

### Theme-Gated Quickshell Plugins (`plugins/`)
Both plugins automatically hide and pause all timers when you switch to any theme other than `eva-nerv`.

1. **`ireul.eva-deck`** — Full-screen grim industrial Episode 13 MAGI backdrop:
   - **Pure CRT Sync-Tear & Hex-Dump Engine (`IreulSyncTearCanvas`, zero `shadowBlur`, zero 60-FPS animations):**
     - **Unified Stepped CRT Clock (`crtClockTimer`):** Replaces continuous 60-FPS animations with an authentic 1995 CRT stepped clock — **`140ms` bus steps / `280ms` glitch (~3.6 FPS) on AC**, automatically relaxing to **`250ms` bus steps / `750ms` glitch (~1.3 FPS) on battery** (cutting total unplugged draw to ~**4.6–5.1W** with **92.2–96.9% CPU idle**).
     - **Horizontal Sync-Tear Displacement:** Jagged pitch-black `#000000` notched cutouts slice across each monolith edge and perimeter border alongside displaced `#1E556E` steel-blue slab shards and `#B02A14` rust-crimson border chips.
     - **Multi-Row Live Hex-Dump Injection:** Thick 4–5 row jagged corruption zones embed live-mutating blood-crimson monospace hex dumps driven by CPU, RAM, temperature, and error counts (`MEM_DUMP`, `ERR_SYNC 0x0013`, `ADDR_FAULT 0x4B2C`, `STATUS: CORRUPTED`), interlaced beneath and above dense flickering horizontal crimson/black static smears.
     - **Sporadic Glitch Spasms & Bus Interference:** Receiving a sequential bus packet triggers a multi-tick CRT spasm with wider horizontal displacement, extra black sync-tear slices, flaring `#E04A2A` callouts (`0x7F4A`, `0x4B2C: CORRUPT`, `MEMORY FAULT: 0x0013`, `SYS_ALARM`), flickering crimson bus ticks, and rare 1-tick title-edge micro-glitches.
     - **Static Scanline Overlay:** Full-stage CRT scanlines live in a separate resize-only `Canvas` so every animation tick redraws only the active MAGI corruption layer.
   - **Sequential 3-node bus circuit:** Amber/crimson packets loop `CASPER·3 → MELCHIOR·1 → BALTHASAR·2 → CASPER·3`.
   - **Unified 2-Voice / 5-Tier "Size = Meaning" typography (`v5.6.0`):** Every operational HUD element uses one crisp technical voice (`JetBrainsMono Nerd Font`) locked to **`11px`** (ExtraBold headers/switches vs Bold live rows), while Ceremonial Display fonts stay strictly on the 7 monumental landmarks — tall compressed `BALTHASAR·2` / `CASPER·3` / `MELCHIOR·1` (`0.66×`), condensed `MAGI` (`0.74×`), `提訴` / `決議` (`46px`), consensus seal (`32px`), and condensed Matisse `活動限界` / `外部電源` in the top bar. Zero ad-hoc micro-steps (`10px`, `12px`, `14px` eliminated).
   - **Top-left (`提訴`):** `IREUL` live dot, `LINK_SYS`, `TAILSCALE_SYS` (adapts to `VPN_SYS` / `MESH_SYS : DIRECT`), `EX_MODE` (battery watts / AC), dynamic `PRIORITY` (`C → AAA` + 1-min load), and optional `FLEET_SYS`.
   - **Top-right (`決議`):** Double-framed stamp (`可決` / `審議中` / `侵入`), `PATTERN` readout, recessed military `M·01 / B·02 / C·03` consensus switches, and clean-margin **`ERR_LOG`** feed (failed systemd units + recent error journal entries).
   - **Bottom dock:** Unified burnt-amber LED meters (`CPU · M01`, `MEM · B02`, `TEMP · M01`, `DISK · B02`) and a real rolling **2-minute CPU + Memory history graph** (`波形記録 · 2M`).
2. **`ireul.eva-bar`** — Compact `0px` top-bar telemetry pill (`IREUL | CPU % · RAM % | 活動限界 HH:MM · Watts (Battery %)` or `外部電源` on AC) with a clickable control deck popup.

## Quick Install

```bash
git clone https://github.com/romancircus/omarchy-eva-nerv-theme.git ~/.local/share/omarchy-eva-nerv-theme
cd ~/.local/share/omarchy-eva-nerv-theme
./install.sh --apply
```

Flags: `--theme-only` (skip plugins), `--apply` (activate immediately).

> **Colors & wallpapers only:** `omarchy theme install https://github.com/romancircus/omarchy-eva-nerv-theme.git` (Omarchy omits `.lua`, terminal configs, and plugins on direct git installs — use `./install.sh` for the complete experience).

## Optional: Private Tailscale Fleet Monitor (`FLEET_SYS`)

No personal hostnames live in this repository. Copy `fleet.example.json` to `~/.config/omarchy/eva-nerv-fleet.json` and edit the regex rules for your Tailscale machines:

```bash
cp ~/.local/share/omarchy-eva-nerv-theme/fleet.example.json ~/.config/omarchy/eva-nerv-fleet.json
```

When absent (or if Tailscale is not installed), `FLEET_SYS` hides automatically.

## Recommended Fonts & Rollback

```bash
sudo pacman -S ttf-liberation noto-fonts-cjk
```

Switch away with `omarchy theme set <your-theme>`, or remove symlinks via `./uninstall.sh`.

## Design Notes & Credits

- Read [docs/DESIGN.md](docs/DESIGN.md) for the Episode 13 CRT sync-tear visual architecture, palette specs, and privacy-clean config design.
- **MIT License** — see [LICENSE](LICENSE).
- Inspired by *Neon Genesis Evangelion* Episode 13 (*"Lilliputian Hitcher"* / `使徒、侵入`), Studio Gainax / khara, and **EVA-UI** by Soham Waychal (MIT License).
