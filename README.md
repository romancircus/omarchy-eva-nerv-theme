# EVA-NERV v4.1 (`IREUL`) for Omarchy

A zero-noise, high-contrast *Neon Genesis Evangelion* Episode 13 (`使徒、侵入` / *"Lilliputian Hitcher"*) CRT theme and live Quickshell MAGI telemetry HUD for [Omarchy](https://omarchy.org).

![EVA-NERV v4.1 IREUL Preview](preview.png)

Built for focused terminal work, multi-agent coding, and battery efficiency: pure `#000000` CRT void, phosphor amber-orange foreground (`#ff9d2e`), sharp `0px` geometry, translucent terminals that reveal the live MAGI backdrop, zero compositor blur, zero drop shadows, and zero fake UI clutter.

## What Is Included

### Theme Files
- **`colors.toml`** — True 4-color NERV CRT palette (remaps ANSI blue to phosphor gold-amber `#ffd066` and magenta to vermilion-orange `#ff5c1a`, preserving MAGI ice-cyan `#38c4ff`, phosphor green `#33ff55`, and Ireul crimson `#ff2a1f`).
- **`alacritty.toml`** — Matching translucent CRT terminal (`opacity = 0.78`).
- **`hyprland.lua`** — `2px` amber active borders, `0px` corners, blur disabled, shadows disabled, and theme-scoped terminal opacity (`0.85 0.78 override`).
- **`shell.toml`** — Opaque `#000000` top bar, crisp amber popups, launcher, menus, and lock screen.
- **`btop.theme`** — Matching CRT telemetry colors for `btop`.
- **`chromium.theme`** — Pure black chrome (`0,0,0`).
- **`t3code.json`** — Matching pure-black NERV theme for T3 Code with `0px` corners and tabular numerals.
- **`backgrounds/`** — 3 landscape (`2560×1440`) and 3 portrait (`1440×2560`) tactical static wallpapers for non-plugin or fallback setups.

### Theme-Gated Quickshell Plugins (`plugins/`)
Both plugins automatically hide and pause all timers when you switch to any theme other than `eva-nerv`.

1. **`ireul.eva-deck`** — Full-screen live Episode 13 MAGI backdrop rendered on the wallpaper layer:
   - **Center triad (`MAGI`):** Three real system pillars drive the branching crimson-and-black Ireul viral colonies inside each monolith:
     - `BALTHASAR·2` — Memory & root disk usage
     - `CASPER·3` — Internet reachability & Tailscale / WireGuard / OpenVPN mesh status
     - `MELCHIOR·1` — CPU utilization & package temperature
   - **Top-left (`提訴`):** Real operator essentials only — `IREUL` live status dot, active Wi-Fi SSID (or wired/offline), mesh/VPN status, live wattage draw (or AC status), and 1-minute load average.
   - **Top-right (`決議`):** Double-framed status stamp (`可決` / `審議中` / `侵入`) plus one plain-English reason line (`ALL NOMINAL`, `HIGH CPU`, `TAILSCALE DOWN`, `LOW BATTERY`, etc.).
   - **Bottom dock:** Discrete segmented LED meters (`CPU`, `MEM`, `TEMP`, `DISK`) and a real rolling **2-minute CPU + Memory history graph** (updated every 4 seconds, no fake sine waves).
2. **`ireul.eva-bar`** — Compact `0px` top-bar telemetry pill (`IREUL | CPU % · RAM % | Watts · Remaining Time (Battery %)`) with a clickable zero-noise control deck popup featuring a slanted 7-segment power readout, mini MAGI triad, and 2-minute history chart.

## Quick Install

### Option 1: Full Experience (Recommended)

Clone the repository into a permanent location and run `./install.sh`. Symlinking tells Omarchy this is your local working copy so it preserves `hyprland.lua` and `alacritty.toml` instead of stripping executable configs from a raw git clone.

```bash
git clone https://github.com/romancircus/omarchy-eva-nerv-theme.git ~/Applications/omarchy-eva-nerv-theme
cd ~/Applications/omarchy-eva-nerv-theme
./install.sh --apply
```

Install flags:
- `--theme-only` — Link only the theme files (skip `ireul.eva-deck` and `ireul.eva-bar` plugins).
- `--apply` — Immediately run `omarchy theme set eva-nerv` after installing.

### Option 2: Colors & Wallpapers Only

```bash
omarchy theme install https://github.com/romancircus/omarchy-eva-nerv-theme.git
```

> **Note:** Omarchy's security sandbox intentionally omits `.lua` files and terminal configs (such as `hyprland.lua` and `alacritty.toml`) when installing directly via `omarchy theme install`, and does not install Quickshell plugins. Use Option 1 for the complete CRT translucency and live MAGI HUD.

## Recommended Fonts (Arch Linux)

```bash
sudo pacman -S ttf-liberation noto-fonts-cjk
```

- **`Liberation Sans`** — Clean Helvetica-metric display type for English labels and MAGI node titles.
- **`Noto Serif CJK JP`** — Bold Mincho/serif glyphs condensed horizontally to evoke the classic Matisse-EB NERV title cards (`提訴`, `決議`, `可決`).

## T3 Code Note

`t3code.json` is included and synced automatically by Omarchy when switching to `eva-nerv`. If you connect T3 Code to a remote environment, select **EVA-NERV** manually in **Settings → Appearance** on that client.

## Notes on TrueColor Terminal Apps

Alacritty's 16-color ANSI palette replaces royal blue and neon purple with phosphor gold-amber and vermilion-orange. CLI tools that emit hardcoded **24-bit TrueColor RGB** escape sequences (for example certain syntax highlighters or hyperlink renderers) bypass the ANSI palette and will still show their own colors.

## Rollback & Uninstall

Switch back to any other theme first (the Quickshell plugins immediately go hidden and idle):

```bash
omarchy theme set <your-theme>
```

To remove the theme and plugin symlinks cleanly:

```bash
cd ~/Applications/omarchy-eva-nerv-theme
./uninstall.sh
```

## Design & Performance Notes

Read [docs/DESIGN.md](docs/DESIGN.md) for the full visual rationale, element-by-element zero-noise audit, palette mapping, and Wayland/Quickshell CPU optimization breakdown.

## Credits & License

- **MIT License** — see [LICENSE](LICENSE).
- NERV/MAGI color system inspiration adapted from **EVA-UI** by Soham Waychal (MIT License).
- Aesthetic homage to *Neon Genesis Evangelion* Episode 13 (*"Lilliputian Hitcher"* / `使徒、侵入`), Studio Gainax / khara.
