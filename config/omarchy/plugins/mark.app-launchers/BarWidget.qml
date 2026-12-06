import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "mark.app-launchers"
  implicitWidth: launchers.implicitWidth
  implicitHeight: launchers.implicitHeight
  visible: apps.length > 0

  readonly property int appIconSize: 2 * (Style.bar.iconSize + Style.space(2))
  readonly property int appSlotSize: appIconSize + Style.space(10)

  readonly property var apps: {
    const revision = DesktopEntries.applications.values.length
    const pins = readPins()
    if (!Array.isArray(pins)) return []
    return [...new Set(pins)]
      .filter(id => typeof id === "string" && id.length > 0)
      .map(id => DesktopEntries.byId(id))
      .filter(entry => entry)
  }

  function readPins() {
    try {
      return JSON.parse(dockConfig.text).dock?.pinned ?? []
    } catch (error) {
      return []
    }
  }

  WatchedFile {
    id: dockConfig
    path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/omarchy/shell.json"
  }

  Grid {
    id: launchers
    columns: root.vertical ? 1 : Math.max(1, root.apps.length)

    Repeater {
      model: root.apps

      WidgetButton {
        id: launcher
        required property var modelData
        bar: root.bar
        width: root.vertical ? root.barSize : root.appSlotSize
        height: root.vertical ? root.appSlotSize : root.barSize
        hasVisualContent: true
        labelVisible: false
        tooltipText: modelData.name
        pressFeedbackButtons: Qt.LeftButton

        onPressed: function(button) {
          if (button !== Qt.LeftButton) return
          const terminalCommand = modelData.runInTerminal
            ? (modelData.command || []).filter(word => !/^%[a-zA-Z]$/.test(word))
            : []
          if (terminalCommand.length > 0)
            Util.execArgv(["omarchy-launch-tui"].concat(terminalCommand))
          else
            Util.execArgv(["uwsm-app", "--", "gtk-launch", "--", modelData.id + ".desktop"])
        }

        Image {
          anchors.centerIn: parent
          width: root.appIconSize
          height: width
          fillMode: Image.PreserveAspectFit
          property real hoverScale: launcher.tooltipHovered
            ? Math.min(1.25, root.barSize / root.appIconSize)
            : 1
          scale: launcher.pressScale * hoverScale

          Behavior on hoverScale {
            NumberAnimation {
              duration: Style.duration(140)
              easing.type: Easing.Bezier
              easing.bezierCurve: Style.easeOut
            }
          }
          source: Quickshell.iconPath(launcher.modelData.icon || "application-x-executable", "application-x-executable")
        }
      }
    }
  }
}
