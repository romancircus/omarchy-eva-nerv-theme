# Design & Engineering Notes: EVA-NERV v5.2 (`IREUL`)

This document captures the visual discipline behind **v5.2**, explaining why earlier bright cyan/rainbow iterations felt artificial and how the desaturated 1995 military CRT palette + architectural percolation algorithm restores authenticity.

## 1. Killing "Candy / Cyberpunk" Drift

Two intermediate experiments revealed what *breaks* the *Neon Genesis Evangelion* Episode 13 (`使徒、侵入`) illusion:

- **Over-saturated colors & rainbow widgets:** Bright pastel cyan (`#4AB3E2`), neon mint (`#28D898`), radioactive lime (`#33FF55`), pink flash tips, and differently-colored bottom LED bars made the desktop read like a toy synthwave HUD rather than a 1995 underground command monitor.
- **Zebra stripes & motherboard clutter:** A dark-navy silicon texture looked like generic cyberpunk hardware, while high-row horizontal stripes cut across the monolith typography.

## 2. The v5.2 Industrial 1995 CRT Palette

| Role | Hex | Purpose |
| :--- | :--- | :--- |
| CRT Void | `#000000` | Background across desktop, bar, popups, terminal, `btop`, T3 Code |
| Burnt CRT Amber | `#E07200` / `#D98C38` | Structural typography, bus bars, unified LED meters, active borders |
| Recessed Amber | `#9E5308` / `#3D1B00` | Quiet metadata, hairline dividers, inactive switch borders |
| Dark CRT Teal | `#1B7D5D` | Double horizontal rules under `提訴` and `決議` |
| Gunmetal Steel-Blue | `#1E556E` | MAGI monolith slabs (`BALTHASAR·2`, `CASPER·3`, `MELCHIOR·1`) |
| Rust-Crimson Border | `#B02A14` / `#C42E14` | Monolith perimeter and critical warnings |
| Dried-Blood Crimson | `#8F080C` | Fused Ireul viral colonies |
| Muted Brass | `#C4921E` | Warning / deliberation states |
| Muted Phosphor Green | `#2EB04E` | Healthy link / online indicators only |

## 3. Architectural 2D Percolation Algorithm (`IreulAnimeMagiCanvas`)

Each monolith runs a calm `16 × 24` anisotropic percolation grid (`750ms` tick, zero `shadowBlur`):

- **Connected growth:** Horizontal spread runs `2.6×` faster than vertical spread, seeded at the inner bus edges so viral clusters grow into connected stepped shelves rather than scattered dots.
- **3-pass fused flat rendering:**
  1. Pure `#000000` outer silhouette (`+1.5px` expansion) merges touching cells into one sharp anime shape.
  2. Flat dried-blood crimson `#8F080C` (with a 1-tick `#B81812` leading tip).
  3. Sparse bold `#000000` core voids carved **only** inside solid `2×2` interior blocks — eliminating zebra striping.
- **Restrained scale:** Normal/idle load keeps infection compact near the inner bus ports so pure-black `BALTHASAR·2`, `CASPER·3`, and `MELCHIOR·1` titles stay razor-sharp without artificial outlines or pill boxes.

## 4. Diegetic NERV Telemetry & Privacy Separation

Every label maps deterministically to real telemetry: `IREUL`, `LINK_SYS`, `TAILSCALE_SYS` (or `VPN_SYS` / `MESH_SYS : DIRECT`), `EX_MODE` (battery watts / AC), `PRIORITY` (`C → AAA` + 1-min load), optional `FLEET_SYS`, `PATTERN`, recessed `M·01 / B·02 / C·03` switches, clean-margin `ERR_LOG`, unified amber `CPU · M01 / MEM · B02 / TEMP · M01 / DISK · B02` LEDs, real 2-minute `波形記録 · 2M` history graph, and red `活動限界` battery limit in the top bar.

Zero personal hostnames or network identifiers ship in this repo — copy `fleet.example.json` to `~/.config/omarchy/eva-nerv-fleet.json` locally to monitor your own Tailscale fleet.

## 5. Performance & Theme Gating

Zero `ctx.shadowBlur`, zero compositor blur, zero drop shadows, zero `sleep` polling, and a calm `750ms` cellular tick keep CPU and battery usage minimal on integrated-GPU laptops. Switching away from `eva-nerv` immediately hides both plugins and halts all timers.

Omarchy strips `.lua` and terminal configs from theme directories containing `.git`; `./install.sh` symlinks your working copy so `hyprland.lua` and `alacritty.toml` remain active.
