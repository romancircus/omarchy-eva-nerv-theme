# EVA-NERV v5.0 (`IREUL`) for Omarchy

A living, zero-noise *Neon Genesis Evangelion* Episode 13 (`使徒、侵入` / *"Lilliputian Hitcher"*) CRT theme and **real cellular-automaton MAGI telemetry HUD** for [Omarchy](https://omarchy.org).

![EVA-NERV v5.0 IREUL Preview](preview.png)

Built for focused terminal work and authentic 1995 Gainax CRT aesthetics: pure `#000000` void, luminous dark-navy VLSI microprocessor silicon monoliths, a real 5-state 2D cellular-automaton Ireul infection battling MAGI firewall sparks in real time, phosphor amber-orange terminals (`#ff9d2e`), sharp `0px` geometry, zero compositor blur, and zero drop shadows.

## What Is Included

### Theme Files
- **`colors.toml`** — True 4-color NERV CRT palette (remaps ANSI blue to phosphor gold-amber `#ffd066` and magenta to vermilion-orange `#ff5c1a`, preserving MAGI ice-cyan `#38c4ff`, phosphor green `#33ff55`, and Ireul crimson `#ff2a1f`).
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

1. **`ireul.eva-deck`** — Layered Episode 13 living MAGI backdrop:
   - **Static VLSI silicon layer (`0%` idle CPU):** Distinct crops of `magi_silicon_dark.jpg` inside `BALTHASAR·2`, `CASPER·3`, and `MELCHIOR·1`, framed by double-rail amber bus conduits and the central `MAGI` triangle.
   - **Real 5-state 2D cellular-automaton Ireul simulation:** Runs live across `36 × 26` cell grids per brain (`~4 FPS` @ `240ms`, zero `shadowBlur`): healthy silicon (`0`), blazing active frontier (`1`), stepped crimson infection (`2`), hollowed-out pitch-black necrotic core (`3`), and white-cyan **firewall counter-attack cross-sparks** (`4`) fighting back to restore cells! Breach bursts fire from the central ports whenever the sequential 3-node bus packet arrives, balancing dynamically against real load.
   - **3 real telemetry pillars:** `BALTHASAR·2` (Memory & Disk), `CASPER·3` (Internet & Tailscale/VPN Mesh), and `MELCHIOR·1` (CPU & Thermals) with dark cyan-framed nameplates.
   - **Top-left (`提訴`):** `IREUL` live dot, `LINK_SYS`, `TAILSCALE_SYS` (adapts to `VPN_SYS` / `MESH_SYS : DIRECT`), `EX_MODE` (battery watts / AC), dynamic `PRIORITY` (`C → AAA` + 1-min load), and optional `FLEET_SYS`.
   - **Top-right (`決議`):** Double-framed stamp (`可決` / `審議中` / `侵入`), `PATTERN` readout, live `M·01 / B·02 / C·03` consensus vote tiles, and compact live **`ERR_LOG`** feed (failed systemd units + recent error journal entries).
   - **Bottom dock:** Node-tagged LED meters (`CPU · M01`, `MEM · B02`, `TEMP · M01`, `DISK · B02`) and a real rolling **2-minute CPU + Memory history graph** (`波形記録 · 2M`).
2. **`ireul.eva-bar`** — Compact `0px` top-bar telemetry pill (`IREUL | CPU % · RAM % | 活動限界 HH:MM · Watts (Battery %)`) with a clickable zero-noise control deck popup.

## Quick Install

```bash
git clone https://github.com/romancircus/omarchy-eva-nerv-theme.git ~/.local/share/omarchy-eva-nerv-theme
cd ~/.local/share/omarchy-eva-nerv-theme
./install.sh --apply
```

Install flags: `--theme-only` (skip plugins), `--apply` (activate immediately).

> **Colors & wallpapers only:** `omarchy theme install https://github.com/romancircus/omarchy-eva-nerv-theme.git` (note: Omarchy omits `.lua`, terminal configs, and plugins on direct git installs — use `./install.sh` for the complete experience).

## Optional: Private Tailscale Fleet Monitor (`FLEET_SYS`)

No personal hostnames are hardcoded in this repository. Copy `fleet.example.json` to `~/.config/omarchy/eva-nerv-fleet.json` and edit the regex rules for your Tailscale machines:

```bash
cp ~/.local/share/omarchy-eva-nerv-theme/fleet.example.json ~/.config/omarchy/eva-nerv-fleet.json
```

When absent (or if Tailscale is not installed), `FLEET_SYS` hides automatically.

## Recommended Fonts & Rollback

```bash
sudo pacman -S ttf-liberation noto-fonts-cjk
```

Switch away with `omarchy theme set <your-theme>`, or remove symlinks via `./uninstall.sh`.

## Design & Performance Notes

Read [docs/DESIGN.md](docs/DESIGN.md) for the cellular-automaton algorithm rules, diegetic NERV terminology table, Wayland/Quickshell performance benchmarks, and privacy-clean config design.

## Credits & License

- **MIT License** — see [LICENSE](LICENSE).
- NERV/MAGI color system inspiration adapted from **EVA-UI** by Soham Waychal (MIT License).
- Aesthetic homage to *Neon Genesis Evangelion* Episode 13 (*"Lilliputian Hitcher"* / `使徒、侵入`), Studio Gainax / khara.
