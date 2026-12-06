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
  property Item menuLauncher: null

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

  function close() {
    menuLauncher = null
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  PopupCard {
    id: launcherMenu
    anchorItem: root.menuLauncher || root
    owner: root
    bar: root.bar
    open: root.menuLauncher !== null
    contentWidth: fittedContentWidth(removeRow.contentWidth + padding * 2)
    contentHeight: fittedContentHeight(removeRow.height)

    PopupMenuRow {
      id: removeRow
      text: strings.t("removeFromBar")
      onTriggered: {
        const launcher = root.menuLauncher
        root.close()
        if (launcher) Util.execArgv(["omarchy", "dock", "unpin", launcher.modelData.id])
      }
    }
  }

  WatchedFile {
    id: dockConfig
    path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/omarchy/shell.json"
  }

  HoverHandler {
    id: proximity
    blocking: false
    margin: root.appSlotSize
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
          if (button === Qt.RightButton) {
            Qt.callLater(function() {
              root.menuLauncher = root.menuLauncher === launcher ? null : launcher
            })
            return
          }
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
          property real hoverScale: {
            if (!proximity.hovered) return 1
            const dx = proximity.point.position.x - launcher.x - launcher.width / 2
            const dy = proximity.point.position.y - launcher.y - launcher.height / 2
            const along = (root.vertical ? dy : dx) / (root.appSlotSize * 1.15)
            const across = (root.vertical ? dx : dy) / root.barSize
            const distance = Math.min(1, Math.hypot(along, across))
            const weight = 0.5 + 0.5 * Math.cos(Math.PI * distance)
            const peak = Math.max(1, Math.min(1.5, (root.barSize - 2) / root.appIconSize))
            return 1 + (peak - 1) * weight
          }
          scale: launcher.pressScale * hoverScale

          Behavior on hoverScale {
            NumberAnimation {
              duration: Style.duration(95)
              easing.type: Easing.OutCubic
            }
          }
          source: Quickshell.iconPath(launcher.modelData.icon || "application-x-executable", "application-x-executable")
        }
      }
    }
  }
}
