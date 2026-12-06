-- Change the default Omarchy look'n'feel.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- hl.config({
--   general = {
--     -- No gaps between windows or borders.
--     gaps_in = 0,
--     gaps_out = 0,
--     border_size = 0,
--
--     -- Change to niri-like side-scrolling layout.
--     layout = "scrolling",
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- hl.config({
--   decoration = {
--     -- Use round window corners.
--     rounding = 8,
--
--     -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
--     dim_inactive = true,
--     dim_strength = 0.15,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.

-- Selecting a maximized floating window should reveal it above ordinary windows.
-- Hyprland otherwise keeps previously raised floaters above its fullscreen layer.
hl.on("window.active", function(window)
  if not window or not window.floating or window.fullscreen ~= 1 or not window.workspace then
    return
  end
  for _, other in ipairs(hl.get_workspace_windows(tostring(window.workspace.id))) do
    if other.address ~= window.address and other.floating and not other.pinned
        and (other.fullscreen or 0) == 0 then
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom", window = other }))
    end
  end
end)

-- Hide the focus border while a window is maximized.
hl.window_rule({
  match = { fullscreen_state_internal = 1 },
  border_size = 0,
})
