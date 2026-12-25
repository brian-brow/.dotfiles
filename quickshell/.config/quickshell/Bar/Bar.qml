import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons

// The bar, trimmed down from Omarchy's plugins/bar/Bar.qml. Kept: one panel
// per screen, left/center/right sections, input pass-through under fullscreen,
// hide/show, tooltips and popout ownership. Dropped: drag-and-drop, moving the
// bar, the plugin registry and shell.json, clear/glassy backgrounds, notch
// handling and the omarchy-* scripts.
//
// Widgets are Components handed in by shell.qml. Each gets `bar` set to this
// object, which is the API Omarchy's widgets expect (BarWidget, WidgetButton).
Item {
  id: root

  property string position: "left"
  property list<Component> leftWidgets
  property list<Component> centerWidgets
  property list<Component> rightWidgets

  readonly property bool vertical: position === "left" || position === "right"
  readonly property int barSize: vertical ? Style.bar.sizeVertical : Style.bar.sizeHorizontal

  // Hidden bars park just past their edge instead of unmapping, so showing
  // them again is only a margin change. Toggle: qs ipc call bar toggle
  property bool barHidden: false

  property string fontFamily: Style.font.family
  property color barForeground: Commons.Color.bar.text
  property color background: Commons.Color.bar.background
  property color urgent: Commons.Color.bar.active
  readonly property bool foregroundAnimationEnabled: true

  // A theme change cross-fades the bar's colors.
  Behavior on barForeground { ColorAnimation { duration: 250; easing.type: Easing.OutCubic } }
  Behavior on background { ColorAnimation { duration: 250; easing.type: Easing.OutCubic } }
  Behavior on urgent { ColorAnimation { duration: 250; easing.type: Easing.OutCubic } }

  function run(command) {
    if (command) Util.execDetached(command)
  }

  // ---- Popouts: one open at a time; opening another closes the last.
  property var activePopout: null

  function requestPopout(owner) {
    if (activePopout === owner) return
    if (activePopout) {
      if ("closeForPopoutSwitch" in activePopout) activePopout.closeForPopoutSwitch()
      else if ("close" in activePopout) activePopout.close()
    }
    activePopout = owner
  }

  function releasePopout(owner) {
    if (activePopout === owner) activePopout = null
  }

  // ---- Tooltips
  property var tooltipTarget: null
  property var pendingTooltipTarget: null
  property string tooltipText: ""
  property string pendingTooltipText: ""
  property bool tooltipShown: false
  property int tooltipRequest: 0

  function targetWindow(target) {
    return target && target.QsWindow ? target.QsWindow.window : null
  }

  function targetBelongsToWindow(target, window) {
    return !!target && !!window && targetWindow(target) === window
  }

  function targetTooltipHovered(target) {
    return !!target && target.visible !== false && target.opacity !== 0 && target.tooltipHovered === true
  }

  function clearTooltip() {
    tooltipTimer.stop()
    if (tooltipShown) tooltipWarmTimer.restart()
    pendingTooltipTarget = null
    pendingTooltipText = ""
    tooltipTarget = null
    tooltipText = ""
    tooltipShown = false
  }

  // The delay only guards the first tooltip against a passing pointer; once
  // one is up, or was a moment ago, the next shows at once.
  function showTooltip(target, text) {
    var warm = tooltipShown || tooltipWarmTimer.running
    clearTooltip()

    if (!targetTooltipHovered(target) || !text) {
      tooltipRequest += 1
      return
    }

    var request = tooltipRequest + 1
    tooltipRequest = request
    pendingTooltipTarget = target
    pendingTooltipText = text

    Qt.callLater(function() {
      if (request !== tooltipRequest) return
      if (!targetTooltipHovered(pendingTooltipTarget)) {
        clearTooltip()
        return
      }
      tooltipTarget = pendingTooltipTarget
      tooltipText = pendingTooltipText
      pendingTooltipTarget = null
      pendingTooltipText = ""
      if (warm) tooltipShown = true
      else tooltipTimer.restart()
    })
  }

  function hideTooltip(target) {
    if (tooltipTarget !== target && pendingTooltipTarget !== target) return
    tooltipRequest += 1
    clearTooltip()
  }

  Timer {
    id: tooltipTimer
    interval: 400
    onTriggered: {
      if (root.targetTooltipHovered(root.tooltipTarget)) root.tooltipShown = true
      else root.clearTooltip()
    }
  }

  Timer {
    id: tooltipWarmTimer
    interval: 400
  }

  Timer {
    interval: 100
    running: root.tooltipShown
    repeat: true
    onTriggered: if (!root.targetTooltipHovered(root.tooltipTarget)) root.hideTooltip(root.tooltipTarget)
  }

  // ---- Hide/show from outside: qs ipc call bar toggle
  IpcHandler {
    target: "bar"
    function toggle(): void { root.barHidden = !root.barHidden }
  }

  // Keep the snapshots that decide whether fullscreen covers each bar fresh.
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? String(event.name) : ""
      if (name === "fullscreen" || name === "activewindowv2" || name === "moveworkspacev2") {
        Hyprland.refreshToplevels()
        Hyprland.refreshWorkspaces()
      } else if (name === "activespecial") {
        Hyprland.refreshMonitors()
      }
    }
  }

  // A fullscreen window on this workspace (or the open special workspace)
  // that covers the whole screen. From Omarchy's BarModel.fullscreenOn.
  function fullscreenOn(toplevels, workspaceId, hasFullscreen, specialWorkspaceName, screen) {
    if (!specialWorkspaceName && !hasFullscreen) return false
    var list = toplevels || []
    for (var i = 0; i < list.length; i++) {
      var toplevel = list[i]
      if (!toplevel || !toplevel.workspace) continue
      if (specialWorkspaceName) {
        if (toplevel.workspace.name !== specialWorkspaceName) continue
      } else if (toplevel.workspace.id !== workspaceId) continue
      var ipc = toplevel.lastIpcObject
      if (!ipc || (Number(ipc.fullscreen) & 2) === 0 || !ipc.at || !ipc.size) continue
      // IPC geometry rounds logical pixels at fractional scales.
      if (ipc.at[0] <= screen.x + 1 && ipc.at[1] <= screen.y + 1
          && ipc.at[0] + ipc.size[0] >= screen.x + screen.width - 1
          && ipc.at[1] + ipc.size[1] >= screen.y + screen.height - 1) return true
    }
    return false
  }

  Variants {
    model: Quickshell.screens

    delegate: Component {
      BarPanel {
        required property var modelData
        screen: modelData
      }
    }
  }

  component BarPanel: PanelWindow {
    id: barWindow

    exclusionMode: root.barHidden ? ExclusionMode.Ignore : ExclusionMode.Normal
    exclusiveZone: root.barSize

    margins {
      top: root.barHidden && root.position === "top" ? -root.barSize : 0
      bottom: root.barHidden && root.position === "bottom" ? -root.barSize : 0
      left: root.barHidden && root.position === "left" ? -root.barSize : 0
      right: root.barHidden && root.position === "right" ? -root.barSize : 0
    }

    anchors {
      top: root.position === "top" || root.vertical
      bottom: root.position === "bottom" || root.vertical
      left: root.position === "left" || !root.vertical
      right: root.position === "right" || !root.vertical
    }

    implicitWidth: root.vertical ? root.barSize : 0
    implicitHeight: root.vertical ? 0 : root.barSize

    color: "transparent"
    WlrLayershell.namespace: "bar"
    WlrLayershell.layer: WlrLayer.Top

    // Under a fullscreen window the bar takes no input, so it can't steal
    // clicks meant for the top or side of the fullscreen window.
    readonly property bool underFullscreen: {
      var monitor = Hyprland.monitorFor(screen)
      var workspace = monitor ? monitor.activeWorkspace : null
      var ipc = monitor ? monitor.lastIpcObject : null
      var special = ipc ? ipc.specialWorkspace : null
      return !!workspace && !!ipc && root.fullscreenOn(Hyprland.toplevels.values,
        workspace.id, workspace.hasFullscreen, special && special.name ? special.name : null,
        { x: ipc.x, y: ipc.y, width: screen.width, height: screen.height })
    }

    Connections {
      target: barWindow.screen
      function onGeometryChanged() {
        Hyprland.refreshMonitors()
        Hyprland.refreshToplevels()
      }
    }

    mask: underFullscreen ? noInputRegion : null
    Region { id: noInputRegion }

    Rectangle {
      anchors.fill: parent
      color: root.background

      // Vertical: left section at the top, center in the middle, right at
      // the bottom. Horizontal: left, center, right.
      Section {
        widgets: root.leftWidgets
        window: barWindow
        anchors.top: root.vertical ? parent.top : undefined
        anchors.topMargin: Style.space(8)
        anchors.left: root.vertical ? undefined : parent.left
        anchors.leftMargin: Style.space(8)
        anchors.horizontalCenter: root.vertical ? parent.horizontalCenter : undefined
        anchors.verticalCenter: root.vertical ? undefined : parent.verticalCenter
      }

      Section {
        widgets: root.centerWidgets
        window: barWindow
        anchors.centerIn: parent
      }

      Section {
        widgets: root.rightWidgets
        window: barWindow
        anchors.bottom: root.vertical ? parent.bottom : undefined
        anchors.bottomMargin: Style.space(8)
        anchors.right: root.vertical ? undefined : parent.right
        anchors.rightMargin: Style.space(8)
        anchors.horizontalCenter: root.vertical ? parent.horizontalCenter : undefined
        anchors.verticalCenter: root.vertical ? undefined : parent.verticalCenter
      }
    }

    PopupWindow {
      id: tooltipWindow

      visible: root.tooltipShown && root.tooltipTarget !== null && root.tooltipText !== "" && root.targetBelongsToWindow(root.tooltipTarget, barWindow)
      color: "transparent"
      // Multiples of 4 are whole pixels at quarter-step scales (1.25, 1.5), so
      // the right and bottom borders aren't clipped. Other scales may still clip.
      implicitWidth: Math.ceil(tooltipBubble.implicitWidth / 4) * 4
      implicitHeight: Math.ceil(tooltipBubble.implicitHeight / 4) * 4

      // A fresh popup maps at a whole-number scale before it gets the output's
      // fractional one; keep it transparent until the scales match.
      readonly property bool scaleReady: visible && Math.round(devicePixelRatio * 120) === Math.round(barWindow.devicePixelRatio * 120)
      property bool revealed: false
      onVisibleChanged: if (!visible) revealed = false
      onScaleReadyChanged: if (scaleReady) Qt.callLater(function() {
        if (tooltipWindow.scaleReady) tooltipWindow.revealed = true
      })

      anchor {
        window: barWindow
        adjustment: PopupAdjustment.Slide
        edges: Edges.Top | Edges.Left
        gravity: Edges.Bottom | Edges.Right
        rect.width: 1
        rect.height: 1

        onAnchoring: {
          var target = root.tooltipTarget
          if (!root.targetBelongsToWindow(target, barWindow)) return

          var popupWidth = tooltipWindow.implicitWidth
          var popupHeight = tooltipWindow.implicitHeight
          var localX = target.width / 2 - popupWidth / 2
          var localY = target.height + 6

          if (root.position === "bottom") {
            localY = -popupHeight - 6
          } else if (root.position === "left") {
            localX = target.width + 6
            localY = target.height / 2 - popupHeight / 2
          } else if (root.position === "right") {
            localX = -popupWidth - 6
            localY = target.height / 2 - popupHeight / 2
          }

          var point = barWindow.contentItem.mapFromItem(target, localX, localY)
          tooltipWindow.anchor.rect.x = Math.round(point.x)
          tooltipWindow.anchor.rect.y = Math.round(point.y)
        }
      }

      Rectangle {
        id: tooltipBubble
        anchors.fill: parent
        opacity: tooltipWindow.revealed ? 1 : 0
        implicitWidth: tooltipLabel.implicitWidth + 20
        implicitHeight: tooltipLabel.implicitHeight + 14
        color: Commons.Color.tooltip.background
        border.color: Commons.Color.tooltip.border
        border.width: 1
        radius: Style.cornerRadius

        Text {
          id: tooltipLabel
          textFormat: Text.PlainText
          anchors.centerIn: parent
          text: root.tooltipText
          color: Commons.Color.tooltip.text
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
        }
      }
    }
  }

  // One section's widgets, laid end to end with no gaps, like Omarchy's
  // ModuleList. Each widget is told which bar it is on.
  component Section: GridLayout {
    property list<Component> widgets
    property var window: null

    flow: root.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
    rows: root.vertical ? -1 : 1
    columns: root.vertical ? 1 : -1
    rowSpacing: 0
    columnSpacing: 0

    Repeater {
      model: widgets.length

      Loader {
        required property int index
        sourceComponent: widgets[index]
        Layout.preferredWidth: item ? (root.vertical ? root.barSize : item.implicitWidth) : 0
        Layout.preferredHeight: item ? (root.vertical ? item.implicitHeight : root.barSize) : 0
        Layout.alignment: Qt.AlignCenter
        onLoaded: item.bar = root
      }
    }
  }
}
