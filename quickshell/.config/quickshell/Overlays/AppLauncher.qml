import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Scope {
  id: root

  property bool opened: false
  property var results: root.matchApps(searchInput.text)

  function matchApps(query: string): var {
    const q = query.toLowerCase();
    const matches = e => !e.noDisplay && e.name.toLowerCase().includes(q);
    const byName = (a, b) => a.name.localeCompare(b.name);
    return DesktopEntries.applications.values.filter(matches).sort(byName);
  }

  function open(): void {
    root.opened = true;
  }
  function close(): void {
    root.opened = false;
  }
  function toggle(): void {
    root.opened = !root.opened;
  }

  function launch(entry): void {
    if (!entry)
      return;
    entry.execute();
    root.close();
  }

  onOpenedChanged: searchInput.text = ""

  // One app in the list
  component AppRow: Item {
    id: entry

    required property var modelData
    required property int index

    width: ListView.view.width
    height: 50

    Row {
      spacing: 8
      anchors.verticalCenter: parent.verticalCenter

      Item {
        width: 36
        height: 18
        anchors.verticalCenter: parent.verticalCenter

        IconImage {
          source: Quickshell.iconPath(entry.modelData.icon, "application-x-executable")
          implicitSize: 18
          anchors.centerIn: parent
        }
      }

      Text {
        text: entry.modelData.name
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.heading
        anchors.verticalCenter: parent.verticalCenter
      }
    }
  }

  IpcHandler {
    target: "launcher"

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
    cardWidth: 300
    readonly property int maxCardHeight: Math.min(600, height)
    cardTop: Math.round((height - maxCardHeight) / 2)
    cardHeight: Math.min(maxCardHeight, 100 + root.results.length * 50)
    onDismissed: root.close()

    Rectangle {
      id: search

      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right

      anchors.margins: 18

      height: 40
      color: Commons.Color.popups.background

      TextField {
        id: searchInput

        placeholderText: "search..."
        placeholderTextColor: Commons.Color.popups.text

        anchors.fill: parent
        leftPadding: Style.space(12)
        rightPadding: Style.space(12)
        topPadding: 0
        bottomPadding: 0
        verticalAlignment: TextInput.AlignVCenter
        background: null
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.heading

        focus: true
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onDownPressed: list.incrementCurrentIndex()
        onAccepted: root.launch(root.results[list.currentIndex])
      }
    }

    ListView {
      id: list

      anchors.top: search.bottom
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      anchors.margins: 18
      anchors.topMargin: Style.space(8)
      clip: true
      spacing: Style.space(3)
      model: root.results

      highlightMoveDuration: 0
      highlight: Rectangle {
        color: Qt.alpha(Commons.Color.popups.text, 0.12)
        radius: Style.cornerRadius
      }

      delegate: AppRow {}
    }
  }
}
