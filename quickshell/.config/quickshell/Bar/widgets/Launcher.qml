import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "brian.launcher"

  implicitWidth: launcherButton.implicitWidth
  implicitHeight: launcherButton.implicitHeight

  signal activated()


  WidgetButton {
    id: launcherButton
    anchors.fill: parent
    bar: root.bar
    text: "󰣇"
    onPressed: function(b) {
      if (b === Qt.LeftButton) root.activated()
    }
  }
}
