//@ pragma IconTheme Adwaita

import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import "."
import "modules"
import "widgets"

ShellRoot {
  id: root

  Theme { id: systemTheme }

  VolumeOSD {
    id: volumeOSD
    theme: systemTheme
  }

  BrightnessOSD {
    id: brightnessOSD
    theme: systemTheme
  }

  Variants {
    model: Quickshell.screens
    delegate: CornerHotspot { modelData: modelData }
  }

  Variants {
    model: Quickshell.screens
    delegate: Bar_old {
      // Pass the screen and theme into each instance
      theme: systemTheme
      onCavaHovered: hovered => {
        settingsPopup.barHovered = hovered
        if (hovered) settingsPopup.screen = modelData
      }
    }
  }

  SettingsPopup {
    id: settingsPopup
    theme: systemTheme
    screen: Quickshell.screens[0] 
  }

  Wallpaper_old {
    id: wallpaper
    theme: systemTheme
  }

  IpcHandler {
    target: "wallpaper"

    function open() {
      wallpaper.visible = true
    }

    function close() {
      wallpaper.visible = false
    }

    function toggle() {
      wallpaper.visible = !wallpaper.visible
    }
  }

  NetworkManager {
    id: networkManager
    theme: systemTheme
  }

  IpcHandler {
    target: "network"

    function open() {
      networkManager.visible = true
    }

    function close() {
      networkManager.visible = false
    }

    function toggle() {
      networkManager.visible = !networkManager.visible
    }
  }

  BluetoothManager {
    id: bluetoothManager
    theme: systemTheme
  }

  IpcHandler {
    target: "bluetooth"

    function open() {
      bluetoothManager.visible = true
    }

    function close() {
      bluetoothManager.visible = false
    }

    function toggle() {
      bluetoothManager.visible = !bluetoothManager.visible
    }
  }

  ClipboardManager {
    id: clipboardManager
    theme: systemTheme
  }

  IpcHandler {
    target: "clipboard"

    function open() {
      clipboardManager.visible = true
    }

    function close() {
      clipboardManager.visible = false
    }

    function toggle() {
      clipboardManager.visible = !clipboardManager.visible
    }
  }

  Magic8Ball {
    id: magic8Ball
  }

  IpcHandler {
    target: "8ball"

    function open() {
      magic8Ball.visible = true
    }

    function close() {
      magic8Ball.visible = false
    }

    function toggle() {
      magic8Ball.visible = !magic8Ball.visible
      magic8Ball.dragging = true
    }
  }

  Battery {
    id: battery
  }
  IpcHandler {
    target: "battery"
    function open()   { battery.visible = true }
    function close()  { battery.visible = false }
    function toggle() { battery.visible = !battery.visible }  // was wrongly !magic8Ball.visible
  }
}
