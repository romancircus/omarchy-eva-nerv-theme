import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ireul.eva-bar"

  readonly property string homeDir: Quickshell.env("HOME")
  readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (homeDir + "/.local/state")
  readonly property string themeNamePath: stateHome + "/omarchy/current/theme.name"

  // Grim desaturated industrial 1995 CRT palette (zero shadowBlur)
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
  property bool popupOpen: false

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

  // Rolling 2-minute real history buffers (30 samples x 4s)
  property var cpuHist: []
  property var memHist: []
  property int histRev: 0

  readonly property real pressureRatio: Math.max(0.0, Math.min(1.0, (cpuPct * 0.55 + memPct * 0.45) / 100.0))

  // 3-pillar real MAGI votes
  readonly property string balthasarVote: (memPct < 78 && diskPct < 88) ? "AGREE" : ((memPct < 90 && diskPct < 95) ? "WARN" : "REJECT")
  readonly property string casperVote: !netOk ? "REJECT" : ((meshExpected && !meshOk) ? "WARN" : "AGREE")
  readonly property string melchiorVote: (cpuPct < 65 && tempC < 78) ? "AGREE" : ((cpuPct < 88 && tempC < 90) ? "WARN" : "REJECT")

  readonly property real balthasarLoad: Math.max(0.05, Math.min(1.0, memPct * 0.72 / 100.0 + diskPct * 0.28 / 100.0))
  readonly property real melchiorLoad: Math.max(0.05, Math.min(1.0, cpuPct / 100.0))
  readonly property real casperLoad: !netOk ? 1.0 : ((meshExpected && !meshOk) ? 0.72 : Math.max(0.08, Math.min(0.42, pressureRatio * 0.42)))

  readonly property bool emergencyMode: !netOk || (!acOnline && hasBat && battPct <= 20) || cpuPct >= 88 || tempC >= 88 || memPct >= 90 || diskPct >= 95
  readonly property bool hasReject: melchiorVote === "REJECT" || balthasarVote === "REJECT" || casperVote === "REJECT"
  readonly property bool hasWarn: !hasReject && !emergencyMode && (melchiorVote === "WARN" || balthasarVote === "WARN" || casperVote === "WARN")

  readonly property string verdictReason: {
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

  readonly property string priorityGrade: {
    if (hasReject || emergencyMode || load1Num >= 5.0) return "AAA"
    if (hasWarn || load1Num >= 3.5) return "AA"
    if (load1Num >= 2.0) return "A"
    if (load1Num >= 0.8) return "B"
    return "C"
  }

  // Real at-a-glance top bar readouts (compact so 8+ workspaces never overlap centerBegin)
  readonly property string barComputeText: "CPU " + Math.round(cpuPct) + "% RAM " + memPct.toFixed(0) + "%"
  readonly property color barComputeColor: (cpuPct >= 88 || memPct >= 90) ? colMagiBorder : ((cpuPct >= 65 || memPct >= 78) ? colGoldStamp : colInk)

  readonly property string barPowerKanji: (!hasBat || acOnline) ? "外部電源" : (battRemainSec >= 0 ? "活動限界" : "内部電源")
  readonly property string barPowerValue: {
    if (!hasBat) return tempC + "°C"
    if (acOnline) return batStatus === "Charging" ? ("CHG " + battPct + "%") : ("AC " + battPct + "%")
    if (battRemainSec >= 0) {
      var h = Math.floor(battRemainSec / 3600)
      var m = Math.floor((battRemainSec % 3600) / 60)
      var hm = String(h).padStart(2, "0") + ":" + String(m).padStart(2, "0")
      return drawWatts > 0.1
        ? (hm + " · " + drawWatts.toFixed(1) + "W " + battPct + "%")
        : (hm + " · " + battPct + "%")
    }
    return drawWatts > 0.1 ? (drawWatts.toFixed(1) + "W " + battPct + "%") : (battPct + "%")
  }
  readonly property color heroColor: (!acOnline && hasBat) ? colMagiBorder : colAmber

  // Popup 7-segment display: real battery remaining, power draw, AC %, or CPU temp (NO duplicate clock!)
  readonly property string heroDigits: {
    if (!acOnline && hasBat && battRemainSec >= 0) {
      var h = Math.floor(battRemainSec / 3600)
      var m = Math.floor((battRemainSec % 3600) / 60)
      var s = battRemainSec % 60
      return String(Math.min(99, h)).padStart(2, "0") + ":" +
             String(m).padStart(2, "0") + ":" +
             String(s).padStart(2, "0")
    }
    if (drawWatts > 0.1) return drawWatts.toFixed(1) + "W"
    if (hasBat) return "AC " + String(battPct).padStart(3, " ") + "%"
    return String(tempC).padStart(2, "0") + "°C"
  }

  readonly property string footerLineText: {
    var n = wifiSsid !== "" ? ("LINK_SYS " + wifiSsid) : (netOk ? "LINK_SYS WIRED" : "LINK_SYS LOST")
    var m = meshLabel === "TAILSCALE UP" ? "TAILSCALE_SYS ON" : (meshLabel === "TAILSCALE DOWN" ? "TAILSCALE_SYS OFF" : (meshLabel === "VPN UP" ? "VPN_SYS ON" : "MESH_SYS DIRECT"))
    var ex = (!acOnline && hasBat) ? "EX_MODE OFF" : "EX_MODE ON"
    return n + "  ·  " + m + "  ·  " + ex + "  ·  PRIORITY " + priorityGrade + " · " + load1m
  }

  visible: evaActive
  implicitWidth: evaActive ? barPill.implicitWidth : 0
  implicitHeight: evaActive ? barPill.implicitHeight : 0

  function close() { popupOpen = false }

  function parseTelemetry(raw) {
    var lines = String(raw || "").split("\n")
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
    }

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

  function pollStats() {
    if (!evaActive || statsProc.running) return
    statsProc.running = true
  }

  FileView {
    path: root.themeNamePath
    watchChanges: true
    preload: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      var next = String(text() || "").trim().toLowerCase()
      root.themeSlug = next
      if (next !== "eva-nerv") {
        root.popupOpen = false
      } else {
        root.pollStats()
      }
    }
    onLoadFailed: root.themeSlug = ""
  }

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
      "echo \"MESH=$mesh\"; echo \"MESH_OK=$mok\"; echo \"MESH_EXP=$mexp\""
    ]
    stdout: StdioCollector {
      onStreamFinished: root.parseTelemetry(text)
    }
  }

  // Strictly theme-gated 4s poll; 1s countdown tick runs ONLY while popup is open on battery
  Timer { interval: 4000; running: root.evaActive; repeat: true; onTriggered: root.pollStats() }
  Timer {
    interval: 1000
    running: root.evaActive && root.popupOpen && !root.acOnline && root.hasBat && root.battRemainSec > 0
    repeat: true
    onTriggered: { if (root.battRemainSec > 0) root.battRemainSec -= 1 }
  }

  component MatisseCanvas: Canvas {
    property string label: ""
    property color textColor: root.colAmber
    property int fontPx: 18
    property real xScaleVal: 0.72
    property string alignMode: "left"
    onLabelChanged: requestPaint()
    onTextColorChanged: requestPaint()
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

  // Zero-shadowBlur crisp slanted 7-segment display for popup only
  component SlantedSevenSeg: Canvas {
    property string digits: "00:00:00"
    property color litColor: root.colAmber
    property color dimColor: "#180A00"
    onDigitsChanged: requestPaint()
    onLitColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
      var ctx = getContext("2d")
      ctx.clearRect(0, 0, width, height)
      if (width <= 16 || height <= 16) return
      var segMap = {
        "0": [1,1,1,1,1,1,0], "1": [0,1,1,0,0,0,0], "2": [1,1,0,1,1,0,1],
        "3": [1,1,1,1,0,0,1], "4": [0,1,1,0,0,1,1], "5": [1,0,1,1,0,1,1],
        "6": [1,0,1,1,1,1,1], "7": [1,1,1,0,0,0,0], "8": [1,1,1,1,1,1,1],
        "9": [1,1,1,1,0,1,1], "A": [1,1,1,0,1,1,1], "C": [1,0,0,1,1,1,0]
      }
      var hasNonSeg = false
      for (var n = 0; n < digits.length; n++) {
        var c = digits[n]
        if (!segMap[c] && c !== ":" && c !== " ") { hasNonSeg = true; break }
      }
      if (hasNonSeg) {
        ctx.fillStyle = litColor
        ctx.textAlign = "center"
        ctx.textBaseline = "middle"
        ctx.font = "900 " + Math.max(18, Math.round(height * 0.62)) + "px '" + root.fontHud + "', monospace"
        ctx.fillText(digits, width / 2, height / 2 + 1)
        return
      }

      var shear = 0.18, padY = height * 0.10, dh = height - padY * 2
      var shearPad = dh * shear + 6, availW = Math.max(30, width - shearPad - 6)
      var chars = digits.split(""), totalUnits = 0
      for (var i = 0; i < chars.length; i++) totalUnits += (chars[i] === ":" ? 0.30 : (chars[i] === " " ? 0.45 : 1.0))
      var gap = availW * 0.024, unitW = (availW - gap * (chars.length - 1)) / Math.max(1, totalUnits)
      var t = Math.max(3, Math.min(unitW * 0.21, dh * 0.14))

      ctx.save()
      ctx.transform(1, 0, -shear, 1, shearPad, 0)
      function poly(pts, on) {
        ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1])
        for (var k = 1; k < pts.length; k++) ctx.lineTo(pts[k][0], pts[k][1])
        ctx.closePath()
        ctx.fillStyle = on ? litColor : dimColor
        ctx.fill()
      }
      function hSeg(x, y, w, th, on) { var h2 = th / 2; poly([[x+h2,y],[x+w-h2,y],[x+w,y+h2],[x+w-h2,y+th],[x+h2,y+th],[x,y+h2]], on) }
      function vSeg(x, y, h, th, on) { var h2 = th / 2; poly([[x+h2,y],[x+th,y+h2],[x+th,y+h-h2],[x+h2,y+h],[x,y+h-h2],[x,y+h2]], on) }
      var cx = 0
      for (var j = 0; j < chars.length; j++) {
        var ch = chars[j]
        if (ch === " ") { cx += unitW * 0.45 + gap; continue }
        if (ch === ":") {
          var cw = unitW * 0.30
          ctx.fillStyle = litColor
          ctx.fillRect(cx + (cw - t) / 2, padY + dh * 0.26, t, t)
          ctx.fillRect(cx + (cw - t) / 2, padY + dh * 0.62, t, t)
          cx += cw + gap; continue
        }
        var m = segMap[ch] || [0,0,0,0,0,0,0], hh = dh / 2, ins = t * 0.50
        hSeg(cx + ins, padY, unitW - ins * 2, t, m[0] === 1)
        vSeg(cx + unitW - t, padY + ins, hh - ins, t, m[1] === 1)
        vSeg(cx + unitW - t, padY + hh + ins * 0.2, hh - ins * 1.2, t, m[2] === 1)
        hSeg(cx + ins, padY + dh - t, unitW - ins * 2, t, m[3] === 1)
        vSeg(cx, padY + hh + ins * 0.2, hh - ins * 1.2, t, m[4] === 1)
        vSeg(cx, padY + ins, hh - ins, t, m[5] === 1)
        hSeg(cx + ins, padY + hh - t / 2, unitW - ins * 2, t, m[6] === 1)
        cx += unitW + gap
      }
      ctx.restore()
    }
  }

  component MiniLedBar: Canvas {
    property real valueRatio: 0.25
    property color litColor: root.colGreen
    property int segments: 10
    onValueRatioChanged: requestPaint()
    onLitColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
      var ctx = getContext("2d")
      ctx.clearRect(0, 0, width, height)
      var gap = 2, segW = (width - gap * (segments - 1)) / segments
      var litCount = Math.round(Math.max(0, Math.min(1, valueRatio)) * segments)
      for (var i = 0; i < segments; i++) {
        ctx.fillStyle = i < litCount
          ? (i >= segments - 2 ? root.colMagiBorder : (i >= segments - 4 ? root.colAmber : litColor))
          : "#160A00"
        ctx.fillRect(i * (segW + gap), 0, Math.max(1.5, segW), height)
      }
    }
  }

  // Episode 13 Mini MAGI Triad
  component MiniMagi: Canvas {
    property string voteB: "AGREE"
    property string voteC: "AGREE"
    property string voteM: "AGREE"
    property real loadB: 0.35
    property real loadC: 0.15
    property real loadM: 0.25
    onVoteBChanged: requestPaint()
    onVoteCChanged: requestPaint()
    onVoteMChanged: requestPaint()
    onLoadBChanged: requestPaint()
    onLoadCChanged: requestPaint()
    onLoadMChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
      var ctx = getContext("2d")
      ctx.fillStyle = "#000000"
      ctx.fillRect(0, 0, width, height)
      if (width < 80 || height < 60) return
      var cx = width / 2, cy = height / 2 + 2
      var u = Math.min(width / 296, height / 172)
      function px(vx) { return cx + vx * u }
      function py(vy) { return cy + vy * u }

      ctx.strokeStyle = "#FF8C00"; ctx.lineWidth = Math.max(1.5, 2.2 * u)
      ctx.beginPath()
      ctx.moveTo(px(-32), py(-14)); ctx.lineTo(px(-44), py(-3))
      ctx.moveTo(px(32), py(-14)); ctx.lineTo(px(44), py(-3))
      ctx.moveTo(px(-26), py(36)); ctx.lineTo(px(26), py(36))
      ctx.stroke()

      function block(pts, box, seed, title, vote, load, tx, ty) {
        var isRej = vote === "REJECT"
        ctx.save()
        ctx.beginPath(); ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var i = 1; i < pts.length; i++) ctx.lineTo(px(pts[i][0]), py(pts[i][1]))
        ctx.closePath()
        ctx.fillStyle = isRej ? "#C80010" : "#4AB3E2"
        ctx.fill()
        ctx.clip()
        if (!isRej) {
          var bx = px(box[0]), by = py(box[1]), bw = (box[2] - box[0]) * u, bh = (box[3] - box[1]) * u
          var spineX = (seed === 2) ? (bx + bw * 0.56) : ((seed === 3) ? (bx + bw * 0.90) : (bx + bw * 0.08))
          var spineY = by + bh * 0.50
          var rows = Math.max(3, Math.round(3 + load * 7))
          var sh = Math.max(2, bh * 0.08)
          ctx.fillStyle = "#C80010"
          ctx.fillRect(spineX - bw * 0.04, spineY - rows * sh * 0.45, bw * 0.09, rows * sh * 0.9)
          for (var k = 0; k < rows; k++) {
            var h1 = Math.sin(seed * 13.1 + k * 78.2) * 4375.5; h1 -= Math.floor(h1)
            var rw = bw * (0.12 + load * 0.40) * (0.5 + h1 * 0.65)
            var ry = spineY + (k - rows * 0.45) * sh * 0.85
            var rx = (seed === 1) ? spineX : (spineX - rw + bw * 0.05)
            ctx.fillRect(rx, ry, rw, sh * 0.85)
          }
          ctx.fillStyle = "#000000"
          ctx.fillRect(spineX - bw * 0.14, spineY - sh * 0.3, bw * 0.12, sh * 0.55)
        }
        ctx.restore()
        ctx.beginPath(); ctx.moveTo(px(pts[0][0]), py(pts[0][1]))
        for (var j = 1; j < pts.length; j++) ctx.lineTo(px(pts[j][0]), py(pts[j][1]))
        ctx.closePath()
        ctx.strokeStyle = "#FF3B1F"; ctx.lineWidth = 1.4; ctx.stroke()

        ctx.save()
        ctx.translate(px(tx), py(ty))
        ctx.scale(0.68, 1.0)
        ctx.fillStyle = "#000000"; ctx.textAlign = "center"; ctx.textBaseline = "middle"
        ctx.font = "900 " + Math.max(9, Math.round(11 * u)) + "px '" + root.fontMonolith + "', sans-serif"
        ctx.fillText(title, 0, 0)
        ctx.restore()
      }

      block([[-48,-80],[48,-80],[48,-24],[20,-2],[-20,-2],[-48,-24]], [-48,-80,48,-2], 2, "BALTHASAR·2", voteB, loadB, 0, -42)
      block([[-134,-20],[-60,-20],[-26,18],[-26,80],[-134,80]], [-134,-20,-26,80], 3, "CASPER·3", voteC, loadC, -80, 38)
      block([[134,-20],[60,-20],[26,18],[26,80],[134,80]], [26,-20,134,80], 1, "MELCHIOR·1", voteM, loadM, 80, 38)

      ctx.save()
      ctx.translate(cx, py(16))
      ctx.scale(0.74, 1.0)
      ctx.fillStyle = "#FF8C00"; ctx.textAlign = "center"; ctx.textBaseline = "middle"
      ctx.font = "900 " + Math.max(10, Math.round(13 * u)) + "px '" + root.fontMatisse + "', serif"
      ctx.fillText("MAGI", 0, 0)
      ctx.restore()
    }
  }

  // Real rolling 2-minute CPU + Memory history graph (zero animation timer)
  component MiniHistoryGraph: Canvas {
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
      if (width < 60 || height < 40) return

      var plotX = 24, plotR = width - 5, plotW = plotR - plotX
      var plotT = 6, plotB = height - 6, plotH = plotB - plotT
      ctx.font = "700 " + root.typeArtifact + "px '" + root.fontHud + "', monospace"; ctx.textAlign = "right"; ctx.textBaseline = "middle"
      var lbls = ["100", "50", "0"]
      for (var i = 0; i < 3; i++) {
        var gy = plotT + (plotH * i) / 2
        ctx.strokeStyle = i === 1 ? "#4D2200" : "#2D1400"
        ctx.lineWidth = 1
        ctx.beginPath(); ctx.moveTo(plotX, gy); ctx.lineTo(plotR, gy); ctx.stroke()
        ctx.fillStyle = "#9E5400"; ctx.fillText(lbls[i], plotX - 3, gy)
      }
      ctx.strokeStyle = "#201000"
      for (var gi = 1; gi < 4; gi++) {
        var gx = plotX + (plotW * gi) / 4
        ctx.beginPath(); ctx.moveTo(gx, plotT); ctx.lineTo(gx, plotB); ctx.stroke()
      }

      var maxPts = 30
      function drawSeries(arr, color, fillAlpha) {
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
          for (var k = 0; k < n; k++) {
            pts.push({
              x: plotX + (startIdx + k) * stepX,
              y: plotB - (Math.max(0, Math.min(100, arr[k])) / 100.0) * plotH
            })
          }
        }
        ctx.beginPath()
        ctx.moveTo(pts[0].x, plotB)
        for (var f = 0; f < pts.length; f++) ctx.lineTo(pts[f].x, pts[f].y)
        ctx.lineTo(pts[pts.length - 1].x, plotB)
        ctx.closePath()
        ctx.save(); ctx.fillStyle = color; ctx.globalAlpha = fillAlpha; ctx.fill(); ctx.restore()

        ctx.beginPath()
        ctx.moveTo(pts[0].x, pts[0].y)
        for (var p = 1; p < pts.length; p++) ctx.lineTo(pts[p].x, pts[p].y)
        ctx.strokeStyle = color; ctx.lineWidth = 1.6; ctx.stroke()

        var last = pts[pts.length - 1]
        ctx.fillStyle = color
        ctx.fillRect(last.x - 2, last.y - 2, 4, 4)
      }

      drawSeries(memSeries, "#4AB3E2", 0.08)
      drawSeries(cpuSeries, currentCpu >= 80 ? "#FF2A1F" : "#33FF55", 0.14)
    }
  }

  // Sharp 0px NERV / IREUL Top Bar Pill (100% real telemetry, zero duplicate clock)
  Rectangle {
    id: barPill
    color: root.colVoid
    border.color: (root.hasReject || root.emergencyMode) ? root.colMagiBorder : root.colAmber
    border.width: 1
    radius: 0
    implicitWidth: pillRow.implicitWidth + 12
    implicitHeight: 22
    anchors.verticalCenter: parent.verticalCenter

    RowLayout {
      id: pillRow
      anchors.centerIn: parent
      spacing: 5

      Rectangle {
        Layout.preferredWidth: 4
        Layout.preferredHeight: 13
        color: (root.hasReject || root.emergencyMode) ? root.colMagiBorder : root.colAmber
      }

      Text {
        Layout.alignment: Qt.AlignVCenter
        textFormat: Text.PlainText
        text: "IREUL"
        color: root.colAmber
        font.family: root.fontHud
        font.pixelSize: root.typeHud
        font.weight: Font.ExtraBold
        font.letterSpacing: root.trackHeader
      }

      Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 11; Layout.alignment: Qt.AlignVCenter; color: root.colAmberDim }

      Text {
        Layout.alignment: Qt.AlignVCenter
        textFormat: Text.PlainText
        text: root.barComputeText
        color: root.barComputeColor
        font.family: root.fontHud
        font.pixelSize: root.typeHud
        font.weight: Font.Bold
        font.letterSpacing: root.trackBody
      }

      Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 11; Layout.alignment: Qt.AlignVCenter; color: root.colAmberDim }

      RowLayout {
        Layout.alignment: Qt.AlignVCenter
        spacing: 4
        MatisseCanvas {
          Layout.preferredWidth: 42
          Layout.preferredHeight: 16
          Layout.alignment: Qt.AlignVCenter
          label: root.barPowerKanji
          textColor: root.heroColor
          fontPx: 13
          xScaleVal: 0.76
          alignMode: "left"
        }
        Text {
          Layout.alignment: Qt.AlignVCenter
          textFormat: Text.PlainText
          text: root.barPowerValue
          color: root.heroColor
          font.family: root.fontHud
          font.pixelSize: root.typeHud
          font.weight: Font.Bold
          font.letterSpacing: root.trackBody
        }
      }
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: {
        root.pollStats()
        root.popupOpen = !root.popupOpen
      }
    }
  }

  // Episode 13 Popup Control Deck (Zero Noise)
  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen && root.evaActive
    contentWidth: popup.fittedContentWidth(Style.space(520))
    contentHeight: popup.fittedContentHeight(deckCol.implicitHeight)

    ColumnLayout {
      id: deckCol
      width: parent.width
      spacing: 8

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: root.colTealRule }
        RowLayout {
          Layout.fillWidth: true
          MatisseCanvas {
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            label: "特務機関NERV  決議"
            textColor: root.colAmber
            fontPx: root.typePrimary
            xScaleVal: 0.76
            alignMode: "left"
          }
          Rectangle {
            color: "#000000"
            border.color: root.verdictReasonColor
            border.width: 1
            implicitWidth: reasonLbl.implicitWidth + 12
            implicitHeight: 20
            Text {
              id: reasonLbl
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: root.verdictReason
              color: root.verdictReasonColor
              font.family: root.fontHud
              font.pixelSize: root.typeHud
              font.weight: Font.ExtraBold
              font.letterSpacing: root.trackHeader
            }
          }
        }
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: root.colTealRule }
      }

      RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: 68
        spacing: 8
        Rectangle {
          Layout.fillWidth: true; Layout.fillHeight: true
          color: "#000000"; border.color: root.heroColor; border.width: 1
          SlantedSevenSeg {
            anchors.fill: parent; anchors.margins: 6
            digits: root.heroDigits; litColor: root.heroColor
          }
        }
        ColumnLayout {
          Layout.preferredWidth: 118; Layout.fillHeight: true; spacing: 4
          Rectangle {
            Layout.fillWidth: true; Layout.fillHeight: true
            color: !root.acOnline && root.hasBat ? root.colIreulRed : "#070300"
            border.color: !root.acOnline && root.hasBat ? root.colMagiBorder : root.colAmberDim; border.width: 1
            Text {
              anchors.centerIn: parent; textFormat: Text.PlainText; text: "INTERNAL"
              color: !root.acOnline && root.hasBat ? "#000000" : "#5C2D00"
              font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
            }
          }
          Rectangle {
            Layout.fillWidth: true; Layout.fillHeight: true
            color: root.acOnline ? root.colAmber : "#070300"
            border.color: root.acOnline ? "#FFD080" : root.colAmberDim; border.width: 1
            Text {
              anchors.centerIn: parent; textFormat: Text.PlainText; text: "EXTERNAL"
              color: root.acOnline ? "#000000" : "#5C2D00"
              font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader
            }
          }
        }
      }

      RowLayout {
        Layout.fillWidth: true; Layout.preferredHeight: 168; spacing: 8
        Rectangle {
          Layout.fillWidth: true; Layout.fillHeight: true
          color: "#000000"; border.color: root.colAmber; border.width: 1
          MiniMagi {
            anchors.fill: parent; anchors.margins: 4
            voteB: root.balthasarVote; voteC: root.casperVote; voteM: root.melchiorVote
            loadB: root.balthasarLoad; loadC: root.casperLoad; loadM: root.melchiorLoad
          }
        }
        Rectangle {
          Layout.preferredWidth: 196; Layout.fillHeight: true
          color: "#000000"; border.color: root.colAmber; border.width: 1
          ColumnLayout {
            anchors.fill: parent; anchors.margins: 6; spacing: 4
            RowLayout {
              Layout.fillWidth: true
              Text { textFormat: Text.PlainText; text: "2M HISTORY"; color: root.colAmber; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.ExtraBold; font.letterSpacing: root.trackHeader; Layout.fillWidth: true }
              Text { textFormat: Text.PlainText; text: "CPU " + Math.round(root.cpuPct) + "%"; color: root.cpuPct >= 80 ? root.colMagiBorder : root.colAmber; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.Bold; font.letterSpacing: root.trackBody }
              Text { textFormat: Text.PlainText; text: "MEM " + root.memPct.toFixed(0) + "%"; color: root.colMagiCyan; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.Bold; font.letterSpacing: root.trackBody }
            }
            MiniHistoryGraph {
              Layout.fillWidth: true; Layout.fillHeight: true
              cpuSeries: root.cpuHist; memSeries: root.memHist; rev: root.histRev; currentCpu: root.cpuPct
            }
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true; Layout.preferredHeight: 38
        color: "#000000"; border.color: root.colAmberDim; border.width: 1
        RowLayout {
          anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 10
          ColumnLayout {
            Layout.fillWidth: true; spacing: 2
            Text { textFormat: Text.PlainText; text: "CPU " + Math.round(root.cpuPct) + "%"; color: root.colInk; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.Bold; font.letterSpacing: root.trackBody }
            MiniLedBar { Layout.fillWidth: true; Layout.preferredHeight: 8; valueRatio: root.cpuPct / 100.0; litColor: "#D46B00" }
          }
          ColumnLayout {
            Layout.fillWidth: true; spacing: 2
            Text { textFormat: Text.PlainText; text: "MEM " + root.memPct.toFixed(0) + "%"; color: root.colInk; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.Bold; font.letterSpacing: root.trackBody }
            MiniLedBar { Layout.fillWidth: true; Layout.preferredHeight: 8; valueRatio: root.memPct / 100.0; litColor: "#D46B00" }
          }
          ColumnLayout {
            Layout.fillWidth: true; spacing: 2
            Text { textFormat: Text.PlainText; text: "TEMP " + root.tempC + "°C"; color: root.colInk; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.Bold; font.letterSpacing: root.trackBody }
            MiniLedBar { Layout.fillWidth: true; Layout.preferredHeight: 8; valueRatio: Math.max(0, Math.min(1, (root.tempC - 20) / 80.0)); litColor: "#D46B00" }
          }
          ColumnLayout {
            Layout.fillWidth: true; spacing: 2
            Text { textFormat: Text.PlainText; text: "DISK " + root.diskPct + "%"; color: root.colInk; font.family: root.fontHud; font.pixelSize: root.typeHud; font.weight: Font.Bold; font.letterSpacing: root.trackBody }
            MiniLedBar { Layout.fillWidth: true; Layout.preferredHeight: 8; valueRatio: root.diskPct / 100.0; litColor: "#D46B00" }
          }
        }
      }

      Text {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        text: root.footerLineText
        color: root.colAmberText
        font.family: root.fontHud
        font.pixelSize: root.typeArtifact
        font.weight: Font.Bold
        font.letterSpacing: root.trackBody
        horizontalAlignment: Text.AlignHCenter
      }
    }
  }
}
