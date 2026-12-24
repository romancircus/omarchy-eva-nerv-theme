# Design & Engineering Notes: EVA-NERV v5.3 (`IREUL`)

This document describes the **v5.3 Hybrid Central MAGI** architecture — combining organic Episode 13 bio-circuit vein corrosion with horizontal CRT sync-tear gashes and live hex-dump injection — all anchored on a grim, desaturated 1995 military CRT palette.

## 1. The Option 1 + Option 2 Hybrid Core

Rather than blocky rectangles or generic cyberpunk motherboards, v5.3 layers two authentic 1995 *Evangelion* Episode 13 (`使徒、侵入`) attack signatures directly onto the flat gunmetal steel-blue MAGI monoliths:

1. **Recursive Bio-Circuit Vein Corrosion:** Each monolith seeds a deterministic multi-depth capillary tree (`~180–230` jagged branching segments) directly out of its MAGI bus entry port. Rendered in two crisp passes — dried-blood crimson `#8F080C` corrosion sheath underneath pitch-black `#000000` tapering vein cores, with subtle pulsing `#C42E14` tips — reaching further outward as real load rises and surging briefly whenever the sequential 3-node bus packet arrives.
2. **Horizontal CRT Sync-Tear Gashes & Live Hex Dumps:** Unclipped horizontal hardware-sync tears slice across each monolith and bleed past the rust-red borders into the black void. Each gash renders a pitch-black split, shifted gunmetal `#1E556E` scanline slivers, top/bottom `#8F080C`/`#C42E14` static streaks, and live-mutating blood-crimson monospace hex dumps built from real CPU, memory, temperature, and error telemetry (`ADDR_FAULT 0x0013`, `0x4B2C: CORRUPT`, `SYS_ALARM`).

## 2. Industrial 1995 CRT Palette

| Role | Hex | Purpose |
| :--- | :--- | :--- |
| CRT Void | `#000000` | Background across desktop, bar, popups, terminal, `btop`, T3 Code |
| Burnt CRT Amber | `#E07200` / `#D98C38` | Structural typography, bus bars, unified LED meters, active borders |
| Recessed Amber | `#9E5308` / `#3D1B00` | Quiet metadata, hairline dividers, inactive switch borders |
| Dark CRT Teal | `#1B7D5D` | Double horizontal rules under `提訴` and `決議` |
| Gunmetal Steel-Blue | `#1E556E` | MAGI monolith slabs (`BALTHASAR·2`, `CASPER·3`, `MELCHIOR·1`) |
| Rust-Crimson Border | `#B02A14` / `#C42E14` | Monolith perimeter, hex dumps, and critical warnings |
| Dried-Blood Crimson | `#8F080C` | Bio-circuit vein sheaths and sync-tear streaks |
| Muted Brass | `#C4921E` | Warning / deliberation states |
| Muted Phosphor Green | `#2EB04E` | Healthy link / online indicators only |

## 3. Diegetic NERV Telemetry & Privacy Separation

Every corner indicator maps deterministically to live machine state: `IREUL`, `LINK_SYS`, `TAILSCALE_SYS` (adapts to `VPN_SYS` / `MESH_SYS : DIRECT`), `EX_MODE` (battery watts / AC), `PRIORITY` (`C → AAA` + 1-min load), optional `FLEET_SYS`, `PATTERN`, recessed `M·01 / B·02 / C·03` switches, clean-margin `ERR_LOG`, unified amber `CPU · M01 / MEM · B02 / TEMP · M01 / DISK · B02` LEDs, real 2-minute `波形記録 · 2M` history graph, and red `活動限界` battery limit in the top bar.

Zero personal hostnames or network identifiers ship in this repository — copy `fleet.example.json` to `~/.config/omarchy/eva-nerv-fleet.json` locally to monitor your own Tailscale fleet.

## 4. Performance & Theme Gating

- **Zero `ctx.shadowBlur`**, zero compositor blur, zero drop shadows, zero `sleep` polling.
- **Measured on an integrated-GPU Linux laptop:** **88.5–91.8%** overall system CPU idle (`1.9–3.8%` user CPU total across cores).
- **Theme-gated:** Switching away from `eva-nerv` hides both plugins and halts every timer immediately.

Omarchy strips `.lua` and terminal configs from theme directories containing `.git`; `./install.sh` symlinks your working copy so `hyprland.lua` and `alacritty.toml` remain active.
