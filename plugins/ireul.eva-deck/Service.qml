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

  readonly property string fontSans: "Liberation Sans"
  readonly property string fontMatisse: "Noto Serif CJK JP"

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

  // Deliberate 750ms architectural percolation tick (low battery draw, zero shadowBlur)
  Timer {
    interval: 750
    running: root.evaActive
    repeat: true
    onTriggered: root.virusTick = (root.virusTick + 1) % 100000
  }

  // Sequential 3-node MAGI bus transfer circuit (CASPER·3 -> MELCHIOR·1 -> BALTHASAR·2 -> CASPER·3)
  SequentialAnimation {
    id: magiBusLoop
    running: root.evaActive
    loops: Animation.Infinite

    // Leg 0: CASPER·3 -> MELCHIOR·1
    PropertyAction { target: root; property: "activeBusLeg"; value: 0 }
    PropertyAction { target: root; property: "legFlashing"; value: false }
    NumberAnimation { target: root; property: "legProgress"; from: 0.0; to: 1.0; duration: 1200; easing.type: Easing.InOutSine }
    PropertyAction { target: root; property: "legFlashing"; value: true }
    ScriptAction { script: root.pendingPulseLeg = 0 }
    PauseAnimation { duration: 120 }

    // Leg 1: MELCHIOR·1 -> BALTHASAR·2
    PropertyAction { target: root; property: "activeBusLeg"; value: 1 }
    PropertyAction { target: root; property: "legFlashing"; value: false }
    NumberAnimation { target: root; property: "legProgress"; from: 0.0; to: 1.0; duration: 720; easing.type: Easing.InOutSine }
    PropertyAction { target: root; property: "legFlashing"; value: true }
    ScriptAction { script: root.pendingPulseLeg = 1 }
    PauseAnimation { duration: 120 }

    // Leg 2: BALTHASAR·2 -> CASPER·3
    PropertyAction { target: root; property: "activeBusLeg"; value: 2 }
    PropertyAction { target: root; property: "legFlashing"; value: false }
    NumberAnimation { target: root; property: "legProgress"; from: 0.0; to: 1.0; duration: 720; easing.type: Easing.InOutSine }
    PropertyAction { target: root; property: "legFlashing"; value: true }
    ScriptAction { script: root.pendingPulseLeg = 2 }
    PauseAnimation { duration: 120 }

    ScriptAction { script: root.busCycleCount = (root.busCycleCount + 1) % 1000 }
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

  // Authentic 1995 Episode 13 ("Ireul_Hacking_Magi.jpg") MAGI Stage
  // Flat ice-cyan monoliths, 3 single amber bus bars, floating amber MAGI,
  // knocked-out pure black labels, and real 2D anisotropic horizontal-strip percolation!
  component IreulAnimeMagiCanvas: Canvas {
    property int tick: 0
    property int pulseLeg: -1
    property int focusNode: 0
    property real targetB: 0.34
    property real targetC: 0.20
    property real targetM: 0.30
    property string voteB: "AGREE"
    property string voteC: "AGREE"
    property string voteM: "AGREE"
    property string metaB: ""
    property string metaC: ""
    property string metaM: ""

    // Coarse architectural stepped grid (16 cols x 24 rows — NO zebra stripes!)
    readonly property int cols: 16
    readonly property int rows: 24
    property var gridB: []
    property var gridC: []
    property var gridM: []
    property bool initialized: false

    function seedStrip(grid, pc, pr, spanX, spanY) {
      for (var dr = -spanY; dr <= spanY; dr++) {
        var r = pr + dr
        if (r < 0 || r >= rows) continue
        var halfW = Math.max(1, Math.round(spanX * (1.0 - Math.abs(dr) / (spanY + 1.5))))
        for (var dc = -halfW; dc <= halfW; dc++) {
          var c = pc + dc
          if (c < 0 || c >= cols) continue
          var idx = r * cols + c
          if (grid[idx] === 0) grid[idx] = 1
        }
      }
      if (pc >= 0 && pc < cols && pr >= 0 && pr < rows) grid[pr * cols + pc] = 1
    }

    function stepAnimeGrid(grid, targetRatio, pc, pr, inject, isReject) {
      var total = cols * rows
      var next = grid.slice()
      var infected = 0
      for (var i = 0; i < total; i++) {
        if (grid[i] >= 1) infected++
      }
      var curRatio = infected / total
      var effTarget = isReject ? 0.94 : targetRatio
      var pressure = effTarget - curRatio

      var pH = Math.max(0.05, Math.min(0.36, 0.14 + pressure * 0.65))
      var pV = pH / 2.6
      var pRetract = Math.max(0.05, Math.min(0.40, 0.15 - pressure * 0.68))

      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          var idx = r * cols + c
          var st = grid[idx]

          var lfOcc = (c > 0) && (grid[idx - 1] >= 1)
          var rtOcc = (c < cols - 1) && (grid[idx + 1] >= 1)
          var upOcc = (r > 0) && (grid[idx - cols] >= 1)
          var dnOcc = (r < rows - 1) && (grid[idx + cols] >= 1)
          var occCount = (lfOcc ? 1 : 0) + (rtOcc ? 1 : 0) + (upOcc ? 1 : 0) + (dnOcc ? 1 : 0)
          var hTouch = lfOcc || rtOcc
          var vTouch = upOcc || dnOcc

          if (st === 3) {
            next[idx] = 1
          } else if (st === 0) {
            if (hTouch && Math.random() < pH) {
              next[idx] = 3
            } else if (vTouch && !hTouch && Math.random() < pV) {
              next[idx] = 3
            }
          } else if (st === 1) {
            // Only retract exposed outer tips so viral mass stays architectural & connected
            if ((!lfOcc || !rtOcc) && occCount <= 2 && Math.random() < pRetract) {
              next[idx] = 0
            }
          } else if (st === 2) {
            if (occCount < 4) next[idx] = 1
          }
        }
      }

      // Carve ONLY 2-4 sparse bold rectangular black core voids inside solid 2x2 regions (NO zebra stripes!)
      for (var vr = 1; vr < rows - 2; vr++) {
        for (var vc = 1; vc < cols - 2; vc++) {
          var vi = vr * cols + vc
          var isSolid2x2 = next[vi] === 1 && next[vi + 1] === 1 && next[vi + cols] === 1 && next[vi + cols + 1] === 1
          if (isSolid2x2) {
            var h = Math.abs(Math.sin(vc * 19.3 + vr * 41.7))
            if (h > 0.92) {
              next[vi] = 2
              if (h > 0.96) next[vi + 1] = 2
            }
          }
        }
      }

      if (inject) {
        var yr = Math.max(3, Math.min(rows - 4, pr + Math.floor((Math.random() - 0.5) * 6)))
        var dir = (pc <= 2) ? 1 : ((pc >= cols - 3) ? -1 : -1)
        var len = 2 + Math.floor(Math.random() * 2)
        for (var f = 0; f < len; f++) {
          var fc = pc + dir * f
          if (fc >= 0 && fc < cols) {
            var fi = yr * cols + fc
            if (next[fi] === 0) next[fi] = 3
          }
        }
      }

      // Keep compact inner-edge breach alive
      var pIdx = pr * cols + pc
      if (next[pIdx] === 0) next[pIdx] = 1
      if (pr - 1 >= 0 && next[pIdx - cols] === 0) next[pIdx - cols] = 1

      return next
    }

    function initGrids() {
      var n = cols * rows
      var b = [], c = [], m = []
      for (var i = 0; i < n; i++) { b.push(0); c.push(0); m.push(0) }
      // Restrained inner-edge breach anchors — leaves main titles 100% clean and untouched!
      seedStrip(b, 12, 19, 2, 2) // BALTHASAR·2 lower-right
      seedStrip(c, 14, 13, 2, 3) // CASPER·3 inner-right edge
      seedStrip(m, 1, 13, 2, 3)  // MELCHIOR·1 inner-left edge
      for (var k = 0; k < 12; k++) {
        b = stepAnimeGrid(b, targetB, 12, 19, false, false)
        c = stepAnimeGrid(c, targetC, 14, 13, false, false)
        m = stepAnimeGrid(m, targetM, 1, 13, false, false)
      }
      gridB = b; gridC = c; gridM = m
      initialized = true
      requestPaint()
    }

    Component.onCompleted: initGrids()

    onTickChanged: {
      if (!initialized) return
      gridB = stepAnimeGrid(gridB, targetB, 12, 19, pulseLeg === 1, voteB === "REJECT")
      gridC = stepAnimeGrid(gridC, targetC, 14, 13, pulseLeg === 2, voteC === "REJECT")
      gridM = stepAnimeGrid(gridM, targetM, 1, 13, pulseLeg === 0, voteM === "REJECT")
      requestPaint()
    }

    onPulseLegChanged: {
      if (!initialized || pulseLeg < 0) return
      if (pulseLeg === 0) gridM = stepAnimeGrid(gridM, targetM, 1, 13, true, voteM === "REJECT")
      else if (pulseLeg === 1) gridB = stepAnimeGrid(gridB, targetB, 12, 19, true, voteB === "REJECT")
      else if (pulseLeg === 2) gridC = stepAnimeGrid(gridC, targetC, 14, 13, true, voteC === "REJECT")
      requestPaint()
    }

    onVoteBChanged: requestPaint()
    onVoteCChanged: requestPaint()
    onVoteMChanged: requestPaint()
    onMetaBChanged: requestPaint()
    onMetaCChanged: requestPaint()
    onMetaMChanged: requestPaint()
    onFocusNodeChanged: requestPaint()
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

      // Burnt industrial 1995 CRT amber bus bars (zero shadowBlur!)
      function drawBus(x1, y1, x2, y2) {
        ctx.strokeStyle = "rgba(224, 114, 0, 0.24)"
        ctx.lineWidth = Math.max(6, 11 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
        ctx.strokeStyle = "#E07200"
        ctx.lineWidth = Math.max(3, 5.2 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
        ctx.strokeStyle = "#D99B4E"
        ctx.lineWidth = Math.max(1, 1.3 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
      }
      drawBus(-118, -46, -158, -12)
      drawBus(118, -46, 158, -12)
      drawBus(-92, 118, 92, 118)

      // 3-pass fused flat grim industrial cel renderer
      function drawMonolith(pts, box, grid, title, vote, meta, tx, ty, isFocused) {
        var isReject = vote === "REJECT"
        var bx = px(box[0]), by = py(box[1])
        var bw = (box[2] - box[0]) * u
        var bh = (box[3] - box[1]) * u
        var cw = bw / cols
        var ch = bh / rows

        ctx.save()
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var i = 1; i < pts.length; i++) ctx.lineTo(px(pts[i][0]), py(pts[i][1]))
        ctx.closePath()
        ctx.fillStyle = isReject ? "#6B0609" : "#1E556E"
        ctx.fill()
        ctx.clip()

        // Recessed industrial 5x6 schematic grid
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

        if (isReject) {
          // Near-total breach with sparse bold black fault blocks
          ctx.fillStyle = "#000000"
          ctx.fillRect(bx + bw * 0.14, by + bh * 0.16, bw * 0.24, bh * 0.045)
          ctx.fillRect(bx + bw * 0.56, by + bh * 0.72, bw * 0.24, bh * 0.045)
        } else if (initialized) {
          // PASS 1: Pure #000000 outer contour fusing touching cells into one sharp silhouette
          ctx.fillStyle = "#000000"
          for (var r1 = 0; r1 < rows; r1++) {
            var ry1 = by + r1 * ch
            for (var c1 = 0; c1 < cols; c1++) {
              if (grid[r1 * cols + c1] >= 1) {
                ctx.fillRect(bx + c1 * cw - 1.5, ry1 - 1.5, cw + 3.0, ch + 3.0)
              }
            }
          }

          // PASS 2: Deep dried-blood crimson #8F080C (brief #B81812 leading edge)
          for (var r2 = 0; r2 < rows; r2++) {
            var ry2 = by + r2 * ch
            for (var c2 = 0; c2 < cols; c2++) {
              var st2 = grid[r2 * cols + c2]
              if (st2 === 1 || st2 === 2) {
                ctx.fillStyle = "#8F080C"
                ctx.fillRect(bx + c2 * cw, ry2, cw + 0.7, ch + 0.7)
              } else if (st2 === 3) {
                ctx.fillStyle = "#B81812"
                ctx.fillRect(bx + c2 * cw, ry2, cw + 0.7, ch + 0.7)
              }
            }
          }

          // PASS 3: Sparse bold black core voids inside solid clusters (NO zebra stripes!)
          ctx.fillStyle = "#000000"
          for (var r3 = 0; r3 < rows; r3++) {
            var ry3 = by + r3 * ch
            for (var c3 = 0; c3 < cols; c3++) {
              if (grid[r3 * cols + c3] === 2) {
                ctx.fillRect(bx + c3 * cw, ry3, cw + 0.6, ch + 0.6)
              }
            }
          }
        }

        ctx.restore()

        // Burnt rust-crimson industrial monolith border (zero shadowBlur)
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var j = 1; j < pts.length; j++) ctx.lineTo(px(pts[j][0]), py(pts[j][1]))
        ctx.closePath()
        ctx.strokeStyle = isFocused ? "rgba(196, 46, 20, 0.45)" : "rgba(143, 8, 12, 0.35)"
        ctx.lineWidth = Math.max(4, (isFocused ? 6.8 : 5.6) * u)
        ctx.stroke()
        ctx.strokeStyle = isFocused ? "#D94524" : "#B02A14"
        ctx.lineWidth = Math.max(1.5, (isFocused ? 2.4 : 2.0) * u)
        ctx.stroke()

        // Crisp pure-black architectural label (NO cyan WordArt halo, NO pill box!)
        var cxT = px(tx), cyT = py(ty)
        ctx.textAlign = "center"
        ctx.textBaseline = "middle"

        var titlePx = Math.max(18, Math.round(30 * u))
        ctx.font = "900 " + titlePx + "px 'Liberation Sans', sans-serif"
        ctx.fillStyle = isReject ? "#E07200" : "#020A10"
        ctx.fillText(title, cxT, cyT)

        var metaPx = Math.max(10, Math.round(12 * u))
        ctx.font = "700 " + metaPx + "px 'Liberation Sans', sans-serif"
        ctx.fillStyle = isReject ? "rgba(217, 155, 78, 0.90)" : "rgba(2, 10, 16, 0.88)"
        ctx.fillText(meta, cxT, cyT + 28 * u)
      }

      // Top-Center: BALTHASAR·2
      drawMonolith(
        [[-162, -285], [162, -285], [162, -82], [68, -4], [-68, -4], [-162, -82]],
        [-162, -285, 162, -4], gridB,
        "BALTHASAR·2", voteB, metaB, 0, -165, focusNode === 1
      )

      // Bottom-Left: CASPER·3
      drawMonolith(
        [[-440, -68], [-200, -68], [-92, 54], [-92, 268], [-440, 268]],
        [-440, -68, -92, 268], gridC,
        "CASPER·3", voteC, metaC, -282, 118, focusNode === 2
      )

      // Bottom-Right: MELCHIOR·1
      drawMonolith(
        [[440, -68], [200, -68], [92, 54], [92, 268], [440, 268]],
        [92, -68, 440, 268], gridM,
        "MELCHIOR·1", voteM, metaM, 282, 118, focusNode === 0
      )

      // Floating burnt-amber MAGI label in pure black void
      ctx.textAlign = "center"
      ctx.textBaseline = "middle"
      ctx.fillStyle = "#E07200"
      ctx.font = "900 " + Math.max(22, Math.round(38 * u)) + "px 'Noto Serif CJK JP', serif"
      ctx.fillText("MAGI", cx, py(52))

      // Subtle CRT scanlines across stage
      ctx.fillStyle = "rgba(0, 0, 0, 0.16)"
      for (var sy = 0; sy < height; sy += 3) {
        ctx.fillRect(0, sy, width, 1)
      }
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
      ctx.font = "700 8px 'Liberation Sans', sans-serif"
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

          // Authentic Episode 13 MAGI stage with fused horizontal-strip percolation algorithm
          IreulAnimeMagiCanvas {
            anchors.fill: parent
            tick: root.virusTick
            pulseLeg: root.pendingPulseLeg
            focusNode: root.activeBusLeg
            voteB: root.balthasarVote
            voteC: root.casperVote
            voteM: root.melchiorVote
            targetB: Math.max(0.10, Math.min(0.45, 0.08 + root.balthasarLoad * 0.28))
            targetC: !root.netOk ? 0.90 : Math.max(0.08, Math.min(0.45, 0.08 + root.casperLoad * 0.24 + root.fleetOfflineCount * 0.06))
            targetM: Math.max(0.08, Math.min(0.48, 0.08 + root.melchiorLoad * 0.34))
            metaB: "MEM " + root.memPct.toFixed(0) + "%  DSK " + root.diskPct + "%"
            metaC: root.casperMetaText
            metaM: "CPU " + Math.round(root.cpuPct) + "%  " + root.tempC + "°C"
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

          // Top-Left Episode 13 提訴 Block (IREUL + diegetic NERV subsystem telemetry)
          Column {
            anchors.top: parent.top
            anchors.left: parent.left
            width: 280
            spacing: 5

            DoubleTealBar { width: parent.width }

            MatisseCanvas {
              width: parent.width
              height: 52
              label: "提訴"
              textColor: root.colAmber
              fontPx: 48
              xScaleVal: 0.78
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
                font.family: root.fontSans
                font.pixelSize: 22
                font.weight: Font.Black
                font.letterSpacing: 2.0
              }
              Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 7
                color: root.statusDotColor
                SequentialAnimation on opacity {
                  loops: Animation.Infinite
                  running: root.evaActive
                  NumberAnimation { to: 0.25; duration: 1100 }
                  NumberAnimation { to: 1.0; duration: 1100 }
                }
              }
            }

            Text {
              textFormat: Text.PlainText
              text: root.linkLineText
              color: root.netLineColor
              font.family: root.fontSans
              font.pixelSize: 13
              font.weight: Font.Bold
              font.letterSpacing: 1.2
            }

            Text {
              textFormat: Text.PlainText
              text: root.tailscaleLineText
              color: root.meshLineColor
              font.family: root.fontSans
              font.pixelSize: 13
              font.weight: Font.Bold
              font.letterSpacing: 1.2
            }

            Text {
              textFormat: Text.PlainText
              text: root.exModeLineText
              color: root.colAmberBright
              font.family: root.fontSans
              font.pixelSize: 13
              font.weight: Font.Bold
              font.letterSpacing: 1.2
            }

            Text {
              textFormat: Text.PlainText
              text: root.priorityLineText
              color: root.priorityColor
              font.family: root.fontSans
              font.pixelSize: 12
              font.weight: Font.Bold
              font.letterSpacing: 1.2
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

            // Optional config-driven FLEET_SYS panel (hidden when eva-nerv-fleet.json absent)
            Column {
              visible: root.fleetNodes.length > 0
              width: 164
              spacing: 4

              Rectangle { width: parent.width; height: 1; color: root.colAmberDim }
              Item { width: 1; height: 2 }

              Item {
                width: parent.width
                height: 15
                Text {
                  anchors.left: parent.left
                  anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText
                  text: "FLEET_SYS"
                  color: root.colAmber
                  font.family: root.fontSans
                  font.pixelSize: 11
                  font.weight: Font.Black
                  font.letterSpacing: 1.4
                }
                Text {
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText
                  text: root.fleetOnlineCount + "/" + root.fleetNodes.length + " ON"
                  color: root.fleetOnlineCount === root.fleetNodes.length ? root.colGreen : root.colGoldStamp
                  font.family: root.fontSans
                  font.pixelSize: 10
                  font.weight: Font.Black
                  font.letterSpacing: 0.8
                }
              }

              Repeater {
                model: root.fleetNodes
                Item {
                  required property var modelData
                  width: parent.width
                  height: 16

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
                    font.family: root.fontSans
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                  }
                  Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: modelData.online ? "ON" : "OFF"
                    color: modelData.online ? root.colGreen : root.colMagiBorder
                    font.family: root.fontSans
                    font.pixelSize: 10
                    font.weight: Font.Black
                    font.letterSpacing: 0.8
                  }
                }
              }
            }
          }

          // Top-Right Episode 13 決議 Block (stamp + single plain-English status reason)
          Column {
            anchors.top: parent.top
            anchors.right: parent.right
            width: 248
            spacing: 6

            DoubleTealBar { width: parent.width }

            MatisseCanvas {
              width: parent.width
              height: 52
              label: "決議"
              textColor: root.colAmber
              fontPx: 48
              xScaleVal: 0.78
              alignMode: "center"
            }

            DoubleTealBar { width: parent.width }

            Item { width: 1; height: 6 }

            // Iconic double-framed 審議中 / 可決 / 侵入 stamp box
            Rectangle {
              anchors.horizontalCenter: parent.horizontalCenter
              width: 196
              height: 56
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
                  fontPx: 34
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
              font.family: root.fontSans
              font.pixelSize: 12
              font.weight: Font.Black
              font.letterSpacing: 1.2
            }

            Item { width: 1; height: 4 }

            // 3 live recessed military MAGI vote switches (zero baby-blue candy buttons!)
            Row {
              anchors.horizontalCenter: parent.horizontalCenter
              spacing: 6

              Rectangle {
                width: 60; height: 22
                color: root.melchiorVote === "REJECT" ? root.colIreulRed : (root.melchiorVote === "WARN" ? root.colGoldStamp : "#0A0500")
                border.color: root.activeBusLeg === 0 ? "#D99B4E" : (root.melchiorVote === "REJECT" ? "#C42E14" : root.colAmberText)
                border.width: root.activeBusLeg === 0 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "M·01"
                  color: root.melchiorVote === "AGREE" ? root.colAmber : "#000000"
                  font.family: root.fontSans; font.pixelSize: 10; font.weight: Font.Black; font.letterSpacing: 0.8
                }
              }

              Rectangle {
                width: 60; height: 22
                color: root.balthasarVote === "REJECT" ? root.colIreulRed : (root.balthasarVote === "WARN" ? root.colGoldStamp : "#0A0500")
                border.color: root.activeBusLeg === 1 ? "#D99B4E" : (root.balthasarVote === "REJECT" ? "#C42E14" : root.colAmberText)
                border.width: root.activeBusLeg === 1 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "B·02"
                  color: root.balthasarVote === "AGREE" ? root.colAmber : "#000000"
                  font.family: root.fontSans; font.pixelSize: 10; font.weight: Font.Black; font.letterSpacing: 0.8
                }
              }

              Rectangle {
                width: 60; height: 22
                color: root.casperVote === "REJECT" ? root.colIreulRed : (root.casperVote === "WARN" ? root.colGoldStamp : "#0A0500")
                border.color: root.activeBusLeg === 2 ? "#D99B4E" : (root.casperVote === "REJECT" ? "#C42E14" : root.colAmberText)
                border.width: root.activeBusLeg === 2 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "C·03"
                  color: root.casperVote === "AGREE" ? root.colAmber : "#000000"
                  font.family: root.fontSans; font.pixelSize: 10; font.weight: Font.Black; font.letterSpacing: 0.8
                }
              }
            }

            Item { width: 1; height: 8 }

            // Compact live ERR_LOG feed tucked cleanly in right black margin (zero MELCHIOR overlap)
            Item {
              width: parent.width
              height: errCol.implicitHeight

              Column {
                id: errCol
                anchors.right: parent.right
                width: 170
                spacing: 4

                Rectangle { width: parent.width; height: 1; color: root.colAmberDim }
                Item { width: 1; height: 2 }

                Item {
                  width: parent.width
                  height: 15
                  Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: "ERR_LOG"
                    color: root.colAmber
                    font.family: root.fontSans
                    font.pixelSize: 11
                    font.weight: Font.Black
                    font.letterSpacing: 1.2
                  }
                  Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: root.errLogs.length === 0 ? "0 ERR" : (root.errLogs.length + " FAULT")
                    color: root.errLogs.length === 0 ? root.colGreen : root.colMagiBorder
                    font.family: root.fontSans
                    font.pixelSize: 10
                    font.weight: Font.Black
                  }
                }

                Text {
                  visible: root.errLogs.length === 0
                  width: parent.width
                  textFormat: Text.PlainText
                  text: "0 FAULTS · CLEAN"
                  color: root.colTealRule
                  font.family: root.fontSans
                  font.pixelSize: 10
                  font.weight: Font.Bold
                  font.letterSpacing: 0.7
                }

                Repeater {
                  model: root.errLogs
                  Text {
                    required property string modelData
                    width: parent.width
                    textFormat: Text.PlainText
                    text: modelData
                    elide: Text.ElideRight
                    color: modelData.indexOf("FAIL ") === 0 ? "#FF5C54" : root.colAmberBright
                    font.family: root.fontSans
                    font.pixelSize: 9
                    font.weight: Font.Bold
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

          // Left 62%: 4-column segmented LED telemetry meters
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
              Text {
                anchors.top: parent.top; anchors.topMargin: 8; anchors.left: parent.left; anchors.leftMargin: 12
                textFormat: Text.PlainText; text: "CPU · M01"
                color: root.colAmberText; font.family: root.fontSans; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.2
              }
              Text {
                anchors.top: parent.top; anchors.topMargin: 4; anchors.right: parent.right; anchors.rightMargin: 12
                textFormat: Text.PlainText; text: Math.round(root.cpuPct) + "%"
                color: root.cpuPct >= 88 ? root.colMagiBorder : (root.cpuPct >= 65 ? root.colAmber : root.colInk)
                font.family: root.fontSans; font.pixelSize: 22; font.weight: Font.Black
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
              Text {
                anchors.top: parent.top; anchors.topMargin: 8; anchors.left: parent.left; anchors.leftMargin: 12
                textFormat: Text.PlainText; text: "MEM · B02"
                color: root.colAmberText; font.family: root.fontSans; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.2
              }
              Text {
                anchors.top: parent.top; anchors.topMargin: 4; anchors.right: parent.right; anchors.rightMargin: 12
                textFormat: Text.PlainText; text: root.memPct.toFixed(0) + "%"
                color: root.memPct >= 90 ? root.colMagiBorder : (root.memPct >= 78 ? root.colAmber : root.colInk)
                font.family: root.fontSans; font.pixelSize: 22; font.weight: Font.Black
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
              Text {
                anchors.top: parent.top; anchors.topMargin: 8; anchors.left: parent.left; anchors.leftMargin: 12
                textFormat: Text.PlainText; text: "TEMP · M01"
                color: root.colAmberText; font.family: root.fontSans; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.2
              }
              Text {
                anchors.top: parent.top; anchors.topMargin: 4; anchors.right: parent.right; anchors.rightMargin: 12
                textFormat: Text.PlainText; text: root.tempC + "°C"
                color: root.tempC >= 88 ? root.colMagiBorder : (root.tempC >= 75 ? root.colAmber : root.colInk)
                font.family: root.fontSans; font.pixelSize: 22; font.weight: Font.Black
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
              Text {
                anchors.top: parent.top; anchors.topMargin: 8; anchors.left: parent.left; anchors.leftMargin: 12
                textFormat: Text.PlainText; text: "DISK · B02"
                color: root.colAmberText; font.family: root.fontSans; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.2
              }
              Text {
                anchors.top: parent.top; anchors.topMargin: 4; anchors.right: parent.right; anchors.rightMargin: 12
                textFormat: Text.PlainText; text: root.diskPct + "%"
                color: root.diskPct >= 92 ? root.colMagiBorder : (root.diskPct >= 82 ? root.colAmber : root.colInk)
                font.family: root.fontSans; font.pixelSize: 22; font.weight: Font.Black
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
            anchors.topMargin: 8
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6

            Item {
              id: histHdr
              anchors.top: parent.top
              anchors.left: parent.left
              anchors.right: parent.right
              height: 18

              Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5

                MatisseCanvas {
                  anchors.verticalCenter: parent.verticalCenter
                  width: 44; height: 16
                  label: "波形記録"
                  textColor: root.colAmber
                  fontPx: 14
                  xScaleVal: 0.72
                  alignMode: "left"
                }

                Text {
                  anchors.verticalCenter: parent.verticalCenter
                  textFormat: Text.PlainText
                  text: "· 2M"
                  color: root.colAmberText
                  font.family: root.fontSans
                  font.pixelSize: 11
                  font.weight: Font.Black
                  font.letterSpacing: 1.2
                }
              }

              Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                Text {
                  textFormat: Text.PlainText
                  text: "CPU " + Math.round(root.cpuPct) + "%"
                  color: root.cpuPct >= 80 ? root.colMagiBorder : root.colAmber
                  font.family: root.fontSans
                  font.pixelSize: 11
                  font.weight: Font.Black
                }
                Text {
                  textFormat: Text.PlainText
                  text: "MEM " + root.memPct.toFixed(0) + "%"
                  color: "#2E7D9E"
                  font.family: root.fontSans
                  font.pixelSize: 11
                  font.weight: Font.Black
                }
              }
            }

            Rectangle {
              anchors.top: histHdr.bottom
              anchors.topMargin: 4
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
