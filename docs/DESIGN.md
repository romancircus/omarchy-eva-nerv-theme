# Design & Engineering Notes: EVA-NERV v4.3 (`IREUL`)

This document explains the visual direction, diegetic terminology mapping, living MAGI animation architecture, color system, and performance engineering behind **EVA-NERV v4.3 (`IREUL`)** for Omarchy.

## 1. Visual Direction: Episode 13 (*"Lilliputian Hitcher"*)

Most Evangelion desktop rices imitate generic red-and-black mecha warnings or busy EVA-01 purple. v4.3 anchors directly on *Neon Genesis Evangelion* Episode 13 (`使徒、侵入`), where the 11th Angel — **Ireul**, a nanoscopic biological virus — infiltrates the **MAGI** supercomputer triad.

That single episode supplies a cohesive blueprint for a live system telemetry HUD:

- **Monumental geometry:** `BALTHASAR·2` (tall downward pentagon, top center), `CASPER·3` (bottom left), and `MELCHIOR·1` (bottom right) linked by thick amber bus bars with a floating amber `MAGI` label in the central black triangle.
- **Living organic-meets-rectilinear intrusion:** Ireul's colony roams smoothly across each monolith's dark-blue logic grid, spawns jumping grid-snapped satellite clusters, and fires rapid staccato micro crimson corruption flicker cells and horizontal CRT distortion tear bars — keeping the supercomputer visually alive without distracting from open windows.
- **Editorial framing:** Double teal-green horizontal rules (`#28D898`) anchor the condensed Japanese section headings (`提訴` top-left, `決議` top-right), balancing the central triad.

## 2. Diegetic NERV Terminology, 100% Real Telemetry

Every label borrows Episode 13's authentic command-room vocabulary — zero decorative cosplay filler, zero fake numbers:

| HUD Zone | Label | Live Underlying Signal |
| :--- | :--- | :--- |
| Top-Left Hero | `IREUL ▪` | Live health dot (green nominal, gold warning, crimson alert) |
| Top-Left Network | `LINK_SYS : <SSID>` | Active Wi-Fi SSID (or `WIRED` / `LOST`) |
| Top-Left Mesh | `TAILSCALE_SYS : ON/OFF` | Live `tailscale0` check (adapts to `VPN_SYS` or `MESH_SYS : DIRECT`) |
| Top-Left Power | `EX_MODE : OFF · 7.6W` | Evangelion External Mode (`OFF` = internal battery + live watts; `ON` = AC/charging) |
| Top-Left Load | `PRIORITY : B · 1.71` | Live 1-min load average mapped to `C → B → A → AA → AAA` |
| Top-Left Fleet (optional) | `FLEET_SYS` | Config-driven Tailscale peer monitor loaded from `~/.config/omarchy/eva-nerv-fleet.json` |
| Top-Right Stamp | `可決 / 審議中 / 侵入` | 3-pillar consensus verdict across Memory/Disk, Network/Mesh, and CPU/Thermals |
| Top-Right Pattern | `PATTERN : NOMINAL` | Deterministic plain-English cause (`TAILSCALE OFF`, `HIGH CPU`, `LOW BATTERY`, etc.) |
| Top-Right Votes | `M·01 \| B·02 \| C·03` | Live vote tile per MAGI brain; active border tracks the incoming bus packet |
| Top-Right Log | `ERR_LOG · 60M` | Failed systemd units (system + user) and recent `err`-level journal entries |
| Bottom Meters | `CPU · M01`, `MEM · B02`, `TEMP · M01`, `DISK · B02` | Real utilization tied to its governing MAGI node |
| Bottom Graph | `波形記録 · 2M` | Real rolling 2-minute CPU + Memory history (30 samples × 4s, zero fake sine waves) |
| Top Nav Bar | `IREUL \| CPU % · RAM % \| 活動限界 HH:MM · Watts (%)` | Real battery operational limit (`外部電源` when on AC/charging) |

## 3. Keeping Public & Private Data Separated

The open-source repository ships **zero hardcoded hostnames or personal network identifiers**. Users who want a live Tailscale fleet readout create `~/.config/omarchy/eva-nerv-fleet.json` locally (modeled on `fleet.example.json`). When that file is absent, `FLEET_SYS` stays hidden cleanly.

## 4. True 4-Color NERV CRT Palette

Standard dark terminal palettes ship royal blue and neon purple ANSI slots, which clash immediately over a black-amber-cyan MAGI backdrop. v4.3 remaps ANSI `blue` → gold-amber (`#FFD066`) and `magenta` → vermilion-orange (`#FF5C1A`), keeping only CRT black (`#000000`), amber-orange (`#FF9D2E`/`#FF8C00`), MAGI ice-cyan (`#38C4FF`/`#4AB3E2`), phosphor green (`#33FF55`), and Ireul crimson (`#FF2A1F`/`#C80010`).

> **Honest caveat:** Terminal apps that emit hardcoded **24-bit TrueColor RGB** escape sequences bypass `alacritty.toml`'s 16-color palette and keep their own colors for those spans.

## 5. Performance Engineering (Wayland / Quickshell)

Early animated prototypes using HiDPI `ctx.shadowBlur` and `sleep`-based shell polling pegged `quickshell` at **106–133% single-core CPU**. v4.3 achieves rich living motion at a fraction of that cost:

1. **Zero `ctx.shadowBlur`:** Every glow uses cheap flat fills or 2-pass low-alpha layered strokes.
2. **GPU-composited motion:** The sequential 3-node bus circuit, 20 rapid staccato micro crimson corruption flicker cells, and 3 horizontal CRT distortion tear bars run as tiny QML `Rectangle` animations — zero canvas repaint overhead!
3. **Zero-sleep telemetry:** `/proc/stat` CPU deltas are computed in QML every 4 seconds; the 2-minute history graph repaints only when a new sample arrives.
4. **Zero compositor blur or drop shadows:** `hyprland.lua` delivers `opacity = 0.78` translucent terminals with minimal fill-rate cost.

**Measured v4.3 performance (integrated-GPU Linux laptop, battery mode):**
- Overall system CPU idle: **91.3–94.3%** (`1.3–3.2%` user CPU total across cores)
- Total laptop power draw: **~7.6W** while running the live MAGI circuit, roaming virus, flicker, Tailscale fleet monitor, and error log feed

## 6. Theme-Gated Plugin Architecture & Symlink Install

Both plugins watch `~/.local/state/omarchy/current/theme.name` via `FileView`. Switching to any theme other than `eva-nerv` hides both plugins and stops every timer immediately.

Omarchy treats any theme folder inside `~/.config/omarchy/themes/` containing a `.git` directory as an untrusted clone and strips `.lua` and terminal configs. Cloning elsewhere and running `./install.sh` symlinks your working copy so `hyprland.lua` and `alacritty.toml` remain active.
