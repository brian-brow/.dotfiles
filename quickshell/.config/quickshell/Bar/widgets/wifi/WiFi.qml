import QtQuick
import Quickshell
import Quickshell.Networking
import qs.Ui
import "wifiIcon.mjs" as WifiIcon

BarWidget {
  id: root
  moduleName: "brian.wifi"

  implicitWidth: wifi.implicitWidth
  implicitHeight: wifi.implicitHeight

  readonly property var devices: Networking.devices.values
  readonly property var wifiNetwork: devices.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected)
  readonly property bool wiredConnected: devices.some(d => d.type === DeviceType.Wired && d.connected)

  readonly property string kind: wiredConnected ? "ethernet" : wifiNetwork ? "wifi" : "none"
  readonly property real strength: wifiNetwork?.signalStrength ?? 0
  readonly property bool limited: Networking.connectivity === NetworkConnectivity.Portal || Networking.connectivity === NetworkConnectivity.Limited

  WidgetButton {
    id: wifi
    anchors.fill: parent
    bar: root.bar
    tooltipText: root.wiredConnected ? "Ethernet"
      : root.wifiNetwork ? `${root.wifiNetwork.name} (${Math.round(root.strength * 100)}%)`
      : "Not connected"
    text: WifiIcon.iconFor(root.kind, root.strength * 100, root.limited)
    onPressed: function(b) {
      if (b === Qt.LeftButton)
        Quickshell.execDetached(["hyprctl", "eval", "tui_toggle('wifi', 'nmtui')"]);
    }
  }
}
