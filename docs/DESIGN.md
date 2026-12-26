# Design & Engineering Notes: EVA-NERV v5.6.0 (`IREUL`)

This document describes the **v5.4 Pure CRT Sync-Tear & Hex-Dump Intrusion** architecture — removing organic veins entirely to focus purely on authentic 1995 mainframe hardware-sync loss, multi-row live memory dumps, and sporadic CRT glitch spasms anchored on a grim, desaturated military CRT palette.

## 1. The CRT Sync-Tear & Hex-Dump Core

Rather than decorative shapes, veins, or generic cyberpunk textures, v5.4 treats the three gunmetal steel-blue MAGI monoliths as a live 1995 CRT mainframe actively losing horizontal sync under intrusion (`使徒、侵入`):

1. **Edge Sync-Tear Displacement:** Unclipped jagged `#000000` cutouts bite directly across monolith perimeter borders while displaced `#1E556E` slab shards and `#B02A14` border chips shear horizontally into the black void.
2. **Multi-Row Live Hex-Dump Injection:** Thick 4–5 row staggered tear zones sit across each monolith (strictly clear of titles, `MAGI`, and side telemetry margins). Real CPU, RAM, temperature, and error telemetry feed rolling blood-crimson monospace dumps (`MEM_DUMP`, `ERR_SYNC 0x0013`, `ADDR_FAULT 0x4B2C`, `STATUS: CORRUPTED`) every `280ms`.
3. **Interlaced Static Smears & Sporadic Spasms:** Razor-thin crimson/black horizontal static streaks (`#590508`, `#8F080C`, `#B81812`, `#C42E14`) are split into a background bed and thin foreground layer so hex text stays crisp inside the distortion. Sequential bus arrivals trigger multi-tick CRT spasms with wider horizontal displacement, extra black sync-tear slices, flaring `#E04A2A` callouts, and rare single-tick title-edge micro-glitches.

## 2. Industrial 1995 CRT Palette

| Role | Hex | Purpose |
| :--- | :--- | :--- |
| CRT Void | `#000000` | Background across desktop, bar, popups, terminal, `btop`, T3 Code |
| Burnt CRT Amber | `#E07200` / `#D98C38` | Structural typography, bus bars, unified LED meters, active borders |
| Recessed Amber | `#9E5308` / `#3D1B00` | Quiet metadata, hairline dividers, inactive switch borders |
| Dark CRT Teal | `#1B7D5D` | Double horizontal rules under `提訴` and `決議` |
| Gunmetal Steel-Blue | `#1E556E` | MAGI monolith slabs (`BALTHASAR·2`, `CASPER·3`, `MELCHIOR·1`) |
| Rust-Crimson Border | `#B02A14` / `#C42E14` | Monolith perimeter, hex dumps, and critical warnings |
| Dried-Blood Crimson | `#8F080C` / `#590508` | CRT static smears, bruised tear backing, and glitch streaks |
| Muted Brass | `#C4921E` | Warning / deliberation states |
| Muted Phosphor Green | `#2EB04E` | Healthy link / online indicators only |

## 3. Unified 2-Voice / 5-Tier "Size = Meaning" Typography

v5.6.0 eliminates every same-row font clash and `1px`–`2px` size variation by locking the entire desktop HUD, top bar pill, and popup deck to **2 typographic voices** and **5 semantic size tiers**:

| Tier | Size | Voice | Exclusive Semantic Meaning |
| :--- | :--- | :--- | :--- |
| **T0 · Monuments** | `46px` *(condensed)* | `Noto Serif CJK JP` (`0.74–0.76×`) / `Liberation Sans` (`0.66×`) | Permanent stage landmarks only (`提訴`, `決議`, `MAGI`, `BALTHASAR·2`, `CASPER·3`, `MELCHIOR·1`). |
| **T1 · Verdict Seal** | `32px` *(condensed)* | `Noto Serif CJK JP` (`0.76×`) | Consensus stamp only (`可決` / `審議中` / `侵入`). |
| **T2 · Primary KPIs** | `20px` | `JetBrainsMono Nerd Font` | System callsign (`IREUL`) and 4 headline dock KPIs (`CPU/MEM/TEMP/DISK`). |
| **T3 · Operational HUD** | `11px` *(fixed)* | `JetBrainsMono Nerd Font` | **All** operational UI & telemetry (`800 / 0.8` for headers & switches, `700 / 0.3` for live rows, monolith subtitles, top bar pill, and popup controls). |
| **T4 · Machine Artifacts** | `9px` | `JetBrainsMono Nerd Font` | Non-HUD machine noise & chart scales only (hex dumps, void fault callouts, Y-axis ticks, popup footer). |

The top bar renders `活動限界` / `外部電源` / `内部電源` in true condensed Matisse serif (zero thin CJK fallback) while the bottom dock unifies on `HISTORY · 2M` aligned on a single continuous baseline across all 5 columns. Mirror symmetry holds across `260px` corner columns, `172px` `FLEET_SYS` / `ERR_LOG` panels, and the `200px` `M·01 / B·02 / C·03` switch row.

Every corner indicator maps deterministically to live machine state: `IREUL`, `LINK_SYS`, `TAILSCALE_SYS` (adapts to `VPN_SYS` / `MESH_SYS : DIRECT`), `EX_MODE` (battery watts / AC), `PRIORITY` (`C → AAA` + 1-min load), optional `FLEET_SYS`, `PATTERN`, recessed `M·01 / B·02 / C·03` switches, clean-margin `ERR_LOG`, unified amber `CPU · M01 / MEM · B02 / TEMP · M01 / DISK · B02` LEDs, real 2-minute `波形記録 · 2M` history graph, and red `活動限界` battery limit in the top bar.

Zero personal hostnames or network identifiers ship in this repository — copy `fleet.example.json` to `~/.config/omarchy/eva-nerv-fleet.json` locally to monitor your own Tailscale fleet.

## 4. Performance & Theme Gating

- **Zero `ctx.shadowBlur`**, **zero 60-FPS continuous animations**, zero compositor blur, zero drop shadows, zero `sleep` polling.
- **Unified stepped CRT clock (`crtClockTimer`):** Drives the 3-node bus transfer, status dot blink, and corruption mutations from one battery-aware timer (`140ms` bus / `280ms` glitch on AC; `250ms` bus / `750ms` glitch on battery).
- **Measured on an integrated-GPU Linux laptop (battery, `56%`, unplugged):** **92.2–96.9%** overall system CPU idle (**0.0–4.2%** user CPU across cores), **`quickshell` single-core CPU 5.0–21.0% (~15.4% avg)**, and **~4.6–5.1W** total laptop power draw (down from `7.23W` with continuous animations).
- **Theme-gated:** Switching away from `eva-nerv` hides both plugins and halts every timer immediately.

Omarchy strips `.lua` and terminal configs from theme directories containing `.git`; `./install.sh` symlinks your working copy so `hyprland.lua` and `alacritty.toml` remain active.
