pragma Singleton
import QtQuick
import Quickshell

// Sizes from Omarchy's Commons/Style.qml at its defaults (font base-size 12,
// spacing scale 1), so everything here is in plain pixels.
Singleton {
  id: root

  property int cornerRadius: 0 // matches Hyprland decoration.rounding

  function spaceReal(px) {
    var n = Number(px)
    return (!isFinite(n) || n <= 0) ? 0 : n
  }

  function space(px) {
    var n = spaceReal(px)
    return n <= 0 ? 0 : Math.max(1, Math.round(n))
  }

  function duration(ms) { return ms }

  // Strong ease-out: starts at once, settles without a bounce.
  readonly property var easeOut: [0.23, 1.0, 0.32, 1.0, 1.0, 1.0]

  readonly property QtObject font: QtObject {
    // Omarchy used the fontconfig "monospace" alias, which it pointed here.
    readonly property string family: "JetBrainsMono Nerd Font"
    readonly property int caption: 10
    readonly property int bodySmall: 11
    readonly property int body: 12
    readonly property int subtitle: 13
    readonly property int title: 14
    readonly property int heading: 16
  }

  readonly property QtObject bar: QtObject {
    readonly property int sizeHorizontal: 26
    readonly property int sizeVertical: 28
    readonly property int iconSlot: 27
    readonly property int iconCanvas: 16
    readonly property int iconFont: 13
    readonly property int iconSize: 12
    readonly property int statusSlot: 21
  }
}
