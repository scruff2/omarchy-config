import QtQuick
import Quickshell
import Quickshell.Hyprland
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

  readonly property var windows: Hyprland.toplevels.values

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

  function activateWindow(entry) {
    const workspace = Hyprland.focusedMonitor?.activeWorkspace
    if (!workspace || workspace.id < 1) return false

    let selected = null
    let priority = -1
    for (const window of root.windows) {
      const app = window.wayland
      const location = window.workspace
      if (!app?.appId || !location) continue
      const minimized = location.name === "special:minimized"
      if (!minimized && (location.id < 1 || app.parent)) continue
      const match = DesktopEntries.heuristicLookup(app.appId)
      if (match?.id !== entry.id && app.appId !== entry.startupClass && app.appId !== entry.id) continue

      // Prefer the active window, then this workspace, then a minimized window.
      const rank = app.activated ? 3 : location.id === workspace.id ? 2 : minimized ? 1 : 0
      if (rank > priority) {
        selected = window
        priority = rank
      }
    }
    if (!selected) return false

    const address = String(selected.address).replace(/^0x/, "")
    if (!/^[0-9a-f]+$/i.test(address)) {
      selected.wayland.activate()
      return true
    }
    Hyprland.dispatch(`function()
      local selector = "address:0x${address}"
      local window = hl.get_window(selector)
      if not window or not window.workspace then return end
      local function raise(target, restoring)
        hl.dispatch(hl.dsp.focus({ window = target }))
        if target.floating then
          hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = target }))
          if restoring and not target.pinned and (target.fullscreen or 0) == 0
              and o.has_tag(target, "omarchy-mode-floated") then
            hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "set", window = target }))
          end
          -- Keep focus on the selected window when the pointer leaves the bar.
          local current = hl.get_window(selector)
          if current and current.at and current.size then
            hl.dispatch(hl.dsp.cursor.move({
              x = math.floor(current.at.x + current.size.x / 2),
              y = math.floor(current.at.y + current.size.y / 2)
            }))
          end
        end
      end
      if window.workspace.name ~= "special:minimized" then return raise(window) end

      local workspace = hl.get_active_workspace()
      if not workspace or workspace.id < 1 then return end
      local destination = workspace.id
      hl.dispatch(hl.dsp.window.move({ workspace = tostring(destination), follow = false, window = window }))
      -- Omarchy arranges floating windows on a timer after the move.
      hl.timer(function()
        local restored = hl.get_window(selector)
        local active = hl.get_active_workspace()
        if restored and restored.workspace and restored.workspace.id == destination
            and active and active.id == destination then
          raise(restored, true)
        end
      end, { type = "oneshot", timeout = 32 })
    end`)
    return true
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
          if (root.activateWindow(modelData)) return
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
