# Design & Engineering Notes: EVA-NERV v4.1 (`IREUL`)

This document explains the visual direction, information-density decisions, color math, and performance engineering behind **EVA-NERV v4.1 (`IREUL`)** for Omarchy.

## 1. Visual Direction: Episode 13 (*"Lilliputian Hitcher"*)

Most Evangelion desktop rices imitate generic red-and-black mecha warnings or busy EVA-01 purple. Instead, v4.1 anchors directly on *Neon Genesis Evangelion* Episode 13 (`使徒、侵入`), where the 11th Angel — **Ireul**, a nanoscopic biological virus — infiltrates the **MAGI** supercomputer triad.

That single episode supplies a remarkably coherent blueprint for a live system telemetry HUD:

- **Monumental geometry:** `BALTHASAR·2` (tall downward pentagon, top center), `CASPER·3` (bottom left), and `MELCHIOR·1` (bottom right) linked by thick amber bus bars with a floating amber `MAGI` label in the central black triangle.
- **Organic-meets-rectilinear intrusion:** Rather than scattered decorative blocks, Ireul's colony grows as connected, stepped, crimson-and-black branches radiating off an interior breach spine along the monolith's dark-blue logic grid. Mapping colony size to real load makes pressure immediately visible in peripheral vision — zero reading required.
- **Editorial framing:** Double teal-green horizontal rules (`#28D898`) anchor the condensed Japanese section headings (`提訴` top-left, `決議` top-right), balancing the central triad without competing for attention.

## 2. The Zero-Noise HUD Rule

Early prototypes looked convincingly anime-inspired on a screenshot, yet failed as a daily workstation because they kept decorative filler on screen. Every element in v4.1 passed a strict operator audit: *"Does this tell me something real about my machine right now, without duplicating the bar?"*

| Element (Earlier Draft) | Problem | v4.1 Zero-Noise Replacement |
| :--- | :--- | :--- |
| `CODE : 263`, `FILE : MAGI_SYS`, `PRIORITY : AAA` | Static anime cosplay strings with zero operational meaning | Real machine essentials: active **Wi-Fi SSID**, **Tailscale/VPN mesh state**, live **battery wattage (or AC)**, and **1-min load average** |
| `SYNC : 92.9%` / `同調` | Synthetic weighted formula disguised as a real metric | Real **CPU %**, **RAM %**, **power draw**, and **battery remaining** |
| `NORMAL / SLOW / STOP` button row | Redundant alongside the main verdict stamp | Single iconic double-framed stamp (`可決` / `審議中` / `侵入`) + **one plain-English reason line** (`ALL NOMINAL`, `TAILSCALE DOWN`, `HIGH CPU`, `LOW BATTERY`, etc.) |
| Large desktop date readout | Duplicated the clock/date already visible in the top bar | Removed |
| Continuous fake A10 sine-wave oscilloscope | Pretty motion, zero diagnostic value, wasted CPU wakeups | **Real rolling 2-minute CPU + Memory history graph** (30 samples × 4s, zero animation timer) |
| Top-bar duplicate clock & fake sync badge | Redundant beside Omarchy's native clock | `IREUL \| CPU % · RAM % \| Watts · Time Remaining (Battery %)` |

## 3. True 4-Color NERV CRT Palette

Standard dark terminal palettes ship royal blue and neon purple ANSI slots. In a translucent terminal floating over a black-amber-cyan MAGI backdrop, those colors break visual cohesion immediately.

v4.1 strips royal blue and neon purple out of the 16-color palette completely:

