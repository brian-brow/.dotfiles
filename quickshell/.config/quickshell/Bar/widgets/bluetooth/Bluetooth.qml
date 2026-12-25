import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.Ui
import "bluetoothIcon.mjs" as BluetoothIcon

BarWidget {
  id: root
  moduleName: "brian.bluetooth"

  implicitWidth: bluetooth.implicitWidth
  implicitHeight: bluetooth.implicitHeight

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool present: !!adapter
  readonly property bool powered: adapter?.enabled ?? false
  readonly property bool connected: Bluetooth.devices.values.some(d => d.connected)

  WidgetButton {
    id: bluetooth
    anchors.fill: parent
    bar: root.bar
    tooltipText: !root.present ? "No Bluetooth adapter"
      : !root.powered ? "Bluetooth off"
      : root.connected ? root.connectedDevices.map(d => d.name).join(", ")
      : "Not connected"
    text: BluetoothIcon.iconFor(root.present, root.powered, root.connected)
    onPressed: function(b) {
      if (b === Qt.LeftButton)
      Quickshell.execDetached(["hyprctl", "eval", "tui_toggle('bluetooth', 'bluetui')"]);
    }
  }
}
