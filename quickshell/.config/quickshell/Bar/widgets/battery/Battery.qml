import QtQuick
import Quickshell.Services.UPower
import qs.Ui
import "batteryIcon.mjs" as BatteryIcon

BarWidget {
  id: root
  moduleName: "brian.battery"

  implicitWidth: battery.implicitWidth
  implicitHeight: battery.implicitHeight

  readonly property bool present: UPower.displayDevice.isPresent
  readonly property bool full: UPower.displayDevice.state === UPowerDeviceState.FullyCharged
  readonly property bool plugged: !UPower.onBattery
  readonly property real fraction: UPower.displayDevice.percentage

  WidgetButton {
    id: battery
    anchors.fill: parent
    bar: root.bar
    tooltipText: `${root.fraction * 100}%`
    text: BatteryIcon.iconFor(root.present, root.fraction, root.plugged, root.full)
    // onPressed: function(b) {
    //
    // }
  }
}
