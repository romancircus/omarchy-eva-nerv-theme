# Design & Engineering Notes: EVA-NERV v5.0 (`IREUL`)

This document explains why earlier static/floating virus drafts felt artificial, and how **v5.0** replaces them with a real **5-state 2D cellular-automaton simulation** over a custom **VLSI silicon microprocessor texture**.

## 1. Why Static Rectangles Failed (and What Changed in v5.0)

Static blocks and sine-wave-shifted rectangles read immediately as stickers floating on top of flat blue polygons. In *Neon Genesis Evangelion* Episode 13 (`使徒、侵入`), **Ireul** behaves like a real biological/digital percolation process fighting its way across etched silicon pathways.

v5.0 splits the central MAGI core into three clean layers:

1. **Static VLSI Silicon Base (`MagiSiliconBaseCanvas`, `0%` ongoing CPU):** Loads `magi_silicon_dark.jpg` — luminous ice-cyan microprocessor traces, IC dies, pin arrays, and 45° chamfered bus lines over dark-navy `#071E30` silicon with CRT scanlines — using distinct crops inside each monolith so no two brains repeat. Framed by double-rail glowing amber conduits and the central inverted `MAGI` triangle.
2. **Real 5-State Cellular Automaton (`IreulCellularCanvas`, `240ms` @ ~4 FPS, zero `shadowBlur`):**
   - Each monolith runs its own `36 × 26` cell grid (936 cells per brain) with five living states:
     - `0` — **Healthy** (transparent, revealing the glowing cyan silicon underneath)
     - `1` — **Active Frontier** (blazing `#FF3B1F` / `#FF6B47` with occasional razor-thin horizontal scanline tears)
     - `2` — **Infected** (stepped crimson lattice `#C80010` / `#8A000C`)
     - `3` — **Necrotic Core** (hollowed-out `#040001` void formed organically inside mature infected clusters)
     - `4` — **Firewall Spark** (1-tick white-cyan `#E6FAFF` / `#7AE8FF` cross-spark flash where MAGI's firewall counter-attacks and heals a cell back to `0`)
   - Infection pressure tracks real telemetry per pillar (`BALTHASAR·2` = Memory/Disk, `CASPER·3` = Internet/Tailscale/Fleet, `MELCHIOR·1` = CPU/Thermals), and fresh breach bursts trigger whenever the sequential 3-node bus packet arrives at a monolith's port.
3. **Dark Cyan-Framed Nameplates (`MagiNameplates`):** Bold amber-gold `BALTHASAR·2`, `CASPER·3`, and `MELCHIOR·1` plates anchored away from the contested breach ports so telemetry stays razor-sharp regardless of cellular activity.

## 2. Diegetic NERV Terminology, 100% Real Telemetry

| HUD Zone | Label | Live Underlying Signal |
| :--- | :--- | :--- |
| Top-Left | `IREUL ▪` | Live health dot (green / gold / crimson) |
| Top-Left | `LINK_SYS` | Active Wi-Fi SSID (or `WIRED` / `LOST`) |
| Top-Left | `TAILSCALE_SYS` | Live `tailscale0` status (adapts to `VPN_SYS` / `MESH_SYS : DIRECT`) |
| Top-Left | `EX_MODE` | Evangelion External Mode (`OFF` battery + live watts / `ON` AC) |
| Top-Left | `PRIORITY` | Dynamic load rating (`C → B → A → AA → AAA` + 1-min load) |
| Top-Left (optional) | `FLEET_SYS` | Config-driven Tailscale peer monitor via `~/.config/omarchy/eva-nerv-fleet.json` |
| Top-Right | `可決 / 審議中 / 侵入` | 3-pillar consensus verdict stamp |
| Top-Right | `PATTERN` | Deterministic plain-English cause (`NOMINAL`, `TAILSCALE OFF`, etc.) |
| Top-Right | `M·01 \| B·02 \| C·03` | Live vote tile per brain; active border tracks the incoming bus packet |
| Top-Right | `ERR_LOG` | Failed systemd units (system + user) and recent `err`-level journal entries |
| Bottom Dock | `CPU · M01`, `MEM · B02`, `TEMP · M01`, `DISK · B02` | Real utilization tied to its governing MAGI node |
| Bottom Graph | `波形記録 · 2M` | Real rolling 2-minute CPU + Memory history (30 samples × 4s) |
| Top Nav Bar | `IREUL \| CPU % · RAM % \| 活動限界 HH:MM · Watts (%)` | Real battery operational limit (`外部電源` on AC) |

## 3. Performance Measurements (Wayland / Quickshell)

Removing `ctx.shadowBlur` and separating the static silicon canvas from the flat-`fillRect` cellular canvas keeps performance efficient even with live cellular animation across all 3 monoliths:

- **Overall CPU idle:** **88.6–91.7%** (`3.2–4.5%` user CPU total across cores)
- **Battery draw:** **~8.2W** total laptop power draw (zero compositor blur, zero drop shadows, zero `sleep`-based polling)
- **Theme-gated:** Switching to any theme other than `eva-nerv` hides both plugins and halts every timer immediately.

## 4. Public / Private Separation & Symlink Install

Zero personal hostnames or network identifiers live in this repository. Copy `fleet.example.json` to `~/.config/omarchy/eva-nerv-fleet.json` to monitor your own Tailscale fleet.

Omarchy strips `.lua` and terminal configs from theme directories containing `.git`, so `./install.sh` symlinks your working copy to keep `hyprland.lua` and `alacritty.toml` active.
