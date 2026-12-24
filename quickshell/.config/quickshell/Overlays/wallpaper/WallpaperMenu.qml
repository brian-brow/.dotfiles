import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Scope {
  id: root

  property bool opened: false
  property var wallpapers: []

  function open(): void {
    root.opened = true;
  }
  function close(): void {
    root.opened = false;
  }
  function toggle(): void {
    root.opened = !root.opened;
  }
  function apply(path): void {
    if (!path) return;
    Quickshell.execDetached([Quickshell.shellPath("Overlays/wallpaper/palette.py"), path])
    root.close()
  }

  onOpenedChanged: if (opened) {
    wallpaperList.running = true;
    grid.currentIndex = 0;
  }

  IpcHandler {
    target: "wallpaper"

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

  Process {
    id: wallpaperList
    command: ["bash", Quickshell.shellPath("Overlays/wallpaper/list.sh")]
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.wallpapers = text.split("\n")
          .filter(line => line)
          .map(line => {
            const c = line.split("\t")
            return { path: c[0], label: c[1], thumb: c[2] }
          })
      }
    }
  }

  OverlayWindow {
    opened: root.opened
    cardWidth: 1000
    cardHeight: 500
    onDismissed: root.close()

    Item {
      id: preview

      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: grid.left
      anchors.bottom: parent.bottom
      anchors.margins: 10

      ClippingRectangle {
        anchors.fill: parent
        anchors.margins: 6
        radius: 6

        color: "transparent"

        Image {
          anchors.fill: parent
          source: grid.currentItem?.modelData.thumb ?? ""
          fillMode: Image.PreserveAspectCrop
          asynchronous: false
        }

        Image {
          anchors.fill: parent
          source: grid.currentItem?.modelData.path ?? ""
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
        }
      }
    }

    GridView {
      id: grid

      anchors.top: parent.top
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      anchors.margins: 10

      cellWidth: 120
      cellHeight: 120
      width: 4 * cellWidth

      clip: true
      model: root.wallpapers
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
          root.apply(grid.currentItem?.modelData.path ?? "")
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

        ClippingRectangle {
          anchors.fill: parent
          anchors.margins: 6
          radius: 6
          Image {
            anchors.fill: parent
            source: tile.modelData.thumb
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }
        }

        MouseArea {
          anchors.fill: parent
        }
      }
    }
  }
}
