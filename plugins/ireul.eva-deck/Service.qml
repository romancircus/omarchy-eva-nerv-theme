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

  // Living MAGI circuit & fast Ireul virus mutation state (zero shadowBlur)
  property int virusTick: 0
  property int activeBusLeg: 0
  property int busCycleCount: 0
  property real legProgress: 0.0
  property bool legFlashing: false
  readonly property bool virusPacketMode: (hasReject || hasWarn || emergencyMode || (busCycleCount % 2 === 1))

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

  Timer {
    interval: 900
    running: root.evaActive
    repeat: true
    onTriggered: root.virusTick = (root.virusTick + 1) % 10000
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
    PauseAnimation { duration: 120 }

    // Leg 1: MELCHIOR·1 -> BALTHASAR·2
    PropertyAction { target: root; property: "activeBusLeg"; value: 1 }
    PropertyAction { target: root; property: "legFlashing"; value: false }
    NumberAnimation { target: root; property: "legProgress"; from: 0.0; to: 1.0; duration: 720; easing.type: Easing.InOutSine }
    PropertyAction { target: root; property: "legFlashing"; value: true }
    PauseAnimation { duration: 120 }

    // Leg 2: BALTHASAR·2 -> CASPER·3
    PropertyAction { target: root; property: "activeBusLeg"; value: 2 }
    PropertyAction { target: root; property: "legFlashing"; value: false }
    NumberAnimation { target: root; property: "legProgress"; from: 0.0; to: 1.0; duration: 720; easing.type: Easing.InOutSine }
    PropertyAction { target: root; property: "legFlashing"; value: true }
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

  // Monumental Episode 13 "IREUL" MAGI Stage (ZERO shadowBlur; creeping virus updates every 2s)
  component IreulMagiCanvas: Canvas {
    property string voteB: "AGREE"
    property string voteC: "AGREE"
    property string voteM: "AGREE"
    property real loadB: 0.35
    property real loadC: 0.15
    property real loadM: 0.25
    property string metaB: ""
    property string metaC: ""
    property string metaM: ""
    property int virusTick: 0
    property int focusNode: 0

    onVoteBChanged: requestPaint()
    onVoteCChanged: requestPaint()
    onVoteMChanged: requestPaint()
    onLoadBChanged: requestPaint()
    onLoadCChanged: requestPaint()
    onLoadMChanged: requestPaint()
    onMetaBChanged: requestPaint()
    onMetaCChanged: requestPaint()
    onMetaMChanged: requestPaint()
    onVirusTickChanged: requestPaint()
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

      // Episode 13 amber bus bars (zero shadowBlur: layered stroke)
      function drawBus(x1, y1, x2, y2) {
        ctx.strokeStyle = "rgba(255, 140, 0, 0.28)"
        ctx.lineWidth = Math.max(6, 12 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
        ctx.strokeStyle = "#FF8C00"
        ctx.lineWidth = Math.max(3, 5.5 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
        ctx.strokeStyle = "#FFD48A"
        ctx.lineWidth = Math.max(1, 1.5 * u)
        ctx.beginPath(); ctx.moveTo(px(x1), py(y1)); ctx.lineTo(px(x2), py(y2)); ctx.stroke()
      }
      drawBus(-118, -46, -158, -12)
      drawBus(118, -46, 158, -12)
      drawBus(-92, 118, 92, 118)

      // Connected, branching & actively creeping Episode 13 Ireul viral colony
      function drawIreulBlocks(seed, box, load, isReject, tick, isFocused) {
        var bx = px(box[0]), by = py(box[1])
        var bw = (box[2] - box[0]) * u
        var bh = (box[3] - box[1]) * u

        // Crisp internal dark-blue logic circuit grid
        ctx.strokeStyle = isReject ? "rgba(70, 0, 0, 0.50)" : "rgba(18, 70, 108, 0.48)"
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
          var shiftR = (tick % 3) * 0.015
          ctx.fillStyle = "#000000"
          ctx.fillRect(bx + bw * (0.14 + shiftR), by + bh * 0.16, bw * 0.18, bh * 0.035)
          ctx.fillRect(bx + bw * 0.22, by + bh * 0.19, bw * 0.08, bh * 0.045)
          ctx.fillRect(bx + bw * (0.62 - shiftR), by + bh * 0.72, bw * 0.20, bh * 0.04)
          return
        }

        function hsh(a, b) {
          var v = Math.sin(seed * 19.37 + a * 78.233 + b * 41.119) * 43758.5453
          return v - Math.floor(v)
        }

        // Roaming breach spine moves smoothly across each monolith's logic grid
        var spineX = (seed === 2)
          ? (bx + bw * (0.50 + 0.22 * Math.sin(tick * 0.42 + 0.5)))
          : ((seed === 3)
            ? (bx + bw * (0.54 + 0.28 * Math.cos(tick * 0.37 + 1.4)))
            : (bx + bw * (0.46 + 0.28 * Math.sin(tick * 0.39 + 2.1))))
        var spineY = (seed === 2)
          ? (by + bh * (0.44 + 0.20 * Math.cos(tick * 0.31)))
          : ((seed === 3)
            ? (by + bh * (0.54 + 0.22 * Math.sin(tick * 0.29 + 0.8)))
            : (by + bh * (0.54 + 0.22 * Math.cos(tick * 0.33 + 1.1))))

        var rows = Math.max(5, Math.min(20, Math.round(5 + load * 15)))
        var stepH = Math.max(4, bh * (0.026 + load * 0.012))
        var probeTips = []

        for (var pass = 0; pass < 2; pass++) {
          ctx.fillStyle = pass === 0 ? "#000000" : "#C80010"
          var pad = pass === 0 ? 1.5 : 0

          var trunkW = bw * (0.035 + load * 0.055)
          var trunkTop = spineY - (rows * 0.45) * stepH
          var trunkH = rows * stepH * 0.92
          ctx.fillRect(spineX - trunkW * 0.4 - pad, trunkTop - pad, trunkW + pad * 2, trunkH + pad * 2)

          for (var i = 0; i < rows; i++) {
            var rOff = (i - rows * 0.48) * stepH * 0.88
            var ry = spineY + rOff
            var env = 1.0 - Math.min(1.0, Math.abs((i - rows * 0.45) / (rows * 0.58)))
            // Living organic breathing + focus surge when the bus packet hits this node
            var creep = 0.84 + 0.30 * Math.sin(tick * 0.78 + i * 1.3 + seed * 2.1) + (isFocused ? 0.10 : 0.0)
            var reach = (0.08 + load * 0.52) * (0.35 + env * 0.85) * (0.55 + hsh(i, 1) * 0.70) * creep
            var rw = bw * Math.min(0.84, reach)
            var rh = stepH * (0.72 + hsh(i, 2) * 0.78)
            var dirLeft = hsh(i + (tick % 3), 3) < 0.55

            var rx = dirLeft ? (spineX - rw + trunkW * 0.5) : (spineX - trunkW * 0.25)
            ctx.fillRect(rx - pad, ry - pad, rw + pad * 2, rh + pad * 2)

            if (hsh(i, 4) > 0.32 && (load > 0.10 || isFocused)) {
              var pulseStep = 0.65 + 0.75 * Math.abs(Math.sin(tick * 0.95 + i * 1.7 + seed))
              var pw = bw * (0.06 + load * 0.22) * (0.45 + hsh(i, 5) * 0.65) * pulseStep
              var ph = Math.max(2.2, stepH * 0.28)
              var pxTip = dirLeft ? (rx - pw + 2) : (rx + rw - 2)
              ctx.fillRect(pxTip - pad, ry + rh * 0.3 - pad, pw + pad * 2, ph + pad * 2)

              if (pass === 1 && ((i + tick + seed) % 4 === 0)) {
                var tipX = dirLeft ? pxTip : (pxTip + pw - 3)
                probeTips.push({ x: tipX, y: ry + rh * 0.3, w: Math.max(3, 5 * u), h: ph })
              }
            }
          }
        }

        // Jumping grid-snapped satellite corruption clusters (2 per brain, hop every 2 ticks)
        var cellW = bw / 5.0
        var cellH = bh / 6.0
        for (var s = 0; s < 2; s++) {
          var phase = Math.floor((tick + s * 3 + seed) / 2)
          var col = Math.floor(hsh(phase, 21 + s) * 4)
          var row = Math.floor(hsh(phase, 31 + s) * 5)
          var sx0 = bx + col * cellW + cellW * (0.12 + hsh(phase, 41 + s) * 0.28)
          var sy0 = by + row * cellH + cellH * (0.14 + hsh(phase, 51 + s) * 0.24)
          var sw0 = Math.max(10, cellW * (0.34 + hsh(phase, 61 + s) * 0.30))
          var sh0 = Math.max(5, cellH * (0.16 + hsh(phase, 71 + s) * 0.14))
          var sw1 = sw0 * (0.45 + hsh(phase, 81 + s) * 0.45)
          var sx1 = sx0 + (s === 0 ? sw0 * 0.28 : -sw1 * 0.22)
          var sy1 = sy0 + sh0 - 1
          // Crisp black outer contour
          ctx.fillStyle = "#000000"
          ctx.fillRect(sx0 - 1.5, sy0 - 1.5, sw0 + 3, sh0 + 3)
          ctx.fillRect(sx1 - 1.5, sy1 - 1.5, sw1 + 3, sh0 * 0.78 + 3)
          // Crimson cluster fill
          ctx.fillStyle = "#C80010"
          ctx.fillRect(sx0, sy0, sw0, sh0)
          ctx.fillRect(sx1, sy1, sw1, sh0 * 0.78)
          // Tiny carved fault void + bright active leading pixel
          ctx.fillStyle = "#000000"
          ctx.fillRect(sx0 + sw0 * 0.24, sy0 + sh0 * 0.28, Math.max(3, sw0 * 0.22), Math.max(2, sh0 * 0.38))
          ctx.fillStyle = isFocused ? "#FF6B47" : "#FF3B1F"
          ctx.fillRect(sx1 + sw1 - Math.max(4, 6 * u), sy1 + 1, Math.max(4, 6 * u), Math.max(2, sh0 * 0.5))
        }

        // Crisp bright-red leading infection pixels along advancing probe tips
        ctx.fillStyle = isFocused ? "#FF6B47" : "#FF3B1F"
        for (var t = 0; t < probeTips.length; t++) {
          var tp = probeTips[t]
          ctx.fillRect(tp.x, tp.y, tp.w, tp.h)
        }

        // Carved angular pure-black viral core faults shifting subtly every tick
        var cuts = Math.max(2, Math.round(load * 9))
        for (var c = 0; c < cuts; c++) {
          var ci = (Math.floor(hsh(c, 7) * rows) + (c % 2 === 0 ? (tick % 2) : 0)) % rows
          var cyC = spineY + (ci - rows * 0.48) * stepH * 0.88
          var cwC = bw * (0.04 + hsh(c, 8) * 0.14)
          var chC = Math.max(2.5, stepH * (0.32 + hsh(c, 9) * 0.42))
          var driftC = ((tick + c) % 3 - 1) * bw * 0.014
          var cxOff = (seed === 3) ? (-cwC * 0.9 - bw * hsh(c, 10) * load * 0.25 + driftC)
                    : ((seed === 1) ? (bw * hsh(c, 10) * load * 0.22 + driftC)
                                    : (-cwC * 0.85 + (hsh(c, 10) - 0.55) * bw * load * 0.38 + driftC))
          ctx.fillStyle = (c % 3 === 1) ? "#4AB3E2" : "#000000"
          ctx.fillRect(spineX + cxOff, cyC, cwC, chC)
        }
      }

      function drawMonolith(pts, box, seed, title, vote, load, meta, tx, ty, isFocused) {
        var isReject = vote === "REJECT"
        var baseFill = isReject ? "#C80010" : "#4AB3E2"

        ctx.save()
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var i = 1; i < pts.length; i++) ctx.lineTo(px(pts[i][0]), py(pts[i][1]))
        ctx.closePath()
        ctx.fillStyle = baseFill
        ctx.fill()
        ctx.clip()

        drawIreulBlocks(seed, box, load, isReject, virusTick, isFocused)
        ctx.restore()

        // Glowing red-orange monolith outline (pulses brighter on active focus node)
        ctx.beginPath()
        ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var j = 1; j < pts.length; j++) ctx.lineTo(px(pts[j][0]), py(pts[j][1]))
        ctx.closePath()
        ctx.strokeStyle = isFocused ? "rgba(255, 107, 71, 0.50)" : "rgba(255, 59, 31, 0.32)"
        ctx.lineWidth = Math.max(4, (isFocused ? 7.5 : 6) * u)
        ctx.stroke()
        ctx.strokeStyle = isFocused ? "#FF6B47" : "#FF3B1F"
        ctx.lineWidth = Math.max(1.5, (isFocused ? 2.8 : 2.2) * u)
        ctx.stroke()

        // Crisp readable knocked-out black monolith label with subtle protective halo
        var cxT = px(tx), cyT = py(ty)
        ctx.textAlign = "center"
        ctx.textBaseline = "middle"

        var titlePx = Math.max(18, Math.round(30 * u))
        ctx.font = "900 " + titlePx + "px 'Liberation Sans', sans-serif"
        ctx.strokeStyle = isReject ? "rgba(200, 0, 16, 0.72)" : "rgba(74, 179, 226, 0.72)"
        ctx.lineWidth = Math.max(2, 3 * u)
        ctx.strokeText(title, cxT, cyT)
        ctx.fillStyle = "#000000"
        ctx.fillText(title, cxT, cyT)

        // Subtle monolith-colored backing pill behind meta sub-label for legibility over viral colonies
        var metaPx = Math.max(10, Math.round(12.5 * u))
        ctx.font = "700 " + metaPx + "px 'Liberation Sans', sans-serif"
        var metaW = ctx.measureText(meta).width
        var pillW = metaW + 14 * u
        var pillH = metaPx + 8 * u
        var metaY = cyT + 30 * u
        ctx.fillStyle = isReject ? "rgba(200, 0, 16, 0.88)" : "rgba(74, 179, 226, 0.88)"
        ctx.fillRect(cxT - pillW / 2, metaY - pillH / 2, pillW, pillH)
        ctx.fillStyle = "rgba(0, 0, 0, 0.92)"
        ctx.fillText(meta, cxT, metaY + 0.5)
      }

      // Top-Center: BALTHASAR·2 (Memory & Disk) — focusNode 1
      drawMonolith(
        [[-162, -285], [162, -285], [162, -82], [68, -4], [-68, -4], [-162, -82]],
        [-162, -285, 162, -4], 2,
        "BALTHASAR·2", voteB, loadB, metaB,
        0, -148, focusNode === 1
      )

      // Bottom-Left: CASPER·3 (Internet & Tailscale Mesh) — focusNode 2
      drawMonolith(
        [[-440, -68], [-200, -68], [-92, 54], [-92, 268], [-440, 268]],
        [-440, -68, -92, 268], 3,
        "CASPER·3", voteC, loadC, metaC,
        -266, 118, focusNode === 2
      )

      // Bottom-Right: MELCHIOR·1 (CPU & Thermals) — focusNode 0
      drawMonolith(
        [[440, -68], [200, -68], [92, 54], [92, 268], [440, 268]],
        [92, -68, 440, 268], 1,
        "MELCHIOR·1", voteM, loadM, metaM,
        266, 118, focusNode === 0
      )

      // Floating glowing amber MAGI label in the central black triangle
      ctx.textAlign = "center"
      ctx.textBaseline = "middle"
      ctx.fillStyle = "#FF8C00"
      ctx.font = "900 " + Math.max(22, Math.round(38 * u)) + "px 'Noto Serif CJK JP', serif"
      ctx.fillText("MAGI", cx, py(52))

      // Subtle fine CRT scanlines across the whole MAGI stage
      ctx.fillStyle = "rgba(0, 0, 0, 0.14)"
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

          IreulMagiCanvas {
            id: magiCanvas
            anchors.fill: parent
            voteB: root.balthasarVote
            voteC: root.casperVote
            voteM: root.melchiorVote
            loadB: root.balthasarLoad
            loadC: root.casperLoad
            loadM: root.melchiorLoad
            metaB: "MEM " + root.memPct.toFixed(0) + "%  DSK " + root.diskPct + "%"
            metaC: root.casperMetaText
            metaM: "CPU " + Math.round(root.cpuPct) + "%  " + root.tempC + "°C"
            virusTick: root.virusTick
            focusNode: root.activeBusLeg
          }

          // GPU-composited fast micro crimson corruption flicker + CRT distortion tear bars
          Item {
            id: microCorruptionOverlay
            anchors.fill: parent
            readonly property real u: Math.min(width / 1180, height / 620)
            readonly property real cx: width / 2
            readonly property real cy: height / 2 + 6
            readonly property var glitchSlots: [
              // BALTHASAR·2 (6 safe interior slots)
              { vx: -115, vy: -248 }, { vx: 75, vy: -235 }, { vx: -118, vy: -175 },
              { vx: 112, vy: -170 }, { vx: -85, vy: -95 }, { vx: 65, vy: -102 },
              // CASPER·3 (7 safe interior slots)
              { vx: -395, vy: -28 }, { vx: -245, vy: -25 }, { vx: -375, vy: 50 },
              { vx: -205, vy: 45 }, { vx: -385, vy: 190 }, { vx: -275, vy: 222 }, { vx: -165, vy: 205 },
              // MELCHIOR·1 (7 safe interior slots)
              { vx: 235, vy: -22 }, { vx: 375, vy: -28 }, { vx: 195, vy: 48 },
              { vx: 380, vy: 42 }, { vx: 162, vy: 202 }, { vx: 280, vy: 224 }, { vx: 372, vy: 188 }
            ]

            Repeater {
              model: microCorruptionOverlay.glitchSlots.length
              Rectangle {
                id: glitchRect
                required property int index
                readonly property var slot: microCorruptionOverlay.glitchSlots[index]
                readonly property real jx: (Math.sin(root.virusTick * 2.3 + index * 3.7) * 0.5) * 42
                readonly property real jy: (Math.cos(root.virusTick * 1.8 + index * 2.9) * 0.5) * 26
                width: Math.max(8, (10 + (index % 4) * 8) * microCorruptionOverlay.u)
                height: Math.max(3, (3 + (index % 3) * 3) * microCorruptionOverlay.u)
                x: microCorruptionOverlay.cx + (slot.vx + jx) * microCorruptionOverlay.u - width / 2
                y: microCorruptionOverlay.cy + (slot.vy + jy) * microCorruptionOverlay.u - height / 2
                color: (index % 4 === 0) ? "#FF2A1F" : ((index % 4 === 1) ? "#C80010" : ((index % 4 === 2) ? "#FF6B47" : "#000000"))
                border.color: "#000000"
                border.width: 1
                opacity: 0.0

                SequentialAnimation on opacity {
                  running: root.evaActive
                  loops: Animation.Infinite
                  PauseAnimation { duration: 160 + ((glitchRect.index * 197) % 520) }
                  NumberAnimation { to: 0.95; duration: 28 }
                  NumberAnimation { to: 0.15; duration: 35 }
                  NumberAnimation { to: 0.98; duration: 55 }
                  NumberAnimation { to: 0.0; duration: 30 }
                }
              }
            }

            // 3 razor-thin horizontal CRT distortion tear bars (1 per monolith)
            Repeater {
              model: [
                { bx: 0, by0: -255, spanY: 165, baseW: 96, col: "#FF3B1F" },
                { bx: -270, by0: -25, spanY: 225, baseW: 118, col: "#4AB3E2" },
                { bx: 270, by0: -25, spanY: 225, baseW: 118, col: "#000000" }
              ]
              Rectangle {
                id: tearBar
                required property int index
                required property var modelData
                readonly property real dy: ((Math.sin(root.virusTick * 3.1 + index * 2.4) * 0.5 + 0.5) * modelData.spanY)
                readonly property real dx: (Math.cos(root.virusTick * 2.7 + index * 1.9) * 32)
                width: Math.max(40, modelData.baseW * microCorruptionOverlay.u)
                height: Math.max(2, (2 + (index % 2) * 2) * microCorruptionOverlay.u)
                x: microCorruptionOverlay.cx + (modelData.bx + dx) * microCorruptionOverlay.u - width / 2
                y: microCorruptionOverlay.cy + (modelData.by0 + dy) * microCorruptionOverlay.u - height / 2
                color: (root.virusTick + index) % 3 === 0 ? "#FF2A1F" : modelData.col
                opacity: 0.0

                SequentialAnimation on opacity {
                  running: root.evaActive
                  loops: Animation.Infinite
                  PauseAnimation { duration: 1100 + tearBar.index * 430 }
                  NumberAnimation { to: 0.90; duration: 22 }
                  NumberAnimation { to: 0.0; duration: 48 }
                  PauseAnimation { duration: 90 }
                  NumberAnimation { to: 0.72; duration: 18 }
                  NumberAnimation { to: 0.0; duration: 42 }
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

            // Compact live ERR_LOG feed (failed systemd units + recent journal err entries)
            Column {
              width: parent.width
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
                  text: "ERR_LOG · 60M"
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
                text: "0 FAULTS · LOG CLEAN"
                color: root.colTealRule
                font.family: root.fontSans
                font.pixelSize: 10
                font.weight: Font.Bold
                font.letterSpacing: 0.8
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
                  font.pixelSize: 10
                  font.weight: Font.Bold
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
