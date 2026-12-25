import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.Ui
import "../../../Overlays/osd/OsdIcon.mjs" as OsdIcon

BarWidget {
  id: root
  moduleName: "brian.audio"

  implicitWidth: audio.implicitWidth
  implicitHeight: audio.implicitHeight

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property bool muted: sink?.audio.muted ?? false
  readonly property real volume: sink?.audio.volume ?? 0

  // Pipewire only reports a node's volume while something tracks it.
  PwObjectTracker {
    objects: [root.sink]
  }

  WidgetButton {
    id: audio
    anchors.fill: parent
    bar: root.bar
    tooltipText: root.muted ? "muted" : `${Math.floor(root.volume * 100)}%`
    text: OsdIcon.iconFor(root.muted ? "volume-muted" : "volume", Math.round(root.volume * 100))
    onPressed: function(b) {
      if (b === Qt.LeftButton)
        Quickshell.execDetached(["hyprctl", "eval", "tui_toggle('audio', 'wiremix -v output')"]);
    }
    onWheelMoved: delta => {
      Quickshell.execDetached([Quickshell.shellPath("scripts/volume.sh"), delta > 0 ? "+1" : "-1"])
    }
  }
}
