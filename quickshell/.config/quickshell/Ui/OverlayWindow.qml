import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// A full-screen overlay: dimmed backdrop and a centered card that takes the
// keyboard. Children written inside it go into the card. Clicking the backdrop
// or an Esc no child accepts emits dismissed().
PanelWindow {
  id: overlay

  property bool opened: false
  property int cardWidth: 400
  property int cardHeight: 300
  property int cardTop: Math.round((height - cardHeight) / 2)

  signal dismissed()

  default property alias content: card.data

  visible: opened

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  color: "transparent"

  Rectangle {
    id: backdrop

    anchors.fill: parent
    color: Qt.alpha(Commons.Color.popups.background, 0.4)

    MouseArea {
      anchors.fill: parent
      onClicked: overlay.dismissed()
    }
  }

  Rectangle {
    id: card

    width: overlay.cardWidth
    height: overlay.cardHeight
    anchors.horizontalCenter: parent.horizontalCenter
    y: overlay.cardTop

    color: Commons.Color.popups.background
    border.color: Commons.Color.popups.border
    border.width: 1
    radius: Style.cornerRadius

    Keys.onEscapePressed: overlay.dismissed()

    // Swallows clicks so they don't reach the backdrop.
    MouseArea {
      anchors.fill: parent
    }
  }
}
