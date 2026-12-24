import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

import "OsdIcon.mjs" as OsdIcon

Scope {
  id: root

  readonly property int pad: Style.space(16)

  property bool opened: false
  property string kind: ""
  property int value: 0

  function display(kind: string, value: int): void {
    root.kind = kind;
    root.value = value;
    root.opened = true;
    hideTimer.restart();
  }

  Timer {
    id: hideTimer

    interval: 1200
    onTriggered: root.opened = false
  }

  IpcHandler {
    target: "osd"

    function display(kind: string, value: int): void {
      root.display(kind, value);
    }
  }

  PanelWindow {
    id: panel

    visible: root.opened

    anchors.bottom: true
    margins.bottom: 80
    implicitWidth: content.implicitWidth + 2 * root.pad
    implicitHeight: 56
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "osd"

    mask: Region {}

    color: "transparent"

    Rectangle {
      id: card

      anchors.fill: parent

      color: Commons.Color.popups.background
      border.color: Commons.Color.popups.border
      border.width: 1
      radius: Style.cornerRadius

      Row {
        id: content

        anchors.centerIn: parent
        spacing: root.pad

        Text {
          id: icon

          width: Style.space(20)

          anchors.verticalCenter: parent.verticalCenter
          text: OsdIcon.iconFor(root.kind, root.value)
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.heading
        }

        Rectangle {
          id: track

          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(144)
          height: Style.space(6)
          color: Qt.alpha(Commons.Color.popups.text, 0.45)

          Rectangle {
            id: fill

            anchors.left: parent.left
            width: parent.width * root.value / 100
            height: parent.height
            color: Commons.Color.accent
          }
        }

        Text {
          id: valueText

          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(40)
          horizontalAlignment: Text.AlignRight
          text: root.value + "%"
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.heading
        }
      }
    }
  }
}