| Role | Hex | Usage |
| :--- | :--- | :--- |
| CRT Void | `#000000` | Background across desktop, bar, popups, terminal, `btop`, T3 Code |
| Amber-Orange | `#FF9D2E` / `#FF8C00` | Primary foreground, borders, active frame, MAGI bus bars |
| Gold-Amber (ANSI `blue`) | `#FFD066` | Replaces royal blue for directories, headings, and info accents |
| Vermilion-Orange (ANSI `magenta`) | `#FF5C1A` | Replaces neon purple for syntax accents and secondary tags |
| MAGI Ice-Cyan (ANSI `cyan`) | `#38C4FF` / `#4AB3E2` | Monolith base fill, memory series, links |
| Phosphor Green (ANSI `green`) | `#33FF55` | Nominal CPU, healthy links, `ALL NOMINAL` status |
| Ireul Crimson (ANSI `red`) | `#FF2A1F` / `#C80010` | Viral intrusion colonies, critical alerts, `侵入` state |

> **Honest caveat:** Terminal apps that emit hardcoded **24-bit TrueColor RGB** escape sequences (rather than ANSI 0–15) bypass `alacritty.toml`'s palette mapping and keep their own colors for those specific spans.

## 4. Performance Engineering (Wayland / Quickshell)

The first animated prototype looked sharp on a desktop monitor but suffered severe overhead on battery-powered integrated graphics:

1. **Software `ctx.shadowBlur` on HiDPI `Canvas`:** Drawing blurred strokes every frame inside Qt Quick's CPU-bound 2D canvas saturated a full core (`106–133%` single-core CPU in early measurements).
   - **Fix:** Eliminated **100%** of `ctx.shadowBlur` calls. Glow effects are replaced with crisp flat fills or lightweight 2-pass layered strokes (one wide low-alpha stroke beneath a thin solid stroke).
2. **`sleep`-based bash polling:** Spawning `sleep 0.25` inside shell commands to measure `/proc/stat` CPU deltas blocked subprocesses unnecessarily.
   - **Fix:** Switched to an instant zero-sleep reader that outputs raw `/proc/stat` totals/idle every 4 seconds and computes the delta directly in QML.
3. **Continuous canvas wave timers:** Redrawing a full oscilloscope canvas at 4–6 FPS kept the UI thread constantly waking up.
   - **Fix:** Replaced the sine wave with a 30-sample real history graph that repaints **only** when new telemetry arrives (every 4 seconds).
4. **Compositor blur & drop shadows:** Disabled Hyprland `blur` and `shadow` inside `hyprland.lua` while keeping crisp `opacity = 0.78` terminal translucency — yielding a clear see-through MAGI backdrop with minimal GPU fill-rate cost.

**Measured impact (v4.1 on an integrated-GPU Linux laptop, battery mode):**
- Overall system CPU idle rose to **93–95%** (`~1.0–1.5%` user CPU total across cores)
- Total laptop power draw dropped to **~6.6W** while running the live MAGI backdrop and top-bar HUD

*(Note: Two tiny GPU-composited micro-animations — the amber bus pulse and the `IREUL` status dot — remain enabled for ambient life. On ultra-low-power setups, removing those two `Animation.Infinite` blocks drops `quickshell` idle CPU close to 0%.)*

## 5. Theme-Gated Plugin Architecture

Both `ireul.eva-deck` and `ireul.eva-bar` watch `~/.local/state/omarchy/current/theme.name` via `FileView`. The moment you switch to any theme other than `eva-nerv`:

- `evaActive` flips to `false`
- Both windows/pills collapse to hidden (`visible: false`)
- All polling timers stop immediately (`running: root.evaActive`)

You can keep both plugins enabled permanently in Omarchy without leaking visual artifacts or CPU cycles into your other themes.

## 6. Why `./install.sh` Uses Symlinks

Omarchy treats any folder inside `~/.config/omarchy/themes/` that contains a `.git` directory as an untrusted third-party clone and strips executable or launcher-bearing files (`hyprland.lua`, `alacritty.toml`, `neovim.lua`, `vscode.json`). Cloning elsewhere and symlinking into `~/.config/omarchy/themes/eva-nerv` signals to Omarchy that this is your own audited working copy, preserving crisp `0px` window geometry, zero blur, and translucent terminals cleanly.
