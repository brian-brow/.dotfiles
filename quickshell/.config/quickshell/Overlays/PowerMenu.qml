import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Scope {
  id: root

  property bool opened: false

  readonly property var actions: [
    {
      icon: "󰌾",
      label: "Lock",
      command: ["hyprlock"]
    },
    {
      icon: "󰤄",
      label: "Sleep",
      command: ["systemctl", "suspend"]
    },
    {
      icon: "󰍃",
      label: "Log out",
      command: ["uwsm", "stop"]
    },
    {
      icon: "󰜉",
      label: "Reboot",
      command: ["systemctl", "reboot"]
    },
    {
      icon: "󰐥",
      label: "Shut down",
      command: ["systemctl", "poweroff"]
    },
    {
      icon: "󰘚",
      label: "Firmware",
      command: ["systemctl", "reboot", "--firmware-setup"]
    },
  ]

  function open(): void {
    root.opened = true;
  }
  function close(): void {
    root.opened = false;
  }
  function toggle(): void {
    root.opened = !root.opened;
  }

  function run(action): void {
    Quickshell.execDetached(action.command);
    root.close();
  }

  onOpenedChanged: grid.currentIndex = 0

  IpcHandler {
    target: "powerMenu"

    function open(): void {
      root.open();
    }
    function close(): void {
      root.close();
    }
    function toggle(): void {
      root.toggle();
    }
  }

  OverlayWindow {
    opened: root.opened
    cardWidth: grid.width + 40
    cardHeight: grid.height + 40
    onDismissed: root.close()

    GridView {
      id: grid

      anchors.centerIn: parent
      cellWidth: 120
      cellHeight: 80
      width: 3 * cellWidth
      height: 2 * cellHeight
      model: root.actions
      focus: true

      highlight: Rectangle {
        color: "transparent"
        border.color: Commons.Color.accent
        border.width: 1
        radius: Style.cornerRadius
      }
      highlightMoveDuration: 0

      Keys.onPressed: function (event) {
        if (event.key === Qt.Key_H)
          grid.moveCurrentIndexLeft();
        else if (event.key === Qt.Key_J)
          grid.moveCurrentIndexDown();
        else if (event.key === Qt.Key_K)
          grid.moveCurrentIndexUp();
        else if (event.key === Qt.Key_L)
          grid.moveCurrentIndexRight();
        else if (event.key === Qt.Key_Return)
          root.run(root.actions[grid.currentIndex]);
        else
          return;
        event.accepted = true;
      }

      delegate: Item {
        id: tile

        required property var modelData
        required property int index

        width: grid.cellWidth
        height: grid.cellHeight

        readonly property color tint: tile.GridView.isCurrentItem ? Commons.Color.accent : Commons.Color.popups.text

        Column {
          anchors.centerIn: parent
          spacing: Style.space(6)

          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: tile.modelData.icon
            color: tile.tint
            font.family: Style.font.family
            font.pixelSize: Style.font.heading * 2
          }

          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: tile.modelData.label
            color: tile.tint
            font.family: Style.font.family
            font.pixelSize: Style.font.body
          }
        }
      }
    }
  }
}
