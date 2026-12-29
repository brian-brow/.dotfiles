import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Starts and stops a screen recording. Invisible until hovered, except while
// recording.
BarWidget {
  id: root
  moduleName: "brian.screenrecord"

  property bool recording: false
  property bool hovered: false

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // Faded rather than hidden, so it keeps its place and can still be hovered.
  opacity: recording || hovered ? 1 : 0
  Behavior on opacity {
    NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic }
  }

  // WidgetButton calls this on its revealHost as the pointer enters and leaves.
  function setIndicatorItemHovered(isHovered, item) {
    hovered = isHovered
    if (isHovered) status.running = true
  }

  Component.onCompleted: status.running = true

  // Exits 0 while a recording is running.
  Process {
    id: status
    command: ["systemctl", "--user", "is-active", "--quiet", "screenrecord.service"]
    onExited: exitCode => root.recording = exitCode === 0
  }

  Process {
    id: toggle
    command: [Quickshell.shellPath("scripts/screenrecord.sh")]
    onExited: status.running = true
  }

  // Notices a recording that ended without a click here. One started elsewhere
  // (a terminal, another monitor's bar) only shows once this is hovered; have
  // the script announce it over qs ipc if that starts to matter.
  Timer {
    interval: 2000
    running: root.recording
    repeat: true
    onTriggered: status.running = true
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰻂"
    active: root.recording
    tooltipText: root.recording ? "Stop recording" : "Record screen"
    maintainIndicatorReveal: true
    revealHost: root
    onPressed: function(b) {
      if (b === Qt.LeftButton) toggle.running = true
    }
  }
}
