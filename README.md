# EVA-NERV v4.3 (`IREUL`) for Omarchy

A living, zero-noise *Neon Genesis Evangelion* Episode 13 (`使徒、侵入` / *"Lilliputian Hitcher"*) CRT theme and live Quickshell MAGI telemetry HUD for [Omarchy](https://omarchy.org).

![EVA-NERV v4.3 IREUL Preview](preview.png)

Built for focused terminal work, multi-agent coding, and battery efficiency: pure `#000000` CRT void, phosphor amber-orange foreground (`#ff9d2e`), sharp `0px` geometry, translucent terminals that reveal the live MAGI backdrop, zero compositor blur, zero drop shadows, and authentic Episode 13 subsystem terminology mapped 100% to real live telemetry.

## What Is Included

### Theme Files
- **`colors.toml`** — True 4-color NERV CRT palette (remaps ANSI blue to phosphor gold-amber `#ffd066` and magenta to vermilion-orange `#ff5c1a`, preserving MAGI ice-cyan `#38c4ff`, phosphor green `#33ff55`, and Ireul crimson `#ff2a1f`).
- **`alacritty.toml`** — Matching translucent CRT terminal (`opacity = 0.78`).
- **`hyprland.lua`** — `2px` amber active borders, `0px` corners, blur disabled, shadows disabled, and theme-scoped terminal opacity (`0.85 0.78 override`).
- **`shell.toml`** — Opaque `#000000` top bar, crisp amber popups, launcher, menus, and lock screen.
- **`btop.theme`** — Matching CRT telemetry colors for `btop`.
- **`chromium.theme`** — Pure black chrome (`0,0,0`).
- **`t3code.json`** — Matching pure-black NERV theme for T3 Code with `0px` corners and tabular numerals.
- **`fleet.example.json`** — Sample config for the optional Tailscale fleet health monitor (see below).
- **`backgrounds/`** — 3 fresh text-free Episode 13 wallpapers (`2560×1440` landscape + `1440×2560` portrait twins):
  1. `1-ireul-magi-breach.jpg` — CRT MAGI triad with crimson/black digital-virus fracture clusters
  2. `2-ireul-at-field-fracture.jpg` — Nested crimson hexagonal A.T. Field cluster & tactical reticle
  3. `3-pribnow-box-monoliths.jpg` — Dark underground Central Dogma / Pribnow Box server monoliths

### Theme-Gated Quickshell Plugins (`plugins/`)
Both plugins automatically hide and pause all timers when you switch to any theme other than `eva-nerv`.

1. **`ireul.eva-deck`** — Full-screen live Episode 13 MAGI backdrop rendered on the wallpaper layer:
   - **Living MAGI triad:** Sequential 3-node bus packet transfers (`CASPER·3 → MELCHIOR·1 → BALTHASAR·2`), roaming connected Ireul viral colonies, jumping grid-snapped satellite clusters, 20 rapid staccato micro crimson corruption flicker cells, and 3 razor-thin horizontal CRT distortion tear bars (zero `shadowBlur`).
   - **3 real telemetry pillars:** `BALTHASAR·2` (Memory & Disk), `CASPER·3` (Internet & Tailscale/VPN Mesh), and `MELCHIOR·1` (CPU & Thermals).
   - **Top-left (`提訴`):** `IREUL` live dot, `LINK_SYS` (Wi-Fi/wired/lost), `TAILSCALE_SYS` (`ON`/`OFF`, gracefully adapting to `VPN_SYS` or `MESH_SYS : DIRECT`), `EX_MODE` (`OFF` battery + live watts / `ON` AC), and dynamic `PRIORITY` (`C → B → A → AA → AAA` + 1-min load).
   - **Optional `FLEET_SYS`:** Automatically appears beneath `提訴` when `~/.config/omarchy/eva-nerv-fleet.json` is configured, showing live Tailscale online/offline status for your own machines.
   - **Top-right (`決議`):** Double-framed stamp (`可決` / `審議中` / `侵入`), `PATTERN` readout (`NOMINAL`, `TAILSCALE OFF`, `HIGH CPU`, etc.), live `M·01 / B·02 / C·03` consensus vote tiles, and a compact live **`ERR_LOG · 60M`** feed showing failed systemd units and recent error journal entries.
   - **Bottom dock:** Node-tagged LED meters (`CPU · M01`, `MEM · B02`, `TEMP · M01`, `DISK · B02`) and a real rolling **2-minute CPU + Memory history graph** (`波形記録 · 2M`, updated every 4 seconds).
2. **`ireul.eva-bar`** — Compact `0px` top-bar telemetry pill (`IREUL | CPU % · RAM % | 活動限界 HH:MM · Watts (Battery %)`) with a clickable zero-noise control deck popup featuring a slanted 7-segment power readout, mini MAGI triad, and 2-minute history chart.

## Quick Install

### Option 1: Full Experience (Recommended)

Clone into a permanent directory and run `./install.sh`. Symlinking tells Omarchy this is your own local working copy so it preserves `hyprland.lua` and `alacritty.toml` instead of stripping executable configs from a raw git clone.

```bash
git clone https://github.com/romancircus/omarchy-eva-nerv-theme.git ~/.local/share/omarchy-eva-nerv-theme
cd ~/.local/share/omarchy-eva-nerv-theme
./install.sh --apply
```

Install flags:
- `--theme-only` — Link only the theme files (skip `ireul.eva-deck` and `ireul.eva-bar` plugins).
- `--apply` — Immediately run `omarchy theme set eva-nerv` after installing.

### Option 2: Colors & Wallpapers Only

```bash
omarchy theme install https://github.com/romancircus/omarchy-eva-nerv-theme.git
```

> **Note:** Omarchy's security sandbox intentionally omits `.lua` files and terminal configs (such as `hyprland.lua` and `alacritty.toml`) when installing directly via `omarchy theme install`, and does not install Quickshell plugins. Use Option 1 for CRT translucency and the live MAGI HUD.

## Optional: Private Tailscale Fleet Monitor (`FLEET_SYS`)

No hostnames are hardcoded in this repository. To monitor your own Tailscale fleet on the left panel, copy `fleet.example.json` to `~/.config/omarchy/eva-nerv-fleet.json` and edit the regex match rules for your machines:

```bash
cp ~/.local/share/omarchy-eva-nerv-theme/fleet.example.json ~/.config/omarchy/eva-nerv-fleet.json
```

If that file does not exist (or Tailscale is not installed), `FLEET_SYS` stays completely hidden.

## Recommended Fonts (Arch Linux)

```bash
sudo pacman -S ttf-liberation noto-fonts-cjk
```

- **`Liberation Sans`** — Clean Helvetica-metric display type for English labels and MAGI node titles.
- **`Noto Serif CJK JP`** — Bold Mincho/serif glyphs condensed horizontally for the Matisse-EB NERV title cards (`提訴`, `決議`, `可決`, `波形記録`).

## T3 Code Note

`t3code.json` is included and synced automatically by Omarchy when switching to `eva-nerv`. If you connect T3 Code to a remote environment, select **EVA-NERV** manually in **Settings → Appearance** on that client.

## Notes on TrueColor Terminal Apps

Alacritty's 16-color ANSI palette replaces royal blue and neon purple with phosphor gold-amber and vermilion-orange. CLI tools that emit hardcoded **24-bit TrueColor RGB** escape sequences bypass the ANSI palette and will still show their own colors.

## Rollback & Uninstall

Switch back to any other theme first (the Quickshell plugins immediately go hidden and idle):

```bash
omarchy theme set <your-theme>
```

To remove the theme and plugin symlinks cleanly:

```bash
cd ~/.local/share/omarchy-eva-nerv-theme
./uninstall.sh
```

## Design & Performance Notes

Read [docs/DESIGN.md](docs/DESIGN.md) for the visual rationale, diegetic NERV terminology mapping, Wayland/Quickshell CPU optimization breakdown, and privacy-clean config design.

## Credits & License

- **MIT License** — see [LICENSE](LICENSE).
- NERV/MAGI color system inspiration adapted from **EVA-UI** by Soham Waychal (MIT License).
- Aesthetic homage to *Neon Genesis Evangelion* Episode 13 (*"Lilliputian Hitcher"* / `使徒、侵入`), Studio Gainax / khara.
