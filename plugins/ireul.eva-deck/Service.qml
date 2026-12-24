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

  // Snappy 450ms hybrid vein-pulse & live CRT hex-dump mutation tick (zero shadowBlur)
  Timer {
    interval: 450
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

  // v5.3 Option 1 + Option 2 Hybrid Episode 13 MAGI Stage (zero shadowBlur)
  // - Option 2: Algorithmic recursive pitch-black & dried-blood crimson bio-circuit vein corrosion
  // - Option 1: Horizontal CRT sync-tear gashes with shifted scanline slivers & live crimson hex dumps
  component IreulHybridMagiCanvas: Canvas {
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

    property real curReachB: 0.56
    property real curReachC: 0.50
    property real curReachM: 0.52
    property real surgeB: 0.0
    property real surgeC: 0.0
    property real surgeM: 0.0

    property var treeB: []
    property var treeC: []
    property var treeM: []

    function makeRng(seed) {
      var s = seed >>> 0
      return function() {
        s = (s + 0x6D2B79F5) >>> 0
        var t = Math.imul(s ^ (s >>> 15), 1 | s)
        t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296
      }
    }

    // Build jagged organic branching capillary vein tree anchored at a MAGI bus port
    function buildVeinTree(seed, rootX, rootY, baseAngle, spreadAngle, baseLen, maxDepth, trunks) {
      var rng = makeRng(seed)
      var segs = []

      function grow(x, y, ang, len, depth, dist) {
        if (depth <= 0 || segs.length >= 230) return
        var steps = depth >= 4 ? 3 : 2
        var cx = x, cy = y, ca = ang
        var dAccum = dist
        for (var k = 0; k < steps; k++) {
          var stepLen = (len / steps) * (0.78 + rng() * 0.44)
          // Subtle jagged biological kink along circuit lines
          ca += (rng() - 0.5) * (depth >= 4 ? 0.34 : 0.52)
          var nx = cx + Math.cos(ca) * stepLen
          var ny = cy + Math.sin(ca) * stepLen
          dAccum += stepLen
          segs.push({ x1: cx, y1: cy, x2: nx, y2: ny, depth: depth, dist: dAccum })
          cx = nx; cy = ny
          // Occasional mid-branch lateral capillary
          if (depth >= 3 && rng() < 0.36 && segs.length < 230) {
            var side = rng() < 0.5 ? -1 : 1
            grow(cx, cy, ca + side * (0.42 + rng() * 0.55), len * 0.60, depth - 2, dAccum)
          }
        }
        var kids = depth >= 4 ? 2 : (rng() < 0.72 ? 2 : 1)
        for (var b = 0; b < kids; b++) {
          var dir = kids === 2 ? (b === 0 ? -1 : 1) : (rng() < 0.5 ? -1 : 1)
          var childAng = ca + dir * (0.28 + rng() * 0.58)
          grow(cx, cy, childAng, len * (0.64 + rng() * 0.20), depth - 1, dAccum)
        }
      }

      for (var t = 0; t < trunks; t++) {
        var frac = trunks === 1 ? 0 : (t / (trunks - 1) - 0.5)
        var a0 = baseAngle + frac * spreadAngle + (rng() - 0.5) * 0.14
        grow(rootX + frac * 18, rootY, a0, baseLen * (0.85 + rng() * 0.35), maxDepth, 0)
      }
      return segs
    }

    function hex2(n) {
      var v = Math.max(0, Math.min(255, Math.floor(n)))
      return v.toString(16).toUpperCase().padStart(2, "0")
    }
    function hex4(n) {
      var v = ((n % 65536) + 65536) % 65536
      return v.toString(16).toUpperCase().padStart(4, "0")
    }

    Component.onCompleted: {
      treeB = buildVeinTree(1301, 0, -6, -Math.PI / 2, 1.85, 62, 5, 5)
      treeC = buildVeinTree(1303, -94, 58, Math.PI - 0.18, 1.65, 68, 5, 4)
      treeM = buildVeinTree(1307, 94, 58, 0.18, 1.65, 68, 5, 4)
      requestPaint()
    }

    onTickChanged: {
      var tB = Math.max(0.46, Math.min(0.96, 0.44 + loadB * 0.44)) + surgeB
      var tC = (voteC === "REJECT" ? 0.98 : Math.max(0.42, Math.min(0.94, 0.40 + loadC * 0.42))) + surgeC
      var tM = Math.max(0.44, Math.min(0.96, 0.42 + loadM * 0.46)) + surgeM
      curReachB += (tB - curReachB) * 0.25
      curReachC += (tC - curReachC) * 0.25
      curReachM += (tM - curReachM) * 0.25
      surgeB *= 0.62; surgeC *= 0.62; surgeM *= 0.62
      requestPaint()
    }

    onPulseLegChanged: {
      if (pulseLeg === 0) surgeM = 0.12
      else if (pulseLeg === 1) surgeB = 0.12
      else if (pulseLeg === 2) surgeC = 0.12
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

      // 1. Three single burnt-amber MAGI bus bars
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

      // 2. Monolith clipped base + Option 2 recursive bio-circuit veins
      function drawMonolithBase(pts, box, tree, rootX, rootY, reach, vote, isFocused) {
        var isReject = vote === "REJECT"
        var bx = px(box[0]), by = py(box[1])
        var bw = (box[2] - box[0]) * u
        var bh = (box[3] - box[1]) * u
        var maxDist = Math.max(180, 260 * reach)

        ctx.save()
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var i = 1; i < pts.length; i++) ctx.lineTo(px(pts[i][0]), py(pts[i][1]))
        ctx.closePath()
        ctx.fillStyle = isReject ? "#6B0609" : "#1E556E"
        ctx.fill()
        ctx.clip()

        // Subtle dark etched 5x6 schematic grid
        ctx.strokeStyle = isReject ? "rgba(20, 0, 0, 0.45)" : "rgba(6, 22, 32, 0.40)"
        ctx.lineWidth = 1
        for (var gx = 1; gx < 5; gx++) {
          var lx = bx + (bw * gx) / 5
          ctx.beginPath(); ctx.moveTo(lx, by); ctx.lineTo(lx, by + bh); ctx.stroke()
        }
        for (var gy = 1; gy < 6; gy++) {
          var ly = by + (bh * gy) / 6
          ctx.beginPath(); ctx.moveTo(bx, ly); ctx.lineTo(bx + bw, ly); ctx.stroke()
        }

        // Subtle dark corroded root bleed right around the bus entry port
        ctx.fillStyle = "rgba(0, 0, 0, 0.46)"
        ctx.beginPath()
        ctx.arc(px(rootX), py(rootY), (30 + reach * 18) * u, 0, Math.PI * 2)
        ctx.fill()
        ctx.fillStyle = "rgba(143, 8, 12, 0.48)"
        ctx.beginPath()
        ctx.arc(px(rootX), py(rootY), (22 + reach * 12) * u, 0, Math.PI * 2)
        ctx.fill()

        // Pass A: Dried-blood crimson #8F080C corrosion sheath around branching veins
        ctx.lineCap = "square"
        for (var a = 0; a < tree.length; a++) {
          var sA = tree[a]
          if (sA.dist > maxDist) continue
          ctx.strokeStyle = isReject ? "#3A0204" : "#8F080C"
          ctx.lineWidth = Math.max(1.2, (sA.depth * 0.92 + 0.6) * u)
          ctx.beginPath()
          ctx.moveTo(px(sA.x1), py(sA.y1))
          ctx.lineTo(px(sA.x2), py(sA.y2))
          ctx.stroke()
        }

        // Pass B: Razor-sharp pitch-black #000000 capillary vein cores
        for (var b = 0; b < tree.length; b++) {
          var sB = tree[b]
          if (sB.dist > maxDist) continue
          ctx.strokeStyle = "#000000"
          ctx.lineWidth = Math.max(0.7, (sB.depth * 0.52) * u)
          ctx.beginPath()
          ctx.moveTo(px(sB.x1), py(sB.y1))
          ctx.lineTo(px(sB.x2), py(sB.y2))
          ctx.stroke()
        }

        // Pass C: Subtle pulsing burnt-crimson growing tips on active outer capillaries
        ctx.fillStyle = "#C42E14"
        for (var p = 0; p < tree.length; p++) {
          var sP = tree[p]
          if (sP.dist > maxDist - 26 && sP.dist <= maxDist && ((p + tick) % 5 === 0)) {
            ctx.fillRect(px(sP.x2) - 1.5, py(sP.y2) - 1.5, Math.max(2.5, 3.2 * u), Math.max(2.5, 3.2 * u))
          }
        }

        ctx.restore()

        // 3. Burnt rust-crimson monolith perimeter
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
      }

      // 4. Option 1 unclipped horizontal CRT sync-tear gashes + live crimson hex-dump injection
      function drawSyncTear(vxLeft, vxRight, vy, heightU, bleedL, bleedR, seed, hexLabel, callout, calloutSide) {
        var jitterY = ((tick + seed) % 7 === 0) ? ((seed % 2 === 0 ? 1 : -1) * 3) : 0
        var shiftX = (((tick * 3 + seed) % 5) - 2) * 3.5
        var ty = py(vy + jitterY)
        var th = Math.max(7, heightU * u)
        var lx = px(vxLeft - bleedL + shiftX * 0.4)
        var rx = px(vxRight + bleedR + shiftX * 0.4)
        var tw = rx - lx

        // Pitch-black horizontal tear gash
        ctx.fillStyle = "#000000"
        ctx.fillRect(lx, ty, tw, th)

        // Shifted gunmetal steel-blue horizontal CRT scanline slivers (hardware sync tear!)
        ctx.fillStyle = "#1E556E"
        ctx.fillRect(px(vxLeft + shiftX * 1.4), ty - 1.5, (vxRight - vxLeft) * 0.38 * u, Math.max(1.2, 2.0 * u))
        ctx.fillRect(px(vxRight - (vxRight - vxLeft) * 0.28 - shiftX), ty + th - 1.0, (vxRight - vxLeft) * 0.28 * u, Math.max(1.2, 2.0 * u))

        // Razor-thin crimson static streaks framing top & bottom of torn gash (keeps hex dump razor-crisp!)
        ctx.fillStyle = "#8F080C"
        ctx.fillRect(lx - 8 * u, ty + 1, tw * 0.72, Math.max(1.2, 1.8 * u))
        ctx.fillStyle = "#C42E14"
        ctx.fillRect(lx + tw * 0.22, ty + th - Math.max(1.5, 2.0 * u), tw * 0.78 + 6 * u, Math.max(1.0, 1.5 * u))

        // Live mutating blood-crimson monospace hex dump inside torn crack
        var addr = hex4(0x7F40 + seed * 0x110 + (tick * 4))
        var b1 = hex2(cpuInt + tick * 3 + seed)
        var b2 = hex2(memInt + tick * 5 + seed * 2)
        var b3 = hex2(tempInt + (tick % 17))
        var b4 = hex2(0x4E + errCount * 7 + (tick % 9))
        var dumpStr = hexLabel + " " + addr + ": " + b1 + " " + b2 + " " + b3 + " " + b4

        var fontPx = Math.max(7, Math.round(8.5 * u))
        ctx.font = "700 " + fontPx + "px 'JetBrainsMono Nerd Font', 'Liberation Sans', monospace"
        ctx.textBaseline = "middle"
        ctx.textAlign = "left"
        ctx.fillStyle = "#C42E14"
        ctx.fillText(dumpStr, px(vxLeft + 6) + shiftX * 0.3, ty + th * 0.50)

        // Optional outer callout right beside the tear bleeding into the black void
        if (callout) {
          ctx.fillStyle = "#B02A14"
          if (calloutSide === "left") {
            ctx.textAlign = "right"
            ctx.fillText(callout, lx - 6 * u, ty + th * 0.50)
          } else {
            ctx.textAlign = "left"
            ctx.fillText(callout, rx + 6 * u, ty + th * 0.50)
          }
        }
      }

      // Draw all 3 monolith bases + recursive bio-circuit veins
      drawMonolithBase(
        [[-162, -285], [162, -285], [162, -82], [68, -4], [-68, -4], [-162, -82]],
        [-162, -285, 162, -4], treeB, 0, -6, curReachB, voteB, focusNode === 1
      )
      drawMonolithBase(
        [[-440, -68], [-200, -68], [-92, 54], [-92, 268], [-440, 268]],
        [-440, -68, -92, 268], treeC, -94, 58, curReachC, voteC, focusNode === 2
      )
      drawMonolithBase(
        [[440, -68], [200, -68], [92, 54], [92, 268], [440, 268]],
        [92, -68, 440, 268], treeM, 94, 58, curReachM, voteM, focusNode === 0
      )

      // Slice Option 1 horizontal CRT sync tears across veins (staying clear of titles!)
      drawSyncTear(-162, 162, -98, 12, 24, 18, 1, "0x", "0x4B2C: CORRUPT", "right")
      drawSyncTear(-108, 108, -50, 10, 16, 16, 2, "ERR", "ADDR_FAULT 0x0013", "left")

      drawSyncTear(-345, -110, 18, 11, 18, 22, 3, "FF", "", "right")
      drawSyncTear(-440, -92, 86, 12, 24, 14, 4, "MEM", "0x0013", "right")

      drawSyncTear(110, 345, 32, 11, 22, 18, 5, "0x", "SYS_ALARM", "right")
      drawSyncTear(92, 440, 94, 12, 14, 24, 6, "DMA", errCount > 0 ? ("FAULT:" + errCount) : "0x0013", "left")

      // 5. Crisp pure-black monolith labels placed cleanly away from veins & sync tears
      function drawLabel(title, meta, vote, tx, ty) {
        var isReject = vote === "REJECT"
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
        ctx.fillText(meta, cxT, cyT + 27 * u)
      }

      drawLabel("BALTHASAR·2", metaB, voteB, 0, -198)
      drawLabel("CASPER·3", metaC, voteC, -290, 174)
      drawLabel("MELCHIOR·1", metaM, voteM, 290, 174)

      // 6. Floating burnt-amber MAGI label in pure black central void
      ctx.textAlign = "center"
      ctx.textBaseline = "middle"
      ctx.fillStyle = "#E07200"
      ctx.font = "900 " + Math.max(22, Math.round(38 * u)) + "px 'Noto Serif CJK JP', serif"
      ctx.fillText("MAGI", cx, py(52))

      // Subtle CRT scanlines across whole stage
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

          // Option 1 + Option 2 hybrid central MAGI (vein corrosion + CRT sync-tear hex dumps)
          IreulHybridMagiCanvas {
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
