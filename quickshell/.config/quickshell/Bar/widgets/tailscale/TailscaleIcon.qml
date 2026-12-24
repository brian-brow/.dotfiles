import QtQuick
import qs.Commons
import qs.Commons as Commons

// The Tailscale mark drawn natively (from Omarchy): a 3×3 dot grid with the
// inactive dots faded, crossed out when Tailscale is off.
Item {
  id: root

  property real iconSize: Style.bar.iconSize
  property color color: Commons.Color.foreground
  property bool crossed: false

  width: iconSize
  height: iconSize
  implicitWidth: iconSize
  implicitHeight: iconSize

  readonly property real dotSize: Math.max(2, root.iconSize * 0.24)
  readonly property real mid: (root.iconSize - dotSize) / 2
  readonly property real end: root.iconSize - dotSize

  Dot { x: 0; y: 0; opacity: 0.24 }
  Dot { x: root.mid; y: 0; opacity: 0.24 }
  Dot { x: root.end; y: 0; opacity: 0.24 }
  Dot { x: 0; y: root.mid; opacity: 1.0 }
  Dot { x: root.mid; y: root.mid; opacity: 1.0 }
  Dot { x: root.end; y: root.mid; opacity: 1.0 }
  Dot { x: 0; y: root.end; opacity: 0.24 }
  Dot { x: root.mid; y: root.end; opacity: 1.0 }
  Dot { x: root.end; y: root.end; opacity: 0.24 }

  Rectangle {
    visible: root.crossed
    anchors.centerIn: parent
    width: parent.width * 1.22
    height: Math.max(2, parent.height * 0.14)
    radius: height / 2
    color: root.color
    rotation: -45
  }

  component Dot: Rectangle {
    width: root.dotSize
    height: root.dotSize
    radius: width / 2
    color: root.color
  }
}
