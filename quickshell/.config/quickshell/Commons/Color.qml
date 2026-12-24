pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Palette read live from Aether's colors.toml, resolved the way Omarchy's
// Commons/Color.qml does, so an Aether apply recolors the shell.
Singleton {
  id: root

  property color foreground: "#cacccc"
  property color background: "#101315"
  property color accent: "#cacccc"
  property color urgent: "#a55555"
  property color warning: "#b0a060"
  property color muted: "#cacccc"

  readonly property QtObject bar: QtObject {
    readonly property color background: root.background
    readonly property color text: root.foreground
    readonly property color active: root.urgent
  }

  readonly property QtObject tooltip: QtObject {
    readonly property color background: Qt.rgba(root.background.r, root.background.g, root.background.b, 0.97)
    readonly property color text: root.foreground
    readonly property color border: root.foreground
  }

  readonly property QtObject popups: QtObject {
    readonly property color background: root.background
    readonly property color text: root.foreground
    readonly property color border: root.accent
  }

  function loadColors(raw) {
    var lines = String(raw || "").split("\n")
    var named = Object.create(null)
    for (var i = 0; i < lines.length; i++) {
      var match = lines[i].match(/^\s*([A-Za-z0-9_-]+)\s*=\s*(?:"(#[0-9A-Fa-f]{6})"|'(#[0-9A-Fa-f]{6})'|(#[0-9A-Fa-f]{6}))(?:\s*(?:#.*)?$)/)
      if (match) named[match[1]] = match[2] || match[3] || match[4]
    }
    if (!named.foreground && !named.color7) return // half-written file; keep current colors
    foreground = named.foreground || named.color7
    background = named.background || named.color0 || background
    accent = named.accent || named.color4 || accent
    urgent = named.red || named.color1 || urgent
    warning = named.yellow || named.color3 || warning
    muted = named.muted || named.color8 || foreground
  }

  property FileView colorsFile: FileView {
    path: Quickshell.env("HOME") + "/.config/aether/theme/colors.toml"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.loadColors(text())
  }
}
