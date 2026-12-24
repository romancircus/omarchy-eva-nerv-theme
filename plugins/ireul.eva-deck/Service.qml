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

  // Episode 13 "Lilliputian Hitcher" / IREUL palette (zero shadowBlur)
  readonly property color colVoid: "#000000"
  readonly property color colAmber: "#FF8C00"
  readonly property color colAmberBright: "#FFB347"
  readonly property color colAmberDim: "#4D2200"
  readonly property color colAmberText: "#CC6E00"
  readonly property color colTealRule: "#28D898"
  readonly property color colMagiCyan: "#4AB3E2"
  readonly property color colMagiBorder: "#FF3B1F"
  readonly property color colIreulRed: "#C80010"
  readonly property color colGoldStamp: "#E8B830"
  readonly property color colGreen: "#33FF55"
  readonly property color colInk: "#FFD48A"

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

  // Fast 240ms cellular-automaton tick (~4 FPS, flat fillRect only, zero shadowBlur)
  Timer {
    interval: 240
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
          ? (i >= segments - 2 ? root.colMagiBorder : (i >= segments - 5 ? root.colAmber : litColor))
          : "#160A00"
        ctx.fillRect(i * (segW + gap), 0, Math.max(2, segW), height)
      }
    }
  }

  // LAYER 1: Static VLSI Silicon Base + Double-Rail Amber MAGI Bus Conduits (0% ongoing CPU!)
  component MagiSiliconBaseCanvas: Canvas {
    property string voteB: "AGREE"
    property string voteC: "AGREE"
    property string voteM: "AGREE"
    property int focusNode: 0
    readonly property string siliconUrl: Qt.resolvedUrl("magi_silicon_dark.jpg")

    onVoteBChanged: requestPaint()
    onVoteCChanged: requestPaint()
    onVoteMChanged: requestPaint()
    onFocusNodeChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onImageLoaded: requestPaint()
    Component.onCompleted: loadImage(siliconUrl)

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

      // Double-rail glowing amber MAGI bus conduits (zero shadowBlur)
      function drawDoubleBus(x1, y1, x2, y2) {
        var dx = x2 - x1, dy = y2 - y1
        var len = Math.max(1, Math.sqrt(dx * dx + dy * dy))
        var nx = (-dy / len) * 6.5
        var ny = (dx / len) * 6.5
        var rails = [1, -1]
        for (var r = 0; r < 2; r++) {
          var s = rails[r]
          var ax = px(x1 + nx * s), ay = py(y1 + ny * s)
          var bx = px(x2 + nx * s), by = py(y2 + ny * s)
          ctx.strokeStyle = "rgba(255, 140, 0, 0.25)"
          ctx.lineWidth = Math.max(5, 9 * u)
          ctx.beginPath(); ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.stroke()
          ctx.strokeStyle = "#FF8C00"
          ctx.lineWidth = Math.max(2, 3.8 * u)
          ctx.beginPath(); ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.stroke()
          ctx.strokeStyle = "#FFE6A8"
          ctx.lineWidth = Math.max(1, 1.2 * u)
          ctx.beginPath(); ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.stroke()
        }
      }
      drawDoubleBus(-118, -46, -158, -12)
      drawDoubleBus(118, -46, 158, -12)
      drawDoubleBus(-92, 118, 92, 118)
      // Inner secondary tie-bars forming central MAGI inverted triangle (wide enough for clean MAGI text)
      ctx.strokeStyle = "#FF8C00"
      ctx.lineWidth = Math.max(1.5, 2.2 * u)
      ctx.beginPath()
      ctx.moveTo(px(-78), py(6)); ctx.lineTo(px(78), py(6))
      ctx.lineTo(px(0), py(110)); ctx.closePath()
      ctx.stroke()
      ctx.strokeStyle = "rgba(255, 212, 138, 0.65)"
      ctx.lineWidth = 1
      ctx.beginPath()
      ctx.moveTo(px(-66), py(12)); ctx.lineTo(px(66), py(12))
      ctx.lineTo(px(0), py(98)); ctx.closePath()
      ctx.stroke()

      // Central floating amber MAGI emblem cleanly centered inside inverted triangle
      ctx.textAlign = "center"
      ctx.textBaseline = "middle"
      ctx.fillStyle = "#FF8C00"
      ctx.font = "900 " + Math.max(15, Math.round(22 * u)) + "px 'Noto Serif CJK JP', serif"
      ctx.fillText("MAGI", cx, py(39))

      var imgReady = isImageLoaded(siliconUrl)

      function drawSiliconMonolith(pts, box, crop, vote, isFocused) {
        var isReject = vote === "REJECT"
        var bx = px(box[0]), by = py(box[1])
        var bw = (box[2] - box[0]) * u
        var bh = (box[3] - box[1]) * u

        ctx.save()
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var i = 1; i < pts.length; i++) ctx.lineTo(px(pts[i][0]), py(pts[i][1]))
        ctx.closePath()
        ctx.fillStyle = isReject ? "#260205" : "#071E30"
        ctx.fill()
        ctx.clip()

        if (imgReady) {
          ctx.globalAlpha = isReject ? 0.35 : 0.96
          ctx.drawImage(siliconUrl, crop[0], crop[1], crop[2], crop[3], bx, by, bw, bh)
          ctx.globalAlpha = 1.0
        } else {
          // Minimal dark fallback grid only before texture finishes loading
          ctx.strokeStyle = "rgba(74, 179, 226, 0.22)"
          ctx.lineWidth = 1
          for (var gx = 1; gx < 8; gx++) {
            var lx = bx + (bw * gx) / 8
            ctx.beginPath(); ctx.moveTo(lx, by); ctx.lineTo(lx, by + bh); ctx.stroke()
          }
          for (var gy = 1; gy < 6; gy++) {
            var ly = by + (bh * gy) / 6
            ctx.beginPath(); ctx.moveTo(bx, ly); ctx.lineTo(bx + bw, ly); ctx.stroke()
          }
        }

        // Subtle inner cyan architectural rim
        ctx.strokeStyle = isReject ? "rgba(255, 59, 31, 0.50)" : "rgba(74, 179, 226, 0.45)"
        ctx.lineWidth = Math.max(2, 4 * u)
        ctx.stroke()
        ctx.restore()

        // Outer glowing red-orange monolith perimeter (zero shadowBlur)
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var j = 1; j < pts.length; j++) ctx.lineTo(px(pts[j][0]), py(pts[j][1]))
        ctx.closePath()
        ctx.strokeStyle = isFocused ? "rgba(255, 107, 71, 0.52)" : "rgba(255, 59, 31, 0.30)"
        ctx.lineWidth = Math.max(4, (isFocused ? 8.0 : 6.0) * u)
        ctx.stroke()
        ctx.strokeStyle = isFocused ? "#FF6B47" : "#FF3B1F"
        ctx.lineWidth = Math.max(1.5, (isFocused ? 2.6 : 2.1) * u)
        ctx.stroke()
      }

      // Distinct crops from 1200x675 magi_silicon_dark.jpg so each brain has unique IC die geometry
      drawSiliconMonolith(
        [[-162, -285], [162, -285], [162, -82], [68, -4], [-68, -4], [-162, -82]],
        [-162, -285, 162, -4], [250, 90, 700, 500], voteB, focusNode === 1
      )
      drawSiliconMonolith(
        [[-440, -68], [-200, -68], [-92, 54], [-92, 268], [-440, 268]],
        [-440, -68, -92, 268], [0, 0, 720, 620], voteC, focusNode === 2
      )
      drawSiliconMonolith(
        [[440, -68], [200, -68], [92, 54], [92, 268], [440, 268]],
        [92, -68, 440, 268], [480, 55, 720, 620], voteM, focusNode === 0
      )
    }
  }

  // LAYER 2: Real 5-State 2D Cellular Automaton Percolation + Firewall Sparks (240ms, ZERO shadowBlur!)
  // States: 0=HEALTHY (transparent silicon), 1=FRONTIER (#FF3B1F), 2=INFECTED (#C80010/#8A000C),
  //         3=NECROTIC (#040001 void), 4=FIREWALL SPARK (#E6FAFF/#7AE8FF cross-flare, heals -> 0 next tick)
  component IreulCellularCanvas: Canvas {
    property int tick: 0
    property int pulseLeg: -1
    property real targetB: 0.38
    property real targetC: 0.28
    property real targetM: 0.34
    property string voteB: "AGREE"
    property string voteC: "AGREE"
    property string voteM: "AGREE"

    readonly property int cols: 36
    readonly property int rows: 26
    property var gridB: []
    property var gridC: []
    property var gridM: []
    property bool initialized: false

    function seedCluster(grid, pc, pr, radius) {
      for (var dc = -radius; dc <= radius; dc++) {
        for (var dr = -radius; dr <= radius; dr++) {
          var c = pc + dc, r = pr + dr
          if (c < 0 || c >= cols || r < 0 || r >= rows) continue
          if (Math.abs(dc) + Math.abs(dr) <= radius + 1) {
            var idx = r * cols + c
            if (grid[idx] === 0 && Math.random() < 0.78) grid[idx] = (Math.abs(dc) + Math.abs(dr) >= radius ? 1 : 2)
          }
        }
      }
      if (pc >= 0 && pc < cols && pr >= 0 && pr < rows) grid[pr * cols + pc] = 2
    }

    function stepGrid(grid, targetRatio, pc, pr, inject, isReject) {
      var total = cols * rows
      var next = grid.slice()
      var infected = 0
      for (var i = 0; i < total; i++) {
        if (grid[i] >= 1 && grid[i] <= 3) infected++
      }
      var curRatio = infected / total
      var effTarget = isReject ? 0.90 : targetRatio
      var pressure = effTarget - curRatio

      var pInfect = Math.max(0.05, Math.min(0.46, 0.16 + pressure * 0.85))
      var pHeal = Math.max(0.04, Math.min(0.42, 0.15 - pressure * 0.82))

      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          var idx = r * cols + c
          var st = grid[idx]

          // Check 4 orthogonal neighbors
          var infN = 0
          var healthyN = 0
          var upInf = (r > 0) && (grid[idx - cols] === 1 || grid[idx - cols] === 2)
          var dnInf = (r < rows - 1) && (grid[idx + cols] === 1 || grid[idx + cols] === 2)
          var lfInf = (c > 0) && (grid[idx - 1] === 1 || grid[idx - 1] === 2)
          var rtInf = (c < cols - 1) && (grid[idx + 1] === 1 || grid[idx + 1] === 2)
          if (upInf) infN++; else if (r > 0 && grid[idx - cols] === 0) healthyN++
          if (dnInf) infN++; else if (r < rows - 1 && grid[idx + cols] === 0) healthyN++
          if (lfInf) infN++; else if (c > 0 && grid[idx - 1] === 0) healthyN++
          if (rtInf) infN++; else if (c < cols - 1 && grid[idx + 1] === 0) healthyN++

          var allSolid = true
          if (r > 0 && (grid[idx - cols] === 0 || grid[idx - cols] === 4)) allSolid = false
          if (r < rows - 1 && (grid[idx + cols] === 0 || grid[idx + cols] === 4)) allSolid = false
          if (c > 0 && (grid[idx - 1] === 0 || grid[idx - 1] === 4)) allSolid = false
          if (c < cols - 1 && (grid[idx + 1] === 0 || grid[idx + 1] === 4)) allSolid = false

          if (st === 4) {
            // Firewall spark flashes 1 tick then restores silicon to healthy!
            next[idx] = 0
          } else if (st === 0) {
            if (infN > 0) {
              // Slight horizontal/vertical finger bias for authentic rectilinear PCB percolation
              var boost = ((lfInf || rtInf) && !(upInf || dnInf)) ? 1.28 : 1.0
              if (Math.random() < pInfect * (0.55 + infN * 0.28) * boost) next[idx] = 1
            }
          } else if (st === 1) {
            if (healthyN > 0 && Math.random() < pHeal * 0.65) {
              next[idx] = 4 // Firewall counter-attack spark!
            } else if (Math.random() < 0.58) {
              next[idx] = 2
            }
          } else if (st === 2) {
            if (allSolid && Math.random() < 0.26) {
              next[idx] = 3 // Hollow into necrotic pitch-black core
            } else if (healthyN > 0 && Math.random() < pHeal * 0.52) {
              next[idx] = 4 // Firewall strikes exposed edge
            } else if (healthyN > 0 && Math.random() < 0.08) {
              next[idx] = 1 // Re-ignite active frontier
            }
          } else if (st === 3) {
            if (healthyN > 0 && Math.random() < 0.35) {
              next[idx] = 2 // Erosion on exposed necrotic edge
            }
          }
        }
      }

      if (inject) {
        // Fresh viral burst from MAGI bus port when packet arrives
        seedCluster(next, pc, pr, 2)
        // Secondary random frontier surge pocket
        for (var s = 0; s < 3; s++) {
          var rc = Math.floor(Math.random() * cols)
          var rr = Math.floor(Math.random() * rows)
          var ri = rr * cols + rc
          if (next[ri] === 1 || next[ri] === 2) seedCluster(next, rc, rr, 1)
        }
      }

      // Keep port breach alive so the simulation never dies out
      var portIdx = pr * cols + pc
      if (next[portIdx] === 0) next[portIdx] = 1
      if (pc + 1 < cols && next[portIdx + 1] === 0 && Math.random() < 0.45) next[portIdx + 1] = 1
      if (pr - 1 >= 0 && next[portIdx - cols] === 0 && Math.random() < 0.45) next[portIdx - cols] = 1

      return next
    }

    function initGrids() {
      var n = cols * rows
      var b = [], c = [], m = []
      for (var i = 0; i < n; i++) { b.push(0); c.push(0); m.push(0) }
      // Seed at exact central MAGI bus entry ports
      seedCluster(b, 18, 24, 4) // BALTHASAR·2 bottom center
      seedCluster(c, 33, 13, 4) // CASPER·3 inner-right edge
      seedCluster(m, 2, 13, 4)  // MELCHIOR·1 inner-left edge
      // Pre-warm 10 simulation steps so desktop starts with mature organic percolation!
      for (var k = 0; k < 10; k++) {
        b = stepGrid(b, targetB, 18, 24, false, false)
        c = stepGrid(c, targetC, 33, 13, false, false)
        m = stepGrid(m, targetM, 2, 13, false, false)
      }
      gridB = b; gridC = c; gridM = m
      initialized = true
      requestPaint()
    }

    Component.onCompleted: initGrids()

    onTickChanged: {
      if (!initialized) return
      var injM = (pulseLeg === 0)
      var injB = (pulseLeg === 1)
      var injC = (pulseLeg === 2)
      gridB = stepGrid(gridB, targetB, 18, 24, injB, voteB === "REJECT")
      gridC = stepGrid(gridC, targetC, 33, 13, injC, voteC === "REJECT")
      gridM = stepGrid(gridM, targetM, 2, 13, injM, voteM === "REJECT")
      requestPaint()
    }

    onPulseLegChanged: {
      if (!initialized || pulseLeg < 0) return
      if (pulseLeg === 0) gridM = stepGrid(gridM, targetM, 2, 13, true, voteM === "REJECT")
      else if (pulseLeg === 1) gridB = stepGrid(gridB, targetB, 18, 24, true, voteB === "REJECT")
      else if (pulseLeg === 2) gridC = stepGrid(gridC, targetC, 33, 13, true, voteC === "REJECT")
      requestPaint()
    }

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
      var ctx = getContext("2d")
      ctx.clearRect(0, 0, width, height)
      if (!initialized || width < 200 || height < 160) return

      var cx = width / 2
      var cy = height / 2 + 6
      var u = Math.min(width / 1180, height / 620)
      function px(vx) { return cx + vx * u }
      function py(vy) { return cy + vy * u }

      function renderBrain(pts, box, grid, dirSign) {
        var bx = px(box[0]), by = py(box[1])
        var bw = (box[2] - box[0]) * u
        var bh = (box[3] - box[1]) * u
        var cw = bw / cols
        var ch = bh / rows
        var sparks = []

        ctx.save()
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var i = 1; i < pts.length; i++) ctx.lineTo(px(pts[i][0]), py(pts[i][1]))
        ctx.closePath()
        ctx.clip()

        for (var r = 0; r < rows; r++) {
          var ry = by + r * ch
          for (var c = 0; c < cols; c++) {
            var st = grid[r * cols + c]
            if (st === 0) continue
            var rx = bx + c * cw

            if (st === 3) {
              // Pitch-black hollowed necrotic void with rare dying red silicon speck
              ctx.fillStyle = "#040001"
              ctx.fillRect(rx, ry, cw + 0.6, ch + 0.6)
              if (((c * 17 + r * 31 + tick) % 19) === 0) {
                ctx.fillStyle = "#5A060E"
                ctx.fillRect(rx + cw * 0.35, ry + ch * 0.35, Math.max(1.5, cw * 0.28), Math.max(1.5, ch * 0.28))
              }
            } else if (st === 2) {
              // Rich stepped crimson cellular cluster
              ctx.fillStyle = (((c ^ r) & 1) === 0) ? "#C80010" : "#8A000C"
              ctx.fillRect(rx, ry, cw + 0.5, ch + 0.5)
              if (((c * 13 + r * 7) % 11) === 0) {
                ctx.fillStyle = "#000000"
                ctx.fillRect(rx + cw * 0.2, ry + ch * 0.25, cw * 0.35, ch * 0.3)
              }
            } else if (st === 1) {
              // Blazing active infection frontier + rare horizontal digital scanline tear
              ctx.fillStyle = (((c + r + tick) & 1) === 0) ? "#FF3B1F" : "#FF6B47"
              ctx.fillRect(rx, ry, cw + 0.5, ch + 0.5)
              if (((c * 29 + r * 11 + tick * 7) % 9) === 0) {
                var tearLen = cw * (1.8 + ((c + tick) % 3) * 0.9)
                var tx0 = dirSign < 0 ? (rx - tearLen + cw) : rx
                ctx.fillStyle = "rgba(255, 59, 31, 0.85)"
                ctx.fillRect(tx0, ry + ch * 0.42, tearLen, Math.max(1.5, ch * 0.18))
              }
            } else if (st === 4) {
              sparks.push({ x: rx, y: ry })
            }
          }
        }

        // Render crisp white-cyan firewall counter-attack cross-sparks on top
        for (var s = 0; s < sparks.length; s++) {
          var sp = sparks[s]
          ctx.fillStyle = "rgba(122, 232, 255, 0.72)"
          ctx.fillRect(sp.x - cw * 0.85, sp.y + ch * 0.40, cw * 2.7, Math.max(1.5, ch * 0.22))
          ctx.fillRect(sp.x + cw * 0.40, sp.y - ch * 0.45, Math.max(1.5, cw * 0.22), ch * 1.9)
          ctx.fillStyle = "#E6FAFF"
          ctx.fillRect(sp.x + cw * 0.1, sp.y + ch * 0.1, Math.max(2, cw * 0.8), Math.max(2, ch * 0.8))
        }

        ctx.restore()
      }

      renderBrain(
        [[-162, -285], [162, -285], [162, -82], [68, -4], [-68, -4], [-162, -82]],
        [-162, -285, 162, -4], gridB, 0
      )
      renderBrain(
        [[-440, -68], [-200, -68], [-92, 54], [-92, 268], [-440, 268]],
        [-440, -68, -92, 268], gridC, -1
      )
      renderBrain(
        [[440, -68], [200, -68], [92, 54], [92, 268], [440, 268]],
        [92, -68, 440, 268], gridM, 1
      )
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

      // Draw MEM first (background), CPU on top (foreground)
      drawSeries(memSeries, "#4AB3E2", 0.08, true)
      var cpuCol = currentCpu >= 80 ? "#FF2A1F" : "#33FF55"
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

          // Layer 1: Static VLSI silicon base + double-rail amber bus conduits (0% ongoing CPU)
          MagiSiliconBaseCanvas {
            anchors.fill: parent
            voteB: root.balthasarVote
            voteC: root.casperVote
            voteM: root.melchiorVote
            focusNode: root.activeBusLeg
          }

          // Layer 2: Real 5-state 2D cellular-automaton Ireul percolation + firewall sparks
          IreulCellularCanvas {
            anchors.fill: parent
            tick: root.virusTick
            pulseLeg: root.pendingPulseLeg
            voteB: root.balthasarVote
            voteC: root.casperVote
            voteM: root.melchiorVote
            targetB: Math.max(0.18, Math.min(0.82, 0.16 + root.balthasarLoad * 0.58))
            targetC: !root.netOk ? 0.90 : Math.max(0.15, Math.min(0.82, 0.14 + root.casperLoad * 0.45 + root.fleetOfflineCount * 0.08))
            targetM: Math.max(0.18, Math.min(0.82, 0.16 + root.melchiorLoad * 0.62))
          }

          // Layer 3: Crisp dark cyan-framed MAGI nameplates positioned cleanly away from the breach ports
          Item {
            id: magiNameplates
            anchors.fill: parent
            readonly property real u: Math.min(width / 1180, height / 620)
            readonly property real cx: width / 2
            readonly property real cy: height / 2 + 6

            // BALTHASAR·2 (top area, leaving lower port open for upward percolation)
            Rectangle {
              x: magiNameplates.cx - width / 2
              y: magiNameplates.cy - 216 * magiNameplates.u - height / 2
              width: balthCol.implicitWidth + 24 * magiNameplates.u
              height: balthCol.implicitHeight + 12 * magiNameplates.u
              color: "#EB051420"
              border.color: root.balthasarVote === "REJECT" ? "#FF3B1F" : "#4AB3E2"
              border.width: 1
              Column {
                id: balthCol
                anchors.centerIn: parent
                spacing: 2
                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText; text: "BALTHASAR·2"
                  color: "#FFB347"; font.family: root.fontSans; font.pixelSize: Math.max(15, Math.round(23 * magiNameplates.u)); font.weight: Font.Black; font.letterSpacing: 1.5
                }
                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText; text: "MEM " + root.memPct.toFixed(0) + "%  ·  DSK " + root.diskPct + "%"
                  color: "#A8E6FF"; font.family: root.fontSans; font.pixelSize: Math.max(9, Math.round(11 * magiNameplates.u)); font.weight: Font.Bold; font.letterSpacing: 1.0
                }
              }
            }

            // CASPER·3 (outer-left quiet zone, leaving inner-right port open)
            Rectangle {
              x: magiNameplates.cx - 310 * magiNameplates.u - width / 2
              y: magiNameplates.cy + 106 * magiNameplates.u - height / 2
              width: caspCol.implicitWidth + 24 * magiNameplates.u
              height: caspCol.implicitHeight + 12 * magiNameplates.u
              color: "#EB051420"
              border.color: root.casperVote === "REJECT" ? "#FF3B1F" : "#4AB3E2"
              border.width: 1
              Column {
                id: caspCol
                anchors.centerIn: parent
                spacing: 2
                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText; text: "CASPER·3"
                  color: "#FFB347"; font.family: root.fontSans; font.pixelSize: Math.max(15, Math.round(23 * magiNameplates.u)); font.weight: Font.Black; font.letterSpacing: 1.5
                }
                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText; text: root.casperMetaText
                  color: root.netOk ? "#A8E6FF" : "#FF5C54"; font.family: root.fontSans; font.pixelSize: Math.max(9, Math.round(10.5 * magiNameplates.u)); font.weight: Font.Bold; font.letterSpacing: 0.8
                }
              }
            }

            // MELCHIOR·1 (outer-right quiet zone, leaving inner-left port open)
            Rectangle {
              x: magiNameplates.cx + 310 * magiNameplates.u - width / 2
              y: magiNameplates.cy + 106 * magiNameplates.u - height / 2
              width: melchCol.implicitWidth + 24 * magiNameplates.u
              height: melchCol.implicitHeight + 12 * magiNameplates.u
              color: "#EB051420"
              border.color: root.melchiorVote === "REJECT" ? "#FF3B1F" : "#4AB3E2"
              border.width: 1
              Column {
                id: melchCol
                anchors.centerIn: parent
                spacing: 2
                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText; text: "MELCHIOR·1"
                  color: "#FFB347"; font.family: root.fontSans; font.pixelSize: Math.max(15, Math.round(23 * magiNameplates.u)); font.weight: Font.Black; font.letterSpacing: 1.5
                }
                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText; text: "CPU " + Math.round(root.cpuPct) + "%  ·  " + root.tempC + "°C"
                  color: "#A8E6FF"; font.family: root.fontSans; font.pixelSize: Math.max(9, Math.round(11 * magiNameplates.u)); font.weight: Font.Bold; font.letterSpacing: 1.0
                }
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
            readonly property color pktCol: root.virusPacketMode ? "#FF2A1F" : "#FFE6A8"
            readonly property color pktEdgeCol: root.virusPacketMode ? "#FF8A80" : "#FFFFFF"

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

            // 3 live MAGI node consensus vote tiles (highlights node receiving active bus packet)
            Row {
              anchors.horizontalCenter: parent.horizontalCenter
              spacing: 6

              Rectangle {
                width: 60; height: 22
                color: root.melchiorVote === "REJECT" ? root.colIreulRed : (root.melchiorVote === "WARN" ? root.colGoldStamp : root.colMagiCyan)
                border.color: root.activeBusLeg === 0 ? "#FFFFFF" : root.colMagiBorder
                border.width: root.activeBusLeg === 0 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "M·01"
                  color: "#000000"; font.family: root.fontSans; font.pixelSize: 10; font.weight: Font.Black; font.letterSpacing: 0.8
                }
              }

              Rectangle {
                width: 60; height: 22
                color: root.balthasarVote === "REJECT" ? root.colIreulRed : (root.balthasarVote === "WARN" ? root.colGoldStamp : root.colMagiCyan)
                border.color: root.activeBusLeg === 1 ? "#FFFFFF" : root.colMagiBorder
                border.width: root.activeBusLeg === 1 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "B·02"
                  color: "#000000"; font.family: root.fontSans; font.pixelSize: 10; font.weight: Font.Black; font.letterSpacing: 0.8
                }
              }

              Rectangle {
                width: 60; height: 22
                color: root.casperVote === "REJECT" ? root.colIreulRed : (root.casperVote === "WARN" ? root.colGoldStamp : root.colMagiCyan)
                border.color: root.activeBusLeg === 2 ? "#FFFFFF" : root.colMagiBorder
                border.width: root.activeBusLeg === 2 ? 2 : 1
                Text {
                  anchors.centerIn: parent; textFormat: Text.PlainText; text: "C·03"
                  color: "#000000"; font.family: root.fontSans; font.pixelSize: 10; font.weight: Font.Black; font.letterSpacing: 0.8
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
                litColor: root.colGreen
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
                litColor: root.colMagiCyan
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
                litColor: root.colAmber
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
                litColor: root.colGreen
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
                  color: root.cpuPct >= 80 ? root.colMagiBorder : root.colGreen
                  font.family: root.fontSans
                  font.pixelSize: 11
                  font.weight: Font.Black
                }
                Text {
                  textFormat: Text.PlainText
                  text: "MEM " + root.memPct.toFixed(0) + "%"
                  color: root.colMagiCyan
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
