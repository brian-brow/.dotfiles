import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.Ui

BarWidget {
  id: root
  moduleName: "brian.agents"

  implicitWidth: agents.implicitWidth
  implicitHeight: agents.implicitHeight

  WidgetButton {
    id: agents
    anchors.fill: parent
    bar: root.bar
    tooltipText: "TEST"
    text: "󰚩"
    onPressed: function(b) {
      if (b === Qt.LeftButton)
        Quickshell.execDetached(["hyprctl", "eval", "tui_toggle('audio', 'wiremix -v output')"]);
    }
  }
}
