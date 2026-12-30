-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Open the app list through the menu while the dock is disabled.
o.rebind("SUPER + ALT + SPACE", "Apps", { menu = "apps" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Close the focused window with Super + middle-click.
o.bind("SUPER + mouse:274", "Close window", hl.dsp.window.close())

-- Tap Right Alt to start or stop dictation.
hl.unbind("Alt_R")
o.bind("ALT + Alt_R", "Toggle dictation", "voxtype record toggle", { release = true })

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end

-- Keep the cycle order stable as windows are raised or restored from the dock.
local function cycle_windows(step)
  local active = hl.get_active_window()
  local windows = {}
  for _, window in ipairs(hl.get_windows()) do
    local workspace = window.workspace
    if window.mapped and not window.hidden and workspace
        and (workspace.id or workspace.name == "special:minimized") then
      table.insert(windows, window)
    end
  end
  if #windows == 0 then return end

  table.sort(windows, function(a, b) return a.address < b.address end)
  local index = step == 1 and 0 or 1
  for i, window in ipairs(windows) do
    if active and window.address == active.address then
      index = i
      break
    end
  end

  local target = windows[(index - 1 + step) % #windows + 1]
  if target.workspace.name == "special:minimized" then
    local workspace = hl.get_active_workspace()
    if not workspace or not workspace.id then return end
    hl.dispatch(hl.dsp.window.move({ window = target, workspace = tostring(workspace.id) }))
  end
  hl.dispatch(hl.dsp.focus({ window = target }))
  if target.floating then
    hl.dispatch(hl.dsp.window.alter_zorder({ window = target, mode = "top" }))
  end
end

o.rebind("ALT + TAB", "Next window across workspaces", function() cycle_windows(1) end)
o.rebind("ALT + SHIFT + TAB", "Previous window across workspaces", function() cycle_windows(-1) end)
