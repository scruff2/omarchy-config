import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "mark.minimized-windows"
  readonly property var windows: Hyprland.toplevels.values.filter(window =>
    window.workspace?.name === "special:minimized")
  implicitWidth: buttons.implicitWidth
  implicitHeight: buttons.implicitHeight
  visible: windows.length > 0

  function restore(window) {
    const address = String(window.address).replace(/^0x/i, "")
    const workspace = Hyprland.focusedMonitor?.activeWorkspace?.id
    if (!/^[0-9a-f]+$/i.test(address) || !Number.isInteger(workspace) || workspace < 1) return
    const target = 'window = "address:0x' + address + '"'
    Hyprland.dispatch('hl.dsp.window.move({ workspace = "' + workspace + '", follow = true, ' + target + ' })')
    Hyprland.dispatch('hl.dsp.focus({ ' + target + ' })')
  }

  Grid {
    id: buttons
    columns: root.vertical ? 1 : Math.max(1, root.windows.length)

    Repeater {
      model: root.windows

      WidgetButton {
        id: button
        required property var modelData
        readonly property var app: DesktopEntries.heuristicLookup(modelData.lastIpcObject?.class || "")
        bar: root.bar
        width: root.vertical ? root.barSize : Style.bar.iconSlot
        height: root.vertical ? Style.bar.iconSlot : root.barSize
        hasVisualContent: true
        labelVisible: false
        tooltipText: modelData.wayland?.title || app?.name || modelData.lastIpcObject?.class || ""
        pressFeedbackButtons: Qt.LeftButton

        onPressed: function(mouseButton) {
          if (mouseButton === Qt.LeftButton) root.restore(modelData)
        }

        Image {
          anchors.centerIn: parent
          width: Style.bar.iconSize + Style.space(5)
          height: width
          fillMode: Image.PreserveAspectFit
          scale: button.pressScale
          source: Quickshell.iconPath(button.app?.icon || "window-minimize", "application-x-executable")
        }
      }
    }
  }
}
