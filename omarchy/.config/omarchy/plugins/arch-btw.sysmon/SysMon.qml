import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

// CPU usage, memory use and CPU temperature as one label. Left click opens btop.
//
// One short shell command is read every two seconds: the first line of
// /proc/stat, MemTotal and MemAvailable from /proc/meminfo, and the package
// temperature of the "coretemp" sensor. CPU usage is the change in /proc/stat
// between two readings, so the first reading only shows memory and temperature.
BarWidget {
  id: root
  moduleName: "arch-btw.sysmon"

  readonly property int intervalMs: Number(setting("intervalMs", 2000))

  property real cpuPercent: -1
  property real memPercent: -1
  property real memUsedGb: 0
  property real memTotalGb: 0
  property real tempC: -1
  property real lastTotal: 0
  property real lastIdle: 0

  // Figure space keeps the digits' width, so the label does not jitter as
  // values go from 9% to 10%.
  function pad(n) { return String(Math.round(n)).padStart(2, " ") }

  readonly property string cpuText: cpuPercent >= 0 ? "CPU " + pad(cpuPercent) + "%" : "CPU --%"
  readonly property string memText: memPercent >= 0 ? "RAM " + pad(memPercent) + "%" : "RAM --%"
  readonly property string tempText: tempC >= 0 ? pad(tempC) + "°C" : ""
  readonly property string labelText: [cpuText, memText, tempText].filter(s => s !== "").join("  ")
  readonly property string tipText: "CPU " + (cpuPercent >= 0 ? Math.round(cpuPercent) + "%" : "--")
    + "  |  RAM " + memUsedGb.toFixed(1) + " / " + memTotalGb.toFixed(1) + " GB"
    + (tempC >= 0 ? "  |  " + Math.round(tempC) + "°C" : "")

  function parse(text) {
    var lines = String(text).split("\n")
    for (var i = 0; i < lines.length; i++) {
      var f = lines[i].trim().split(/\s+/)
      if (f[0] === "cpu") {
        // user nice system idle iowait irq softirq steal
        var v = f.slice(1, 9).map(Number)
        var total = v.reduce(function(a, b) { return a + b }, 0)
        var idle = v[3] + v[4]
        if (lastTotal > 0 && total > lastTotal)
          cpuPercent = Math.max(0, Math.min(100, 100 * (1 - (idle - lastIdle) / (total - lastTotal))))
        lastTotal = total
        lastIdle = idle
      } else if (f[0] === "mem") {
        var t = Number(f[1]), a = Number(f[2])
        if (t > 0) {
          memTotalGb = t / 1048576
          memUsedGb = (t - a) / 1048576
          memPercent = 100 * (t - a) / t
        }
      } else if (f[0] === "temp") {
        var m = Number(f[1])
        tempC = m > 0 ? m / 1000 : -1
      }
    }
  }

  Process {
    id: reader
    command: ["sh", "-c",
      "head -n1 /proc/stat; "
      + "awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{print \"mem\", t, a}' /proc/meminfo; "
      + "for h in /sys/class/hwmon/hwmon*; do "
      + "if [ \"$(cat \"$h/name\" 2>/dev/null)\" = coretemp ]; then echo \"temp $(cat \"$h/temp1_input\")\"; break; fi; "
      + "done"]
    stdout: StdioCollector { waitForEnd: true; onStreamFinished: root.parse(text) }
  }

  Timer {
    interval: root.intervalMs
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!reader.running) reader.running = true
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.vertical ? "" : root.labelText
    labelVisible: !root.vertical
    hasVisualContent: true
    fixedHeight: root.vertical ? 3 * Style.bar.iconSlot : -1
    tooltipText: root.tipText
    pressFeedbackButtons: Qt.NoButton

    onPressed: function(b) {
      if (b === Qt.LeftButton && root.bar) root.bar.run("omarchy launch or focus tui btop")
    }

    Column {
      visible: root.vertical
      anchors.fill: parent

      Repeater {
        model: [
          root.cpuPercent >= 0 ? Math.round(root.cpuPercent) + "%" : "--",
          root.memPercent >= 0 ? Math.round(root.memPercent) + "%" : "--",
          root.tempC >= 0 ? Math.round(root.tempC) + "°" : "--"
        ]

        OpticalGlyph {
          required property string modelData
          width: button.width
          height: Style.bar.iconSlot
          text: modelData
          fontFamily: button.fontFamily
          fontSize: button.fontSize * 0.9
          color: button.foreground
        }
      }
    }
  }
}
