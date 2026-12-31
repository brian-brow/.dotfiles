//@ pragma IconTheme Adwaita

import QtQuick
import Quickshell
import "Bar"
import "Bar/widgets"
import "Bar/widgets/clock"
import "Bar/widgets/agents"
import "Bar/widgets/wifi"
import "Bar/widgets/battery"
import "Bar/widgets/bluetooth"
import "Bar/widgets/audio"
import "Overlays"
import "Overlays/osd"
import "Overlays/wallpaper"

ShellRoot {
  Bar {
    position: "left"

    leftWidgets: [
      Component { 
        Launcher {
          onActivated: appLauncher.toggle()
        }
      },
      Component { Workspaces {} }
    ]
    centerWidgets: [
      // Formats from the old Omarchy shell.json
      Component {
        Clock {
          settings: ({
            format: "dddd HH:mm",
            formatAlt: "d MMMM 'W'ww yyyy",
            verticalFormat: "h\n—\nmm\nAP"
          })
        }
      }
    ]
    rightWidgets: [
      Component {
        ScreenRecord {}
      },
      Component {
        Agents {}
      },
      Component {
        WiFi {}
      },
      Component {
        Bluetooth {}
      },
      Component {
        Audio {}
      },
      Component {
        Battery {}
      }
    ]
  }

  AppLauncher { id: appLauncher }
  Osd { id: osd }
  PowerMenu { id: powerMenu }
  WallpaperMenu { id: wallpaperMenu }
}
