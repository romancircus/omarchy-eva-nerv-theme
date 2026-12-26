import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
  id: root

  property var shell: null
  property var manifest: null

  readonly property string homeDir: Quickshell.env("HOME")
  readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (homeDir + "/.local/state")
  readonly property string themeNamePath: stateHome + "/omarchy/current/theme.name"

  // Grim desaturated industrial 1995 CRT palette (zero pastel/candy/pink/Skittles)
  readonly property color colVoid: "#000000"
  readonly property color colAmber: "#E07200"
  readonly property color colAmberBright: "#D98C38"
  readonly property color colAmberDim: "#3D1B00"
  readonly property color colAmberText: "#9E5308"
  readonly property color colTealRule: "#1B7D5D"
  readonly property color colMagiCyan: "#1E556E"
  readonly property color colMagiBorder: "#C42E14"
  readonly property color colIreulRed: "#8F080C"
  readonly property color colGoldStamp: "#C4921E"
  readonly property color colGreen: "#2EB04E"
  readonly property color colInk: "#D99B4E"

  // 2-Voice Typography: Ceremonial Display (Canvas Monuments Only) + Unified Technical HUD
  readonly property string fontMatisse: "Noto Serif CJK JP"
  readonly property string fontMonolith: "Liberation Sans"
  readonly property string fontHud: "JetBrainsMono Nerd Font"

  // Strict 5-Tier "Size = Meaning" Scale (Zero Ad-Hoc Sizes: 10px, 12px, 14px eliminated)
  readonly property int typeMonument: 46   // T0: Architectural landmarks (提訴, 決議, MAGI, Monoliths)
  readonly property int typeVerdict: 32    // T1: Consensus stamp (可決 / 審議中 / 侵入)
  readonly property int typePrimary: 20    // T2: Headline KPIs & system callsign (IREUL, 17%, 51%, 37°C, 65%)
  readonly property int typeHud: 11        // T3: ALL operational UI (headers 800/0.8, telemetry rows 700/0.3)
  readonly property int typeArtifact: 9    // T4: Non-HUD machine artifacts (hex dumps, void callouts, graph axis)

  // Strict 3-Tier Tracking Contract
  readonly property real trackHeader: 0.8
  readonly property real trackBody: 0.3
  readonly property real trackTight: 0.0

  property string themeSlug: ""
  property bool evaActive: themeSlug === "eva-nerv"

  // Instant zero-sleep telemetry state
  property real prevCpuTotal: 0
  property real prevCpuIdle: 0
  property real cpuPct: 0
  property int tempC: 0
  property real memPct: 0
  property int diskPct: 0
  property string load1m: "0.00"
  readonly property real load1Num: { var n = parseFloat(load1m); return isNaN(n) ? 0.0 : n }
  property bool hasBat: false
  property string batStatus: "Unknown"
  property int battPct: 100
  property int battRemainSec: -1
  property real drawWatts: 0.0
  property bool acOnline: true
  property bool netOk: true
  property string wifiSsid: ""
  property string meshLabel: "DIRECT"
  property bool meshOk: true
  property bool meshExpected: false

  // Optional config-driven Tailscale fleet status (~/.config/omarchy/eva-nerv-fleet.json)
  property var fleetNodes: []
  readonly property int fleetOnlineCount: {
    var n = 0
    for (var i = 0; i < fleetNodes.length; i++) {
      if (fleetNodes[i].online) n += 1
    }
    return n
  }

  // Live systemd failed units & recent error journal entries
  property var errLogs: []

  // Living cellular-automaton MAGI circuit state (zero shadowBlur)
  property int virusTick: 0
  property int crtClockStep: 0
  property int busSeqIdx: 0
  property int activeBusLeg: 0
  property int busCycleCount: 0
  property int pendingPulseLeg: -1
  property real legProgress: 0.0
  property bool legFlashing: false
  readonly property bool virusPacketMode: (hasReject || hasWarn || emergencyMode || (busCycleCount % 2 === 1))
  readonly property int fleetOfflineCount: Math.max(0, fleetNodes.length - fleetOnlineCount)

  // Rolling 2-minute real history buffers (30 samples x 4s)
  property var cpuHist: []
  property var memHist: []
  property int histRev: 0

  readonly property real pressureRatio: Math.max(0.0, Math.min(1.0, (cpuPct * 0.55 + memPct * 0.45) / 100.0))

  // Real MAGI node loads drive the rectilinear Ireul crimson/black intrusion colonies
  readonly property real balthasarLoad: Math.max(0.05, Math.min(1.0, memPct * 0.72 / 100.0 + diskPct * 0.28 / 100.0))
  readonly property real melchiorLoad: Math.max(0.05, Math.min(1.0, cpuPct / 100.0))
  readonly property real casperLoad: !netOk ? 1.0 : ((meshExpected && !meshOk) ? 0.72 : Math.max(0.08, Math.min(0.42, pressureRatio * 0.42)))

  // 3-pillar real MAGI votes
  readonly property string balthasarVote: (memPct < 78 && diskPct < 88) ? "AGREE" : ((memPct < 90 && diskPct < 95) ? "WARN" : "REJECT")
  readonly property string casperVote: !netOk ? "REJECT" : ((meshExpected && !meshOk) ? "WARN" : "AGREE")
  readonly property string melchiorVote: (cpuPct < 65 && tempC < 78) ? "AGREE" : ((cpuPct < 88 && tempC < 90) ? "WARN" : "REJECT")

  readonly property bool emergencyMode: !netOk || (!acOnline && hasBat && battPct <= 20) || cpuPct >= 88 || tempC >= 88 || memPct >= 90 || diskPct >= 95
  readonly property bool hasReject: melchiorVote === "REJECT" || balthasarVote === "REJECT" || casperVote === "REJECT"
  readonly property bool hasWarn: !hasReject && !emergencyMode && (melchiorVote === "WARN" || balthasarVote === "WARN" || casperVote === "WARN")

  // Episode 13 決議 stamp text & color
  readonly property string verdictJp: hasReject || emergencyMode ? "侵入" : (hasWarn ? "審議中" : "可決")
  readonly property color verdictColor: hasReject || emergencyMode ? colMagiBorder : (hasWarn ? colGoldStamp : colMagiCyan)

  // Single deterministic Episode 13 PATTERN readout
  readonly property string patternLineText: {
    if (!netOk) return "PATTERN : LINK LOST"
    if (!acOnline && hasBat && battPct <= 20) return "PATTERN : LOW BATTERY"
    if (cpuPct >= 88 || tempC >= 88) return "PATTERN : HIGH CPU"
    if (memPct >= 90) return "PATTERN : MEM CRITICAL"
    if (diskPct >= 95) return "PATTERN : DISK CRITICAL"
    if (meshExpected && !meshOk) return meshLabel === "TAILSCALE DOWN" ? "PATTERN : TAILSCALE OFF" : "PATTERN : MESH OFF"
    if (cpuPct >= 65 || tempC >= 78) return "PATTERN : CPU ELEVATED"
    if (memPct >= 78) return "PATTERN : HIGH MEMORY"
    if (diskPct >= 88) return "PATTERN : DISK LOW"
    return "PATTERN : NOMINAL"
  }

  readonly property color verdictReasonColor: (hasReject || emergencyMode) ? colMagiBorder : (hasWarn ? colGoldStamp : colGreen)

  // Formatted top-left diegetic NERV subsystem lines (100% real telemetry)
  readonly property string linkLineText: wifiSsid !== "" ? ("LINK_SYS : " + wifiSsid) : (netOk ? "LINK_SYS : WIRED" : "LINK_SYS : LOST")
  readonly property color netLineColor: !netOk ? colMagiBorder : colAmberBright

  readonly property string tailscaleLineText: {
    if (meshLabel === "TAILSCALE UP") return "TAILSCALE_SYS : ON"
    if (meshLabel === "TAILSCALE DOWN") return "TAILSCALE_SYS : OFF"
    if (meshLabel === "VPN UP") return "VPN_SYS : ON"
    return "MESH_SYS : DIRECT"
  }
  readonly property color meshLineColor: (meshExpected && !meshOk) ? colGoldStamp : (meshExpected && meshOk ? colGreen : colAmberText)

  readonly property string exModeLineText: {
    if (!acOnline && hasBat) return drawWatts > 0.1 ? ("EX_MODE : OFF · " + drawWatts.toFixed(1) + "W") : "EX_MODE : OFF"
    if (acOnline && hasBat && batStatus === "Charging") return "EX_MODE : ON · CHG"
    return "EX_MODE : ON · AC"
  }

  readonly property string priorityGrade: {
    if (hasReject || emergencyMode || load1Num >= 5.0) return "AAA"
    if (hasWarn || load1Num >= 3.5) return "AA"
    if (load1Num >= 2.0) return "A"
    if (load1Num >= 0.8) return "B"
    return "C"
  }
  readonly property string priorityLineText: "PRIORITY : " + priorityGrade + " · " + load1m
  readonly property color priorityColor: priorityGrade === "AAA" ? colMagiBorder : ((priorityGrade === "AA" || priorityGrade === "A") ? colGoldStamp : colAmberText)

  readonly property string casperMetaText: {
    if (!netOk) return "LINK LOST"
    if (meshLabel === "TAILSCALE UP") return "NET OK · TAILSCALE ON"
    if (meshLabel === "TAILSCALE DOWN") return "NET OK · TAILSCALE OFF"
    if (meshLabel === "VPN UP") return "NET OK · VPN ON"
    return "NET OK · DIRECT"
  }

  readonly property color statusDotColor: (hasReject || emergencyMode) ? colMagiBorder : (hasWarn ? colGoldStamp : colGreen)

  function parseTelemetry(raw) {
    var lines = String(raw || "").split("\n")
    var parsedFleet = []
    var parsedErrs = []
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i].trim()
      if (line.indexOf("STAT=") === 0) {
        var parts = line.slice(5).trim().split(/\s+/)
        if (parts.length >= 2) {
          var tot = parseFloat(parts[0])
          var idl = parseFloat(parts[1])
          if (!isNaN(tot) && !isNaN(idl)) {
            if (root.prevCpuTotal > 0 && tot > root.prevCpuTotal) {
              var dt = tot - root.prevCpuTotal
              var di = idl - root.prevCpuIdle
              root.cpuPct = Math.max(0, Math.min(100, (100 * (dt - di)) / dt))
            }
            root.prevCpuTotal = tot
            root.prevCpuIdle = idl
          }
        }
      }
      else if (line.indexOf("TEMP=") === 0) { var tc = parseInt(line.slice(5), 10); if (!isNaN(tc)) root.tempC = tc }
      else if (line.indexOf("MEM=") === 0) { var m = parseFloat(line.slice(4)); if (!isNaN(m)) root.memPct = Math.max(0, Math.min(100, m)) }
      else if (line.indexOf("DISK=") === 0) { var dk = parseInt(line.slice(5), 10); if (!isNaN(dk)) root.diskPct = Math.max(0, Math.min(100, dk)) }
      else if (line.indexOf("LOAD=") === 0) { var ld = line.slice(5).trim(); if (ld) root.load1m = ld }
      else if (line.indexOf("AC=") === 0) { root.acOnline = line.slice(3) === "1" }
      else if (line.indexOf("HAS_BAT=") === 0) { root.hasBat = line.slice(8) === "1" }
      else if (line.indexOf("BAT_STATUS=") === 0) { root.batStatus = line.slice(11).trim() || "Unknown" }
      else if (line.indexOf("BAT=") === 0) { var b = parseInt(line.slice(4), 10); if (!isNaN(b)) root.battPct = Math.max(0, Math.min(100, b)) }
      else if (line.indexOf("REM=") === 0) { var rem = parseInt(line.slice(4), 10); root.battRemainSec = isNaN(rem) ? -1 : rem }
      else if (line.indexOf("WATTS=") === 0) { var w = parseFloat(line.slice(6)); root.drawWatts = isNaN(w) ? 0.0 : Math.max(0, w) }
      else if (line.indexOf("NET=") === 0) { root.netOk = line.slice(4) === "1" }
      else if (line.indexOf("WIFI=") === 0) { root.wifiSsid = line.slice(5).trim() }
      else if (line.indexOf("MESH=") === 0) { root.meshLabel = line.slice(5).trim() || "DIRECT" }
      else if (line.indexOf("MESH_OK=") === 0) { root.meshOk = line.slice(8) === "1" }
      else if (line.indexOf("MESH_EXP=") === 0) { root.meshExpected = line.slice(9) === "1" }
      else if (line.indexOf("FLEET=") === 0) {
        var fp = line.slice(6).split("|")
        if (fp.length >= 2) {
          parsedFleet.push({ label: fp[0].trim(), online: fp[1].trim() === "1" })
        }
      }
      else if (line.indexOf("ERRLOG=") === 0) {
        var el = line.slice(7).trim()
        if (el) parsedErrs.push(el)
      }
    }

    root.fleetNodes = parsedFleet
    root.errLogs = parsedErrs.slice(0, 3)

    var ch = root.cpuHist.slice()
    var mh = root.memHist.slice()
    ch.push(root.cpuPct)
    mh.push(root.memPct)
    if (ch.length > 30) ch.shift()
    if (mh.length > 30) mh.shift()
    root.cpuHist = ch
    root.memHist = mh
    root.histRev += 1
  }

  FileView {
    path: root.themeNamePath
    watchChanges: true
    preload: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      root.themeSlug = String(text() || "").trim().toLowerCase()
      if (root.themeSlug === "eva-nerv") {
        if (!statsProc.running) statsProc.running = true
      }
    }
    onLoadFailed: root.themeSlug = ""
  }

  // Zero-sleep instant telemetry reader (runs every 4s only when eva-nerv is active)
  Process {
    id: statsProc
    command: [
      "bash", "-c",
      "awk '/^cpu /{t=$2+$3+$4+$5+$6+$7+$8; i=$5+$6; print \"STAT=\"t\" \"i; exit}' /proc/stat; " +
      "awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{if(t>0) printf \"MEM=%.1f\\n\", 100*(t-a)/t; else print \"MEM=0\"}' /proc/meminfo; " +
      "df --output=pcent / 2>/dev/null | awk 'NR==2{gsub(/[^0-9]/,\"\"); print \"DISK=\"($0==\"\"?0:$0)}'; " +
      "awk '{print \"LOAD=\"$1}' /proc/loadavg; " +
      "temp=0; for z in /sys/class/thermal/thermal_zone*; do [ -d \"$z\" ] || continue; zt=$(cat \"$z/type\" 2>/dev/null); case \"$zt\" in x86_pkg_temp|k10temp|coretemp|acpitz) t=$(cat \"$z/temp\" 2>/dev/null || echo 0); if [ \"$t\" -gt 0 ] 2>/dev/null; then temp=$((t/1000)); break; fi ;; esac; done; if [ \"$temp\" -eq 0 ]; then for z in /sys/class/thermal/thermal_zone*; do [ -f \"$z/temp\" ] || continue; t=$(cat \"$z/temp\" 2>/dev/null || echo 0); if [ \"$t\" -gt 0 ] 2>/dev/null; then temp=$((t/1000)); break; fi; done; fi; echo \"TEMP=$temp\"; " +
      "ac=0; for p in /sys/class/power_supply/AC*/online /sys/class/power_supply/ADP*/online; do [ -f \"$p\" ] && [ \"$(cat \"$p\" 2>/dev/null)\" = \"1\" ] && ac=1; done; " +
      "has_bat=0; bat=100; bstat=Unknown; rem=-1; watts=0; " +
      "for d in /sys/class/power_supply/BAT*; do [ -d \"$d\" ] || continue; has_bat=1; " +
      "[ -f \"$d/capacity\" ] && bat=$(cat \"$d/capacity\" 2>/dev/null); " +
      "[ -f \"$d/status\" ] && bstat=$(cat \"$d/status\" 2>/dev/null); " +
      "pw=0; if [ -f \"$d/power_now\" ]; then pw=$(cat \"$d/power_now\" 2>/dev/null || echo 0); " +
      "elif [ -f \"$d/current_now\" ] && [ -f \"$d/voltage_now\" ]; then cn=$(cat \"$d/current_now\" 2>/dev/null || echo 0); vn=$(cat \"$d/voltage_now\" 2>/dev/null || echo 0); pw=$(awk -v c=\"$cn\" -v v=\"$vn\" 'BEGIN{printf \"%.0f\", (c*v)/1000000}'); fi; " +
      "if [ \"$pw\" -gt 100000 ] 2>/dev/null; then watts=$(awk -v p=\"$pw\" 'BEGIN{printf \"%.1f\", p/1000000}'); fi; " +
      "if [ \"$ac\" = \"0\" ] && [ \"$pw\" -gt 100000 ] 2>/dev/null; then " +
      "if [ -f \"$d/energy_now\" ]; then en=$(cat \"$d/energy_now\" 2>/dev/null || echo 0); rem=$(( (en * 3600) / pw )); " +
      "elif [ -f \"$d/charge_now\" ] && [ -f \"$d/current_now\" ]; then ch=$(cat \"$d/charge_now\" 2>/dev/null || echo 0); cn=$(cat \"$d/current_now\" 2>/dev/null || echo 0); [ \"$cn\" -gt 10000 ] 2>/dev/null && rem=$(( (ch * 3600) / cn )); fi; fi; break; done; " +
      "[ \"$has_bat\" = \"0\" ] && ac=1; " +
      "echo \"AC=$ac\"; echo \"HAS_BAT=$has_bat\"; echo \"BAT=$bat\"; echo \"BAT_STATUS=$bstat\"; echo \"REM=$rem\"; echo \"WATTS=$watts\"; " +
      "net=0; ip route get 1.1.1.1 >/dev/null 2>&1 && net=1; echo \"NET=$net\"; " +
      "wifi=\"\"; if command -v nmcli >/dev/null 2>&1; then wifi=$(nmcli -t -f active,ssid dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{sub(/^yes:/,\"\"); print; exit}'); fi; if [ -z \"$wifi\" ] && command -v iwgetid >/dev/null 2>&1; then wifi=$(iwgetid -r 2>/dev/null || true); fi; echo \"WIFI=$wifi\"; " +
      "mesh=DIRECT; mok=1; mexp=0; " +
      "if ip link show tailscale0 2>/dev/null | grep -q 'UP'; then mesh=\"TAILSCALE UP\"; mok=1; mexp=1; " +
      "elif command -v tailscale >/dev/null 2>&1; then mesh=\"TAILSCALE DOWN\"; mok=0; mexp=1; " +
      "elif ip -o link show up 2>/dev/null | grep -qE ' (wg[0-9a-zA-Z_-]*|tun[0-9a-zA-Z_-]*):'; then mesh=\"VPN UP\"; mok=1; mexp=1; fi; " +
      "echo \"MESH=$mesh\"; echo \"MESH_OK=$mok\"; echo \"MESH_EXP=$mexp\"; " +
      "fcfg=\"${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/eva-nerv-fleet.json\"; " +
      "if [ -f \"$fcfg\" ] && command -v tailscale >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then " +
      "tsj=$(tailscale status --json 2>/dev/null || true); " +
      "if [ -n \"$tsj\" ]; then jq -r --argjson ts \"$tsj\" '(.peers // [])[] | . as $p | ([($ts.Self // {}), (($ts.Peer // {}) | .[])] | map(select(((.HostName // \"\") | test($p.match; \"i\")) or ((.DNSName // \"\") | test($p.match; \"i\")))) | any(.Online == true)) as $on | \"FLEET=\" + ($p.label // \"NODE\") + \"|\" + (if $on then \"1\" else \"0\" end)' \"$fcfg\" 2>/dev/null || true; fi; fi; " +
      "{ systemctl --failed --no-legend --plain 2>/dev/null | awk '{print \"FAIL \" $1}'; " +
      "systemctl --user --failed --no-legend --plain 2>/dev/null | awk '{print \"FAIL \" $1}'; " +
      "journalctl -q -p err --since \"60 minutes ago\" --no-pager -n 3 -o short-iso 2>/dev/null | grep -v '^-- ' | awk '{t=substr($1,12,5); $1=\"\"; $2=\"\"; sub(/^ +/,\"\"); if($0!=\"\") print \"ERR \" t \" \" $0}'; } | awk '!seen[$0]++' | head -n 3 | while IFS= read -r el; do printf 'ERRLOG=%.34s\\n' \"$el\"; done"
    ]
    stdout: StdioCollector {
      onStreamFinished: root.parseTelemetry(text)
    }
  }

  // Theme-gated 4s telemetry poll + lightweight 2s Ireul virus mutation tick
  Timer {
    interval: 4000
    running: root.evaActive
    repeat: true
    onTriggered: {
      if (!statsProc.running) statsProc.running = true
    }
  }

  // Unified 1995 CRT stepped clock — ZERO 60-FPS animations!
  // AC: 140ms (~7.1 Hz) bus steps, glitch every 2nd tick (280ms ~3.6 FPS)
  // Battery: 250ms (4 Hz) bus steps, glitch every 3rd tick (750ms ~1.3 FPS)
  Timer {
    id: crtClockTimer
    interval: root.acOnline ? 140 : 250
    running: root.evaActive
    repeat: true
    onTriggered: {
      root.crtClockStep = (root.crtClockStep + 1) % 100000

      // 21-step sequential 3-leg bus circuit:
      // 0..7: Leg 0 travel, 8: Leg 0 flash
      // 9..13: Leg 1 travel, 14: Leg 1 flash
      // 15..19: Leg 2 travel, 20: Leg 2 flash
      var s = root.busSeqIdx
      if (s < 8) {
        root.activeBusLeg = 0; root.legFlashing = false; root.legProgress = s / 7.0
      } else if (s === 8) {
        root.activeBusLeg = 0; root.legFlashing = true; root.legProgress = 1.0; root.pendingPulseLeg = 0
      } else if (s < 14) {
        root.activeBusLeg = 1; root.legFlashing = false; root.legProgress = (s - 9) / 4.0
      } else if (s === 14) {
        root.activeBusLeg = 1; root.legFlashing = true; root.legProgress = 1.0; root.pendingPulseLeg = 1
      } else if (s < 20) {
        root.activeBusLeg = 2; root.legFlashing = false; root.legProgress = (s - 15) / 4.0
      } else {
        root.activeBusLeg = 2; root.legFlashing = true; root.legProgress = 1.0; root.pendingPulseLeg = 2
        root.busCycleCount = (root.busCycleCount + 1) % 1000
      }
      root.busSeqIdx = (s + 1) % 21

      // Glitch mutation cadence: 280ms on AC (every 2 ticks), 750ms on battery (every 3 ticks)
      var glitchDiv = root.acOnline ? 2 : 3
      if (root.crtClockStep % glitchDiv === 0) {
        root.virusTick = (root.virusTick + 1) % 100000
      }
    }
  }

  // Matisse-EB horizontally condensed Japanese text (zero shadowBlur)
  component MatisseCanvas: Canvas {
    property string label: ""
    property color textColor: root.colAmber
    property int fontPx: 22
    property real xScaleVal: 0.70
    property string alignMode: "left"

    onLabelChanged: requestPaint()
    onTextColorChanged: requestPaint()
    onFontPxChanged: requestPaint()
    onXScaleValChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
      var ctx = getContext("2d")
      ctx.clearRect(0, 0, width, height)
      if (!label || width <= 0 || height <= 0) return
      ctx.save()
      ctx.font = "900 " + fontPx + "px 'Noto Serif CJK JP', serif"
      ctx.fillStyle = textColor
      ctx.textBaseline = "middle"
      var scaledW = ctx.measureText(label).width * xScaleVal
      var x = alignMode === "center" ? (width - scaledW) / 2 : (alignMode === "right" ? width - scaledW : 0)
      ctx.translate(x, height / 2)
      ctx.scale(xScaleVal, 1.0)
      ctx.textAlign = "left"
      ctx.fillText(label, 0, 1)
      ctx.restore()
    }
  }

  // Episode 13 double teal-green horizontal rule
  component DoubleTealBar: Item {
    height: 7
    Rectangle { anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 2; color: root.colTealRule }
    Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 2; color: root.colTealRule }
  }

  // Discrete segmented LED meter (zero shadowBlur, event-driven)
  component SegmentedLedBar: Canvas {
    property real valueRatio: 0.25
    property color litColor: root.colGreen
    property int segments: 14

    onValueRatioChanged: requestPaint()
    onLitColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
      var ctx = getContext("2d")
      ctx.clearRect(0, 0, width, height)
      if (width <= 4 || height <= 4) return
      var gap = 3
      var segW = (width - gap * (segments - 1)) / segments
      var litCount = Math.round(Math.max(0, Math.min(1, valueRatio)) * segments)
      for (var i = 0; i < segments; i++) {
        ctx.fillStyle = i < litCount
          ? (i >= segments - 2 ? "#B81812" : (i >= segments - 5 ? "#C45E00" : litColor))
          : "#1A0B00"
        ctx.fillRect(i * (segW + gap), 0, Math.max(2, segW), height)
      }
    }
  }

  // v5.4 Pure Option 1 Episode 13 MAGI Stage: CRT Sync-Tear & Live Hex-Dump Intrusion
  // Zero bio-veins, zero shadowBlur, zero gradients — grim 1995 NERV mainframe corruption
  component IreulSyncTearCanvas: Canvas {
    property int tick: 0
    property int pulseLeg: -1
    property int focusNode: 0
    property real loadB: 0.30
    property real loadC: 0.15
    property real loadM: 0.25
    property int cpuInt: 5
    property int memInt: 30
    property int tempInt: 40
    property int errCount: 0
    property string voteB: "AGREE"
    property string voteC: "AGREE"
    property string voteM: "AGREE"
    property string metaB: ""
    property string metaC: ""
    property string metaM: ""

    property real surgeB: 0.0
    property real surgeC: 0.0
    property real surgeM: 0.0

    // Allocation-free deterministic hash in [0, 1)
    function h01(a, b, c) {
      var x = (a * 374761393 + b * 668265263 + c * 2147483647) | 0
      x = Math.imul(x ^ (x >>> 13), 1274126177)
      x = x ^ (x >>> 16)
      return (x >>> 0) / 4294967296
    }

    function hex2(n) {
      var v = ((Math.floor(n) % 256) + 256) % 256
      return v.toString(16).toUpperCase().padStart(2, "0")
    }
    function hex4(n) {
      var v = ((Math.floor(n) % 65536) + 65536) % 65536
      return v.toString(16).toUpperCase().padStart(4, "0")
    }

    Component.onCompleted: requestPaint()

    onTickChanged: {
      surgeB *= 0.65
      surgeC *= 0.65
      surgeM *= 0.65
      requestPaint()
    }

    onPulseLegChanged: {
      if (pulseLeg === 0) surgeM = 1.0
      else if (pulseLeg === 1) surgeB = 1.0
      else if (pulseLeg === 2) surgeC = 1.0
    }

    onVoteBChanged: requestPaint()
    onVoteCChanged: requestPaint()
    onVoteMChanged: requestPaint()
    onMetaBChanged: requestPaint()
    onMetaCChanged: requestPaint()
    onMetaMChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
      var ctx = getContext("2d")
      ctx.fillStyle = "#000000"
      ctx.fillRect(0, 0, width, height)
      if (width < 200 || height < 160) return

      var cx = width / 2
      var cy = height / 2 + 6
      var u = Math.min(width / 1180, height / 620)
      function px(vx) { return cx + vx * u }
      function py(vy) { return cy + vy * u }

      // Per-monolith CRT spasm level (0 = baseline static, 1 = active glitch, 2 = violent tear spasm)
      function spasmFor(nodeId, load, surge, vote) {
        if (vote === "REJECT") return h01(tick, nodeId, 97) < 0.35 ? 2 : 1
        var p1 = 0.22 + load * 0.24 + (errCount > 0 ? 0.10 : 0)
        if (surge > 0.55 || h01(tick, nodeId, 97) < 0.11) return 2
        if (surge > 0.25 || h01(tick, nodeId, 91) < p1) return 1
        return 0
      }

      var spB = spasmFor(1, loadB, surgeB, voteB)
      var spC = spasmFor(2, loadC, surgeC, voteC)
      var spM = spasmFor(0, loadM, surgeM, voteM)

      var monoFont = "700 " + Math.min(root.typeArtifact, Math.max(7, Math.round(8.2 * u))) + "px '" + root.fontHud + "', monospace"

      // 1. Burnt-Amber MAGI Bus Bars + Option 1 Directional Relay Triangles + Live Crimson Interference
      function drawBus(x1, y1, x2, y2, legId) {
        ctx.strokeStyle = "rgba(224, 114, 0, 0.22)"
        ctx.lineWidth = Math.max(6, 10.5 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
        ctx.strokeStyle = "#E07200"
        ctx.lineWidth = Math.max(2.5, 4.8 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
        ctx.strokeStyle = "#D99B4E"
        ctx.lineWidth = Math.max(1, 1.2 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()

        // Flickering crimson static ticks on active bus leg
        if (focusNode === legId) {
          var nTicks = 2 + Math.floor(h01(tick, legId, 211) * 3)
          for (var ti = 0; ti < nTicks; ti++) {
            var frac = 0.14 + h01(tick, legId * 17 + ti, 223) * 0.72
            var tx = px(x1 + (x2 - x1) * frac)
            var ty = py(y1 + (y2 - y1) * frac)
            var tw = (10 + h01(tick, legId * 19 + ti, 227) * 20) * u
            var th = Math.max(1.2, (1.2 + h01(tick, ti, 229) * 1.4) * u)
            var ox = (h01(tick, legId * 23 + ti, 233) - 0.5) * 12 * u
            ctx.fillStyle = (ti % 2 === 0) ? "#C42E14" : "#8F080C"
            ctx.fillRect(tx - tw * 0.5 + ox, ty - th * 0.5, tw, th)
          }
        }
      }

      function drawRelayTriangle(vx, vy, angleRad, sz) {
        ctx.save()
        ctx.translate(px(vx), py(vy))
        ctx.rotate(angleRad)
        var s = sz * u
        ctx.beginPath()
        ctx.moveTo(s, 0)
        ctx.lineTo(-s * 0.72, -s * 0.68)
        ctx.lineTo(-s * 0.72, s * 0.68)
        ctx.closePath()
        ctx.fillStyle = "#3D1B00"
        ctx.fill()
        ctx.strokeStyle = "#E07200"
        ctx.lineWidth = Math.max(1.1, 1.5 * u)
        ctx.stroke()
        ctx.restore()
      }

      drawBus(-118, -46, -158, -12, 2)
      drawBus(118, -46, 158, -12, 1)
      drawBus(-92, 118, 92, 118, 0)

      // Subtle Option 1 directional relay arrowheads flanking buses (clear of MAGI at 0,52)
      drawRelayTriangle(-138, -29, 2.43, 8.5)
      drawRelayTriangle(138, -29, -2.43, 8.5)
      drawRelayTriangle(-1, 118, 0, 8.5)

      // 2. Monolith Base Slab + Etched 5x6 Schematic Grid + Scanline Noise + Rust-Crimson Perimeter
      function drawMonolithBase(pts, box, vote, isFocused) {
        var isReject = vote === "REJECT"
        var bx = px(box[0]), by = py(box[1])
        var bw = (box[2] - box[0]) * u
        var bh = (box[3] - box[1]) * u

        ctx.save()
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var i = 1; i < pts.length; i++) ctx.lineTo(px(pts[i][0]), py(pts[i][1]))
        ctx.closePath()
        ctx.fillStyle = isReject ? "#6B0609" : "#1E556E"
        ctx.fill()
        ctx.clip()

        // Etched 5x6 schematic grid (global scanlines moved to static overlay Canvas for low CPU)
        ctx.strokeStyle = isReject ? "rgba(20, 0, 0, 0.45)" : "rgba(6, 22, 32, 0.42)"
        ctx.lineWidth = 1
        for (var gx = 1; gx < 5; gx++) {
          var lx = bx + (bw * gx) / 5
          ctx.beginPath(); ctx.moveTo(lx, by); ctx.lineTo(lx, by + bh); ctx.stroke()
        }
        for (var gy = 1; gy < 6; gy++) {
          var ly = by + (bh * gy) / 6
          ctx.beginPath(); ctx.moveTo(bx, ly); ctx.lineTo(bx + bw, ly); ctx.stroke()
        }

        ctx.restore()

        // Rust-crimson double-pass border (zero shadowBlur)
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var j = 1; j < pts.length; j++) ctx.lineTo(px(pts[j][0]), py(pts[j][1]))
        ctx.closePath()
        ctx.strokeStyle = isFocused ? "rgba(196, 46, 20, 0.48)" : "rgba(143, 8, 12, 0.36)"
        ctx.lineWidth = Math.max(4, (isFocused ? 6.6 : 5.4) * u)
        ctx.stroke()
        ctx.strokeStyle = isFocused ? "#D94524" : "#B02A14"
        ctx.lineWidth = Math.max(1.5, (isFocused ? 2.4 : 2.0) * u)
        ctx.stroke()
      }

      // 3. Unclipped Horizontal Edge Sync-Tear Cutouts & Sheared Monolith Slivers
      function drawEdgeShear(vxEdge, vy, sideSign, hU, maxShiftU, seed, spasm) {
        var jY = (h01(tick, seed, 31) - 0.5) * (2.5 + spasm * 3.0)
        var sMag = (10 + h01(tick, seed, 37) * (maxShiftU - 10) + spasm * 8)
        var ty = py(vy + jY)
        var th = Math.max(3, (hU + spasm * 1.4) * u)
        var cutW = (24 + h01(tick, seed, 41) * 26 + spasm * 10) * u
        var edgeX = px(vxEdge)

        // Pitch-black notched cutout biting across perimeter border & edge slab
        var cutX = sideSign > 0 ? edgeX - cutW * 0.72 : edgeX - cutW * 0.28
        ctx.fillStyle = "#000000"
        ctx.fillRect(cutX, ty, cutW, th)

        // Displaced steel-blue slab sliver shifted sideways into void
        var shW = (18 + h01(tick, seed, 43) * 26 + spasm * 8) * u
        var shX = sideSign > 0 ? edgeX + (sMag * 0.35) * u : edgeX - shW - (sMag * 0.35) * u
        var shH = Math.max(2, th * 0.55)
        ctx.fillStyle = "#1E556E"
        ctx.fillRect(shX, ty + (th - shH) * 0.35, shW, shH)

        // Sheared rust-crimson border chip at outer tip of displaced slab
        ctx.fillStyle = spasm >= 2 ? "#E04A2A" : "#B02A14"
        var chipX = sideSign > 0 ? shX + shW - 2.4 * u : shX
        ctx.fillRect(chipX, ty + (th - shH) * 0.35, Math.max(1.8, 2.4 * u), shH)

        // Secondary hairline dark-crimson tear smear
        var stW = (22 + h01(tick, seed, 47) * 34) * u
        var stX = sideSign > 0 ? edgeX - stW * 0.55 : edgeX - stW * 0.45
        ctx.fillStyle = (spasm >= 1 && h01(tick, seed, 53) < 0.5) ? "#C42E14" : "#8F080C"
        ctx.fillRect(stX, ty + th * 0.15, stW, Math.max(1.1, 1.6 * u))

        // Extra violent black slice on spasm === 2
        if (spasm >= 2) {
          var exY = ty + (h01(tick, seed, 59) < 0.5 ? -5 : th + 3) * u
          ctx.fillStyle = "#000000"
          ctx.fillRect(cutX - 6 * u, exY, cutW + 12 * u, Math.max(2, 3.2 * u))
        }
      }

      // 4. Option 1 Heavy Multi-Row Jagged CRT Corruption & Live Hex-Dump Injection Bands
      var streakColors = ["#590508", "#8F080C", "#B81812", "#C42E14", "#000000"]

      function makeDumpLine(seed, rIdx, t) {
        var addr = hex4(0x7F40 + seed * 0x130 + rIdx * 0x10 + (t * 4))
        var b1 = hex2(cpuInt + t * 7 + seed * 11 + rIdx * 3)
        var b2 = hex2(memInt + t * 5 + seed * 17 + rIdx * 13)
        var b3 = hex2(tempInt + (t * 3 + rIdx * 5) % 97)
        var b4 = hex2(0x4E + errCount * 11 + ((t + rIdx) * 19))
        var b5 = hex2(0x8C + t * 13 + seed * 3 + rIdx * 7)
        var b6 = hex2(0x19 + t * 9 + rIdx * 23)
        var mode = (seed + rIdx) % 4
        if (mode === 0) return "0x" + addr + ": 4E 45 52 56  " + b1 + " " + b2 + " " + b3 + " " + b4 + "  ERR_SYNC 0x0013"
        if (mode === 1) return b1 + " " + b2 + " " + b3 + " " + b4 + "  MEM_DUMP: 0x" + addr + "  SV3_ERR_SYNC"
        if (mode === 2) return "0x" + addr + ": " + b5 + " " + b6 + " 00 13  ADDR_FAULT 0x4B2C  CORRUPT"
        return "FF 0A 8C 19  " + b1 + " " + b2 + " " + b5 + " " + b6 + "  STATUS: CORRUPTED"
      }

      function drawCorruptionBand(vxL, vxR, vyTop, rows, rowPitchU, bleedLMax, bleedRMax, seed, spasm, taperMode) {
        var totalH = rows * rowPitchU
        var bandW = vxR - vxL
        var baseShift = (h01(tick, seed, 61) - 0.5) * (5 + spasm * 9)

        // Sub-pass A: Staggered jagged pitch-black CRT tear cutouts per row
        for (var r = 0; r < rows; r++) {
          var rowSeed = seed * 31 + r * 7
          var taper = 0
          if (taperMode === "balthasar") {
            // Match BALTHASAR lower tapered waist cleanly
            taper = r >= 2 ? (r - 1) * 14 : 0
          }
          var rL = vxL + taper - h01(tick, rowSeed, 67) * Math.min(bleedLMax, 18 + spasm * 10)
          var rR = vxR - taper + h01(tick, rowSeed, 71) * Math.min(bleedRMax, 18 + spasm * 10)
          var rShift = baseShift + (h01(tick, rowSeed, 73) - 0.5) * (8 + spasm * 12)
          var ry = py(vyTop + r * rowPitchU)
          var rh = Math.max(8, (rowPitchU + 1.2) * u)
          // Clamp bleed hard so we NEVER encroach on FLEET_SYS / ERR_LOG
          var xStart = Math.max(vxL - bleedLMax, rL + rShift)
          var xEnd = Math.min(vxR + bleedRMax, rR + rShift)

          ctx.fillStyle = (r % 2 === 0 || h01(tick, rowSeed, 79) < 0.72) ? "rgba(0, 0, 0, 0.94)" : "rgba(18, 2, 3, 0.86)"
          ctx.fillRect(px(xStart), ry, (xEnd - xStart) * u, rh)

          // Deep dried-crimson interior CRT bruise strip behind hex text
          if (h01(tick, rowSeed, 83) < 0.65) {
            var bruW = (xEnd - xStart) * (0.28 + h01(tick, rowSeed, 89) * 0.48) * u
            var bruX = px(xStart) + h01(tick, rowSeed, 93) * Math.max(0, (xEnd - xStart) * u - bruW)
            ctx.fillStyle = "rgba(89, 5, 8, 0.42)"
            ctx.fillRect(bruX, ry + 1, bruW, Math.max(2, rh - 2))
          }
        }

        // Sub-pass B: Displaced steel-blue #1E556E & rust-crimson #B02A14 shards sliced sideways
        var nShards = 3 + spasm * 2
        for (var sh = 0; sh < nShards; sh++) {
          var sSeed = seed * 43 + sh * 13
          var sRow = Math.floor(h01(tick, sSeed, 101) * rows)
          var syS = py(vyTop + sRow * rowPitchU + h01(tick, sSeed, 103) * (rowPitchU * 0.55))
          var shH = Math.max(1.8, (1.8 + h01(tick, sSeed, 107) * 3.4) * u)
          var shW = (20 + h01(tick, sSeed, 109) * 48) * u
          var sidePick = h01(tick, sSeed, 113) < 0.5 ? -1 : 1
          var maxBleedSide = sidePick < 0 ? bleedLMax : bleedRMax
          var rawX = sidePick < 0
            ? vxL - Math.min(maxBleedSide, 10 + h01(tick, sSeed, 127) * (18 + spasm * 10))
            : vxR - (shW / u) * 0.55 + Math.min(maxBleedSide, 10 + h01(tick, sSeed, 127) * (18 + spasm * 10))
          var clampedX = Math.max(vxL - bleedLMax, Math.min(vxR + bleedRMax - (shW / u), rawX))
          ctx.fillStyle = sh % 3 === 0 ? "#B02A14" : "#1E556E"
          ctx.fillRect(px(clampedX), syS, shW, shH)
        }

        // Helper to draw horizontal CRT static smears interlaced behind & over hex text
        function drawStaticStreaks(count, offsetSeed, maxThickU, allowBlack) {
          for (var st = 0; st < count; st++) {
            var kSeed = seed * 61 + (st + offsetSeed) * 17
            var stY = py(vyTop - 3 + h01(tick, kSeed, 151) * (totalH + 6))
            var stH = Math.max(0.8, (0.75 + h01(tick, kSeed, 157) * maxThickU) * u)
            var xA = vxL - Math.min(bleedLMax, h01(tick, kSeed, 163) * (bleedLMax + 6))
            var xB = vxR + Math.min(bleedRMax, h01(tick, kSeed, 167) * (bleedRMax + 6))
            var modeS = h01(tick, kSeed, 173)
            var sx0, sx1
            if (modeS < 0.34) {
              sx0 = xA
              sx1 = vxL + bandW * (0.28 + h01(tick, kSeed, 179) * 0.45)
            } else if (modeS < 0.68) {
              sx0 = vxR - bandW * (0.28 + h01(tick, kSeed, 181) * 0.45)
              sx1 = xB
            } else {
              sx0 = xA + bandW * h01(tick, kSeed, 191) * 0.32
              sx1 = xB - bandW * h01(tick, kSeed, 193) * 0.32
            }
            var maxIdx = allowBlack ? streakColors.length : (streakColors.length - 1)
            var ci = Math.floor(h01(tick, kSeed, 197) * maxIdx)
            if (spasm >= 2 && ci === 3 && h01(tick, kSeed, 199) > 0.65) {
              ctx.fillStyle = "#E04A2A"
            } else {
              ctx.fillStyle = streakColors[ci]
            }
            ctx.fillRect(px(sx0), stY, Math.max(6, (sx1 - sx0) * u), stH)
          }
        }

        // Sub-pass C1: Background crimson/black static bed behind hex dump text
        drawStaticStreaks(8 + (spasm === 2 ? 6 : spasm * 3), 0, 1.35, true)

        // Sub-pass C2: Dense stacked rows of live mutating blood-crimson monospace hex dumps
        ctx.font = monoFont
        ctx.textBaseline = "middle"
        ctx.textAlign = "left"
        for (var tr = 0; tr < rows; tr++) {
          var tSeed = seed * 53 + tr * 11
          var lineText = makeDumpLine(seed, tr, tick)
          var tShift = (h01(tick, tSeed, 137) - 0.5) * (6 + spasm * 10)
          var taperPad = (taperMode === "balthasar" && tr >= 2) ? (tr - 1) * 18 : 8
          var txtX = px(vxL + taperPad + tShift)
          var txtY = py(vyTop + tr * rowPitchU + rowPitchU * 0.52)

          // Clip text horizontally strictly inside the band + safe bleed
          ctx.save()
          ctx.beginPath()
          ctx.rect(px(vxL - Math.min(bleedLMax, 10)), py(vyTop + tr * rowPitchU), (bandW + Math.min(bleedLMax, 10) + Math.min(bleedRMax, 10)) * u, Math.max(9, (rowPitchU + 1.5) * u))
          ctx.clip()

          var colPick = h01(tick, tSeed, 139)
          if (spasm >= 2 && colPick > 0.68) ctx.fillStyle = "#E04A2A"
          else if (colPick > 0.35) ctx.fillStyle = "#C93518"
          else ctx.fillStyle = "#A41812"
          ctx.fillText(lineText, txtX, txtY)
          ctx.restore()
        }

        // Sub-pass D: Foreground razor-thin interlaced crimson static smears (keeps hex readable!)
        drawStaticStreaks(6 + Math.floor(h01(tick, seed, 149) * 4) + (spasm === 2 ? 6 : spasm * 2), 40, 0.95, false)

        // Extra violent horizontal black sync-tear slice on spasm === 2
        if (spasm >= 2) {
          var tearRow = Math.floor(h01(tick, seed, 239) * rows)
          var tY = py(vyTop + tearRow * rowPitchU + 2)
          ctx.fillStyle = "#000000"
          ctx.fillRect(px(vxL - Math.min(bleedLMax, 26)), tY, (bandW + Math.min(bleedLMax, 26) + Math.min(bleedRMax, 26)) * u, Math.max(2.0, 3.2 * u))
        }
      }

      // --- Draw all 3 monolith slabs ---
      drawMonolithBase(
        [[-162, -285], [162, -285], [162, -82], [68, -4], [-68, -4], [-162, -82]],
        [-162, -285, 162, -4], voteB, focusNode === 1
      )
      drawMonolithBase(
        [[-440, -68], [-200, -68], [-92, 54], [-92, 268], [-440, 268]],
        [-440, -68, -92, 268], voteC, focusNode === 2
      )
      drawMonolithBase(
        [[440, -68], [200, -68], [92, 54], [92, 268], [440, 268]],
        [92, -68, 440, 268], voteM, focusNode === 0
      )

      // --- Edge sync-tear cutouts & sheared blue/crimson slivers (FLEET_SYS / ERR_LOG safe!) ---
      drawEdgeShear(162, -212, 1, 7, 30, 11, spB)
      drawEdgeShear(162, -138, 1, 6, 24, 12, spB)
      drawEdgeShear(-162, -176, -1, 5, 22, 13, spB)

      drawEdgeShear(-440, 224, -1, 7, 30, 21, spC)
      drawEdgeShear(-92, 198, 1, 6, 26, 22, spC)
      drawEdgeShear(-440, 148, -1, 4, 18, 23, spC)

      drawEdgeShear(440, 224, 1, 7, 30, 31, spM)
      drawEdgeShear(92, 198, -1, 6, 26, 32, spM)
      drawEdgeShear(440, 148, 1, 4, 18, 33, spM)

      // --- Heavy multi-row Option 1 corruption & live hex-dump bands ---
      // BALTHASAR·2: primary 5-row breach across lower tapered waist + tight lower fracture
      drawCorruptionBand(-154, 154, -124, 5, 10.6, 34, 34, 1, spB, "balthasar")
      drawCorruptionBand(-88, 88, -46, 2, 9.8, 18, 18, 2, spB, "none")

      // CASPER·3: upper tear (clear of FLEET_SYS left & callouts right) + heavy mid breach
      drawCorruptionBand(-392, -152, -12, 4, 9.8, 10, 8, 3, spC, "none")
      drawCorruptionBand(-440, -92, 46, 5, 10.8, 44, 32, 4, spC, "none")

      // MELCHIOR·1: upper tear (clear of ERR_LOG right & callouts left) + heavy mid breach
      drawCorruptionBand(152, 392, -8, 4, 9.8, 8, 8, 5, spM, "none")
      drawCorruptionBand(92, 440, 48, 5, 10.8, 32, 42, 6, spM, "none")

      // 5. Crisp Floating Option 1 Void Callouts (guaranteed clear of MAGI, FLEET_SYS, ERR_LOG)
      function drawCallout(txt, vx, vy, align, bright, spasm) {
        var jx = spasm >= 1 ? (h01(tick, Math.round(vx), Math.round(vy)) - 0.5) * 3.5 : 0
        var jy = spasm >= 2 ? (h01(tick, Math.round(vy), 251) - 0.5) * 2.5 : 0
        ctx.font = "700 " + root.typeArtifact + "px '" + root.fontHud + "', monospace"
        ctx.textBaseline = "middle"
        ctx.textAlign = align
        ctx.fillStyle = (spasm >= 2 && h01(tick, Math.round(vx), 257) < 0.45) ? "#E04A2A" : (bright ? "#D94524" : "#B82814")
        ctx.fillText(txt, px(vx + jx), py(vy + jy))
      }

      drawCallout("0x7F4A: 4E 45 52 " + hex2(0x56 + (tick % 13)), -186, -90, "right", true, spB)
      drawCallout("0x4B2C: CORRUPT", 186, -90, "left", true, spB)
      drawCallout("FF 0A 8C " + hex2(cpuInt + tick * 3), -122, 6, "left", false, spC)
      drawCallout("ADDR_FAULT 0x0013", -84, 100, "left", true, spC)
      drawCallout("MEMORY FAULT: 0x0013", 128, -4, "right", true, spM)
      drawCallout(errCount > 0 ? ("SYS_ALARM · FAULT:" + errCount) : "SYS_ALARM", 112, 16, "right", false, spM)

      // 6. Crisp Pure-Black Condensed Monolith Titles & Unified HUD Subtitles
      function drawLabel(title, meta, vote, tx, ty, nodeId, spasm) {
        var isReject = vote === "REJECT"
        var cxT = px(tx), cyT = py(ty)
        ctx.textAlign = "center"
        ctx.textBaseline = "middle"

        var titlePx = Math.max(24, Math.round(42 * u))
        ctx.save()
        ctx.translate(cxT, cyT)
        ctx.scale(0.66, 1.0)
        ctx.font = "900 " + titlePx + "px '" + root.fontMonolith + "', sans-serif"
        ctx.fillStyle = isReject ? "#E07200" : "#020A10"
        ctx.fillText(title, 0, 0)
        ctx.restore()

        ctx.font = "700 " + root.typeHud + "px '" + root.fontHud + "', monospace"
        ctx.fillStyle = isReject ? "rgba(217, 155, 78, 0.90)" : "rgba(2, 10, 16, 0.88)"
        ctx.fillText(meta, cxT, cyT + Math.round(31 * u))

        // Rare ultra-thin 1-tick glitch line grazing the top or bottom edge of a title
        if (spasm >= 2 && h01(tick, nodeId, 131) < 0.35) {
          var gTop = h01(tick, nodeId, 133) < 0.5
          var gY = cyT + (gTop ? -titlePx * 0.42 : titlePx * 0.42)
          var gW = (85 + h01(tick, nodeId, 135) * 90) * u
          var gOff = (h01(tick, nodeId, 137) - 0.5) * 40 * u
          ctx.fillStyle = h01(tick, nodeId, 139) < 0.5 ? "#000000" : "#C42E14"
          ctx.fillRect(cxT - gW * 0.5 + gOff, gY, gW, Math.max(1.5, 2.0 * u))
        }
      }

      drawLabel("BALTHASAR·2", metaB, voteB, 0, -198, 1, spB)
      drawLabel("CASPER·3", metaC, voteC, -290, 174, 2, spC)
      drawLabel("MELCHIOR·1", metaM, voteM, 290, 174, 0, spM)

      // 7. Floating Burnt-Amber Condensed MAGI Label in Pure Black Central Void
      var magiPx = Math.max(26, Math.round(40 * u))
      ctx.save()
      ctx.translate(cx, py(52))
      ctx.scale(0.74, 1.0)
      ctx.textAlign = "center"
      ctx.textBaseline = "middle"
      ctx.fillStyle = "#E07200"
      ctx.font = "900 " + magiPx + "px '" + root.fontMatisse + "', serif"
      ctx.fillText("MAGI", 0, 0)
      ctx.restore()
    }
  }

  // Real rolling 2-minute CPU + Memory history graph (zero fake waves, repaints every 4s only!)
  component TelemetryHistoryCanvas: Canvas {
    property var cpuSeries: []
    property var memSeries: []
    property int rev: 0
    property real currentCpu: 0

    onRevChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
      var ctx = getContext("2d")
      ctx.fillStyle = "#000000"
      ctx.fillRect(0, 0, width, height)
      if (width < 80 || height < 40) return

      var plotX = 28
      var plotR = width - 8
      var plotW = plotR - plotX
      var plotT = 8
      var plotB = height - 8
      var plotH = plotB - plotT

      // Y-axis reticle (100 / 50 / 0)
      var yLabels = ["100", "50", "0"]
      ctx.font = "700 " + root.typeArtifact + "px '" + root.fontHud + "', monospace"
      ctx.textAlign = "right"
      ctx.textBaseline = "middle"
      for (var li = 0; li < 3; li++) {
        var ly = plotT + (plotH * li) / 2
        ctx.strokeStyle = li === 1 ? "#4D2200" : "#2D1400"
        ctx.lineWidth = 1
        ctx.beginPath(); ctx.moveTo(plotX, ly); ctx.lineTo(plotR, ly); ctx.stroke()
        ctx.fillStyle = li === 1 ? "#CC6E00" : "#9E5400"
        ctx.fillText(yLabels[li], plotX - 4, ly)
      }

      // 4 vertical 30-second gridlines (2-minute span)
      ctx.strokeStyle = "#201000"
      ctx.lineWidth = 1
      for (var gi = 1; gi < 4; gi++) {
        var gx = plotX + (plotW * gi) / 4
        ctx.beginPath(); ctx.moveTo(gx, plotT); ctx.lineTo(gx, plotB); ctx.stroke()
      }

      var maxPts = 30
      function drawSeries(arr, color, fillAlpha, drawDot) {
        if (!arr || arr.length === 0) return
        var n = arr.length
        var stepX = plotW / (maxPts - 1)
        var startIdx = maxPts - n

        var pts = []
        if (n === 1) {
          var y0 = plotB - (Math.max(0, Math.min(100, arr[0])) / 100.0) * plotH
          pts.push({ x: plotR - 4, y: y0 })
          pts.push({ x: plotR, y: y0 })
        } else {
          for (var i = 0; i < n; i++) {
            var x = plotX + (startIdx + i) * stepX
            var v = Math.max(0, Math.min(100, arr[i]))
            var y = plotB - (v / 100.0) * plotH
            pts.push({ x: x, y: y })
          }
        }

        if (fillAlpha > 0) {
          ctx.beginPath()
          ctx.moveTo(pts[0].x, plotB)
          for (var f = 0; f < pts.length; f++) ctx.lineTo(pts[f].x, pts[f].y)
          ctx.lineTo(pts[pts.length - 1].x, plotB)
          ctx.closePath()
          ctx.save()
          ctx.fillStyle = color
          ctx.globalAlpha = fillAlpha
          ctx.fill()
          ctx.restore()
        }

        // 2-pass zero-blur stroke
        ctx.beginPath()
        ctx.moveTo(pts[0].x, pts[0].y)
        for (var p = 1; p < pts.length; p++) ctx.lineTo(pts[p].x, pts[p].y)
        ctx.save()
        ctx.strokeStyle = color
        ctx.globalAlpha = 0.24; ctx.lineWidth = 4.2; ctx.stroke()
        ctx.globalAlpha = 0.96; ctx.lineWidth = 1.6; ctx.stroke()
        ctx.restore()

        if (drawDot) {
          var last = pts[pts.length - 1]
          ctx.fillStyle = color
          ctx.fillRect(last.x - 2.5, last.y - 2.5, 5, 5)
        }
      }

      // Draw MEM first (steel-cyan), CPU on top (burnt CRT amber — unified palette!)
      drawSeries(memSeries, "#2E7D9E", 0.10, true)
      var cpuCol = currentCpu >= 80 ? "#B81812" : "#E07200"
      drawSeries(cpuSeries, cpuCol, 0.14, true)
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: panel
      required property var modelData

      screen: modelData
      visible: root.evaActive
      anchors { top: true; bottom: true; left: true; right: true }
      color: root.colVoid
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "ireul-eva-deck"
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      Rectangle {
        anchors.fill: parent
        color: "#000000"
      }

      Item {
        id: deckFrame
        anchors.fill: parent
        anchors.topMargin: 40
        anchors.bottomMargin: 14
        anchors.leftMargin: 18
        anchors.rightMargin: 18

        // ============================================================
        // CENTERPIECE: Full-Width Episode 13 "IREUL" MAGI Stage
        // ============================================================
        Item {
          id: magiStage
          anchors.top: parent.top
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.bottom: lowerDock.top
          anchors.bottomMargin: 10

          // Pure Option 1 central MAGI (CRT sync-tear displacement, live hex-dump injection, static smears)
          IreulSyncTearCanvas {
            anchors.fill: parent
            tick: root.virusTick
            pulseLeg: root.pendingPulseLeg
            focusNode: root.activeBusLeg
            loadB: root.balthasarLoad
            loadC: !root.netOk ? 1.0 : Math.min(1.0, root.casperLoad + root.fleetOfflineCount * 0.12)
            loadM: root.melchiorLoad
            cpuInt: Math.round(root.cpuPct)
            memInt: Math.round(root.memPct)
            tempInt: root.tempC
            errCount: root.errLogs.length
            voteB: root.balthasarVote
            voteC: root.casperVote
            voteM: root.melchiorVote
            metaB: "MEM " + root.memPct.toFixed(0) + "% · DSK " + root.diskPct + "%"
            metaC: root.casperMetaText
            metaM: "CPU " + Math.round(root.cpuPct) + "% · " + root.tempC + "°C"
          }

          // Static global CRT scanline overlay (repaints only on resize — zero ongoing CPU)
          Canvas {
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
              var ctx = getContext("2d")
              ctx.clearRect(0, 0, width, height)
              ctx.fillStyle = "rgba(0, 0, 0, 0.18)"
              for (var sy = 0; sy < height; sy += 3) {
                ctx.fillRect(0, sy, width, 1)
              }
            }
          }

          // GPU-composited sequential 3-leg MAGI bus circuit
          // CASPER·3 (-92,118) -> MELCHIOR·1 (92,118) -> BALTHASAR·2 (118,-46) -> CASPER·3 (-158,-12)
          Item {
            id: busPacketOverlay
            anchors.fill: parent
            readonly property real u: Math.min(width / 1180, height / 620)
            readonly property real cx: width / 2
            readonly property real cy: height / 2 + 6
            readonly property real t: root.legProgress
            readonly property real sx: root.activeBusLeg === 0 ? -92 : (root.activeBusLeg === 1 ? 158 : -118)
            readonly property real sy: root.activeBusLeg === 0 ? 118 : (root.activeBusLeg === 1 ? -12 : -46)
            readonly property real ex: root.activeBusLeg === 0 ? 92 : (root.activeBusLeg === 1 ? 118 : -158)
            readonly property real ey: root.activeBusLeg === 0 ? 118 : (root.activeBusLeg === 1 ? -46 : -12)
            readonly property real pktX: cx + (sx + (ex - sx) * t) * u
            readonly property real pktY: cy + (sy + (ey - sy) * t) * u
            readonly property real pktAngle: Math.atan2(ey - sy, ex - sx) * 180 / Math.PI
            readonly property color pktCol: root.virusPacketMode ? "#B81414" : "#E6952E"
            readonly property color pktEdgeCol: root.virusPacketMode ? "#E04A38" : "#FFD08A"

            // Traveling packet bar along exact bus angle
            Item {
              width: Math.max(16, 24 * busPacketOverlay.u)
              height: Math.max(5, 7 * busPacketOverlay.u)
              x: busPacketOverlay.pktX - width / 2
              y: busPacketOverlay.pktY - height / 2
              rotation: busPacketOverlay.pktAngle
              visible: !root.legFlashing

              Rectangle {
                anchors.fill: parent
                color: busPacketOverlay.pktCol
                opacity: 0.45
              }
              Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.85
                height: Math.max(3, 4 * busPacketOverlay.u)
                color: busPacketOverlay.pktCol
                opacity: 0.96
              }
              // Crisp bright leading edge
              Rectangle {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(3, 5 * busPacketOverlay.u)
                height: Math.max(3, 4 * busPacketOverlay.u)
                color: busPacketOverlay.pktEdgeCol
              }
            }

            // Brief receiving-node impact flash at the end of each leg
            Rectangle {
              visible: root.legFlashing
              width: Math.max(12, 16 * busPacketOverlay.u)
              height: Math.max(12, 16 * busPacketOverlay.u)
              x: busPacketOverlay.cx + busPacketOverlay.ex * busPacketOverlay.u - width / 2
              y: busPacketOverlay.cy + busPacketOverlay.ey * busPacketOverlay.u - height / 2
              color: busPacketOverlay.pktEdgeCol
              opacity: 0.90
            }
          }

          // Top-Left Episode 13 提訴 Block (mirror-symmetric 260px column)
          Column {
            anchors.top: parent.top
            anchors.left: parent.left
            width: 260
            spacing: 5

            DoubleTealBar { width: parent.width }

            MatisseCanvas {
              width: parent.width
              height: 50
              label: "提訴"
              textColor: root.colAmber
              fontPx: root.typeMonument
              xScaleVal: 0.76
              alignMode: "center"
            }

            DoubleTealBar { width: parent.width }

            Item { width: 1; height: 4 }

            Row {
              spacing: 10
              Text {
                anchors.verticalCenter: parent.verticalCenter
                textFormat: Text.PlainText
                text: "IREUL"
                color: root.colAmber
                font.family: root.fontHud
                font.pixelSize: root.typePrimary
                font.weight: Font.ExtraBold
                font.letterSpacing: root.trackHeader
              }
              Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 7
                color: root.statusDotColor
                opacity: (root.virusTick % 4 < 2) ? 1.0 : 0.28
              }
            }

            Text {
              textFormat: Text.PlainText
              text: root.linkLineText
              color: root.netLineColor
              font.family: root.fontHud
              font.pixelSize: root.typeHud
              font.weight: Font.Bold
              font.letterSpacing: root.trackBody
            }

            Text {
              textFormat: Text.PlainText
              text: root.tailscaleLineText
              color: root.meshLineColor
              font.family: root.fontHud
              font.pixelSize: root.typeHud
              font.weight: Font.Bold
              font.letterSpacing: root.trackBody
            }

            Text {
              textFormat: Text.PlainText
              text: root.exModeLineText
              color: root.colAmberBright
              font.family: root.fontHud
              font.pixelSize: root.typeHud
              font.weight: Font.Bold
              font.letterSpacing: root.trackBody
            }

            Text {
              textFormat: Text.PlainText
              text: root.priorityLineText
              color: root.priorityColor
              font.family: root.fontHud
              font.pixelSize: root.typeHud
              font.weight: Font.Bold
              font.letterSpacing: root.trackBody
            }

            // Static Episode 13 Ireul micro-hex A.T. Field motif (zero ongoing CPU)
            Canvas {
              width: 120
              height: 44
              onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                function drawHex(cx, cy, r, alpha) {
                  ctx.beginPath()
                  for (var k = 0; k < 6; k++) {
                    var a = (Math.PI / 3) * k - Math.PI / 6
                    var x = cx + Math.cos(a) * r
                    var y = cy + Math.sin(a) * r
                    if (k === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                  }
                  ctx.closePath()
                  ctx.strokeStyle = "rgba(255, 59, 31, " + alpha + ")"
                  ctx.lineWidth = 1.2
                  ctx.stroke()
                }
                drawHex(14, 24, 9, 0.72)
                drawHex(28, 16, 7, 0.55)
                drawHex(32, 31, 6, 0.48)
                drawHex(45, 22, 11, 0.85)
                drawHex(63, 27, 5, 0.40)
              }
            }

            // Optional config-driven FLEET_SYS panel (mirror-symmetric 172px width)
            Column {
              visible: root.fleetNodes.length > 0
              width: 172
              spacing: 4

              Rectangle { width: parent.width; height: 1; color: root.colAmberDim }
              Item { width: 1; height: 2 }

              Item {
                width: parent.width
                height: 16
                Text {
                  anchors.left: parent.left
                  anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText
                  text: "FLEET_SYS"
                  color: root.colAmber
                  font.family: root.fontHud
                  font.pixelSize: root.typeHud
                  font.weight: Font.ExtraBold
                  font.letterSpacing: root.trackHeader
                }
                Text {
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText
                  text: root.fleetOnlineCount + "/" + root.fleetNodes.length + " ON"
                  color: root.fleetOnlineCount === root.fleetNodes.length ? root.colGreen : root.colGoldStamp
                  font.family: root.fontHud
                  font.pixelSize: root.typeHud
                  font.weight: Font.Bold
                  font.letterSpacing: root.trackBody
                }
              }

              Repeater {
                model: root.fleetNodes
                Item {
                  required property var modelData
                  width: parent.width
                  height: 18

                  Rectangle {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 6
                    color: modelData.online ? root.colGreen : root.colMagiBorder
                  }
                  Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 11
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: modelData.label
                    color: modelData.online ? root.colAmberBright : root.colMagiBorder
                    font.family: root.fontHud
                    font.pixelSize: root.typeHud
                    font.weight: Font.Bold
                    font.letterSpacing: root.trackBody
                  }
                  Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: modelData.online ? "ON" : "OFF"
                    color: modelData.online ? root.colGreen : root.colMagiBorder
                    font.family: root.fontHud
                    font.pixelSize: root.typeHud
                    font.weight: Font.Bold
                    font.letterSpacing: root.trackBody
                  }
                }
              }
            }
          }

          // Top-Right Episode 13 決議 Block (mirror-symmetric 260px column)
          Column {
            anchors.top: parent.top
            anchors.right: parent.right
            width: 260
            spacing: 5

            DoubleTealBar { width: parent.width }

            MatisseCanvas {
              width: parent.width
              height: 50
              label: "決議"
              textColor: root.colAmber
              fontPx: root.typeMonument
              xScaleVal: 0.76
              alignMode: "center"
            }

            DoubleTealBar { width: parent.width }

            Item { width: 1; height: 6 }

            // Iconic double-framed 審議中 / 可決 / 侵入 stamp box
            Rectangle {
              anchors.horizontalCenter: parent.horizontalCenter
              width: 200
              height: 54
              color: "#000000"
              border.color: root.verdictColor
              border.width: 2

              Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                color: "#000000"
                border.color: root.verdictColor
                border.width: 1

                MatisseCanvas {
                  anchors.fill: parent
                  anchors.margins: 2
                  label: root.verdictJp
                  textColor: root.verdictColor
                  fontPx: root.typeVerdict
                  xScaleVal: 0.76
                  alignMode: "center"
                }
              }
            }

            Item { width: 1; height: 4 }

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              textFormat: Text.PlainText
              text: root.patternLineText
              color: root.verdictReasonColor
              font.family: root.fontHud
              font.pixelSize: root.typeHud
              font.weight: Font.ExtraBold
              font.letterSpacing: root.trackHeader
            }

            Item { width: 1; height: 4 }

            // 3 live recessed military MAGI vote switches (62*3 + 7*2 = 200px — matches stamp box!)
            Row {
              anchors.horizontalCenter: parent.horizontalCenter
              spacing: 7

              Rectangle {
                width: 62; height: 24
                color: root.melchiorVote === "REJECT" ? root.colIreulRed : (root.melchiorVote === "WARN" ? root.colGoldStamp : "#0A0500")
                border.color: root.activeBusLeg === 0 ? "#D99B4E" : (root.melchiorVote === "REJECT" ? "#C42E14" : root.colAmberText)
                border.width: root.activeBusLeg === 0 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "M·01"
                  color: root.melchiorVote === "AGREE" ? root.colAmber : "#000000"
                  font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
                }
              }

              Rectangle {
                width: 62; height: 24
                color: root.balthasarVote === "REJECT" ? root.colIreulRed : (root.balthasarVote === "WARN" ? root.colGoldStamp : "#0A0500")
                border.color: root.activeBusLeg === 1 ? "#D99B4E" : (root.balthasarVote === "REJECT" ? "#C42E14" : root.colAmberText)
                border.width: root.activeBusLeg === 1 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "B·02"
                  color: root.balthasarVote === "AGREE" ? root.colAmber : "#000000"
                  font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
                }
              }

              Rectangle {
                width: 62; height: 24
                color: root.casperVote === "REJECT" ? root.colIreulRed : (root.casperVote === "WARN" ? root.colGoldStamp : "#0A0500")
                border.color: root.activeBusLeg === 2 ? "#D99B4E" : (root.casperVote === "REJECT" ? "#C42E14" : root.colAmberText)
                border.width: root.activeBusLeg === 2 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "C·03"
                  color: root.casperVote === "AGREE" ? root.colAmber : "#000000"
                  font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
                }
              }
            }

            Item { width: 1; height: 8 }

            // Compact live ERR_LOG feed (mirror-symmetric 172px width)
            Item {
              width: parent.width
              height: errCol.implicitHeight

              Column {
                id: errCol
                anchors.right: parent.right
                width: 172
                spacing: 4

                Rectangle { width: parent.width; height: 1; color: root.colAmberDim }
                Item { width: 1; height: 2 }

                Item {
                  width: parent.width
                  height: 16
                  Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: "ERR_LOG"
                    color: root.colAmber
                    font.family: root.fontHud
                    font.pixelSize: root.typeHud
                    font.weight: Font.ExtraBold
                    font.letterSpacing: root.trackHeader
                  }
                  Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: root.errLogs.length === 0 ? "0 ERR" : (root.errLogs.length + " FAULT")
                    color: root.errLogs.length === 0 ? root.colGreen : root.colMagiBorder
                    font.family: root.fontHud
                    font.pixelSize: root.typeHud
                    font.weight: Font.Bold
                    font.letterSpacing: root.trackBody
                  }
                }

                Item {
                  visible: root.errLogs.length === 0
                  width: parent.width
                  height: 18
                  Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    textFormat: Text.PlainText
                    text: "0 FAULTS · CLEAN"
                    color: root.colTealRule
                    font.family: root.fontHud
                    font.pixelSize: root.typeHud
                    font.weight: Font.Bold
                    font.letterSpacing: root.trackBody
                  }
                }

                Repeater {
                  model: root.errLogs
                  Item {
                    required property string modelData
                    width: parent.width
                    height: 18
                    Text {
                      anchors.left: parent.left
                      anchors.right: parent.right
                      anchors.verticalCenter: parent.verticalCenter
                      textFormat: Text.PlainText
                      text: modelData
                      elide: Text.ElideRight
                      color: modelData.indexOf("FAIL ") === 0 ? "#FF5C54" : root.colAmberBright
                      font.family: root.fontHud
                      font.pixelSize: root.typeHud
                      font.weight: Font.Bold
                      font.letterSpacing: root.trackBody
                    }
                  }
                }
              }
            }
          }
        }

        // ============================================================
        // COMPACT LOWER DOCK: CPU/MEM/TEMP/DISK LED Meters + 2M History
        // ============================================================
        Rectangle {
          id: lowerDock
          anchors.bottom: parent.bottom
          anchors.left: parent.left
          anchors.right: parent.right
          height: 112
          color: "#000000"

          Rectangle { anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: root.colAmber }
          Rectangle { anchors.top: parent.top; anchors.topMargin: 3; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: root.colAmberDim }

          // Left 62%: 4-column segmented LED telemetry meters (baseline-locked headers!)
          Row {
            id: ledGrid
            anchors.top: parent.top
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            anchors.left: parent.left
            width: Math.round(lowerDock.width * 0.62)

            readonly property real cellW: Math.floor(width / 4)

            // CPU
            Item {
              width: parent.cellW; height: parent.height
              Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 1; color: root.colAmberDim }
              Item {
                anchors.top: parent.top; anchors.topMargin: 6
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 26
                Text {
                  id: cpuVal
                  anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText; text: Math.round(root.cpuPct) + "%"
                  color: root.cpuPct >= 88 ? root.colMagiBorder : (root.cpuPct >= 65 ? root.colAmber : root.colInk)
                  font.family: root.fontHud; font.pixelSize: root.typePrimary; font.weight: Font.Bold; font.letterSpacing: root.trackTight
                }
                Text {
                  anchors.left: parent.left; anchors.baseline: cpuVal.baseline
                  textFormat: Text.PlainText; text: "CPU · M01"
                  color: root.colAmberText; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
                }
              }
              SegmentedLedBar {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 22
                valueRatio: root.cpuPct / 100.0
                litColor: "#D46B00"
              }
            }

            // MEM
            Item {
              width: parent.cellW; height: parent.height
              Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 1; color: root.colAmberDim }
              Item {
                anchors.top: parent.top; anchors.topMargin: 6
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 26
                Text {
                  id: memVal
                  anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText; text: root.memPct.toFixed(0) + "%"
                  color: root.memPct >= 90 ? root.colMagiBorder : (root.memPct >= 78 ? root.colAmber : root.colInk)
                  font.family: root.fontHud; font.pixelSize: root.typePrimary; font.weight: Font.Bold; font.letterSpacing: root.trackTight
                }
                Text {
                  anchors.left: parent.left; anchors.baseline: memVal.baseline
                  textFormat: Text.PlainText; text: "MEM · B02"
                  color: root.colAmberText; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
                }
              }
              SegmentedLedBar {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 22
                valueRatio: root.memPct / 100.0
                litColor: "#D46B00"
              }
            }

            // TEMP
            Item {
              width: parent.cellW; height: parent.height
              Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 1; color: root.colAmberDim }
              Item {
                anchors.top: parent.top; anchors.topMargin: 6
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 26
                Text {
                  id: tempVal
                  anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText; text: root.tempC + "°C"
                  color: root.tempC >= 88 ? root.colMagiBorder : (root.tempC >= 75 ? root.colAmber : root.colInk)
                  font.family: root.fontHud; font.pixelSize: root.typePrimary; font.weight: Font.Bold; font.letterSpacing: root.trackTight
                }
                Text {
                  anchors.left: parent.left; anchors.baseline: tempVal.baseline
                  textFormat: Text.PlainText; text: "TEMP · M01"
                  color: root.colAmberText; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
                }
              }
              SegmentedLedBar {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 22
                valueRatio: Math.max(0, Math.min(1, (root.tempC - 20) / 80.0))
                litColor: "#D46B00"
              }
            }

            // DISK
            Item {
              width: ledGrid.width - parent.cellW * 3; height: parent.height
              Item {
                anchors.top: parent.top; anchors.topMargin: 6
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 26
                Text {
                  id: diskVal
                  anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText; text: root.diskPct + "%"
                  color: root.diskPct >= 92 ? root.colMagiBorder : (root.diskPct >= 82 ? root.colAmber : root.colInk)
                  font.family: root.fontHud; font.pixelSize: root.typePrimary; font.weight: Font.Bold; font.letterSpacing: root.trackTight
                }
                Text {
                  anchors.left: parent.left; anchors.baseline: diskVal.baseline
                  textFormat: Text.PlainText; text: "DISK · B02"
                  color: root.colAmberText; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
                }
              }
              SegmentedLedBar {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 12
                height: 22
                valueRatio: root.diskPct / 100.0
                litColor: "#D46B00"
              }
            }
          }

          // Vertical divider
          Rectangle {
            id: dockDiv
            anchors.left: ledGrid.right
            anchors.top: parent.top
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            width: 1
            color: root.colAmber
          }

          // Right 38%: Real Rolling 2-Minute CPU + Memory History Graph
          Item {
            anchors.left: dockDiv.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6

            Item {
              id: histHdr
              anchors.top: parent.top
              anchors.topMargin: 6
              anchors.left: parent.left
              anchors.right: parent.right
              height: 26

              Text {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                textFormat: Text.PlainText
                text: "HISTORY · 2M"
                color: root.colAmber
                font.family: root.fontHud
                font.pixelSize: root.typeHud
                font.weight: Font.ExtraBold
                font.letterSpacing: root.trackHeader
              }

              Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                spacing: 12

                Text {
                  textFormat: Text.PlainText
                  text: "CPU " + Math.round(root.cpuPct) + "%"
                  color: root.cpuPct >= 80 ? root.colMagiBorder : root.colAmber
                  font.family: root.fontHud
                  font.pixelSize: root.typeHud
                  font.weight: Font.Bold
                  font.letterSpacing: root.trackBody
                }
                Text {
                  textFormat: Text.PlainText
                  text: "MEM " + root.memPct.toFixed(0) + "%"
                  color: "#2E7D9E"
                  font.family: root.fontHud
                  font.pixelSize: root.typeHud
                  font.weight: Font.Bold
                  font.letterSpacing: root.trackBody
                }
              }
            }

            Rectangle {
              anchors.top: histHdr.bottom
              anchors.topMargin: 2
              anchors.bottom: parent.bottom
              anchors.left: parent.left
              anchors.right: parent.right
              color: "#000000"
              border.color: root.colAmberDim
              border.width: 1

              TelemetryHistoryCanvas {
                anchors.fill: parent
                anchors.margins: 1
                cpuSeries: root.cpuHist
                memSeries: root.memHist
                rev: root.histRev
                currentCpu: root.cpuPct
              }
            }
          }
        }
      }
    }
  }
}
