# My Omarchy configuration

Personal desktop customizations for [Omarchy](https://omarchy.org/), saved for
reference and for setting up another laptop.

## What this setup changes

- A 44-pixel bottom bar with centered, double-size app launchers. Each launcher's
  icon grows smoothly as the pointer approaches, up to 50%, and shrinks
  as it moves away. The standalone dock is disabled, and its pin list
  supplies the bar launchers. Clicking a pinned app brings an existing window
  forward or restores it to the current workspace. Restored ordinary floating
  windows open maximized. The pointer moves inside the selected floating window
  to keep focus there. If no matching window is open, the launcher starts the
  app. Use `omarchy dock pin <desktop-id>` and
  `omarchy dock unpin <desktop-id>` to update the list. WhatsApp is pinned.
- Super + Space → Apps opens the searchable application list. Super + Alt +
  Space opens the list directly.
- Workspace numbers and hover-revealed system indicators sit on the left.
  Display, Bluetooth, and Agents are in the tray drawer. The center has the
  regular clock and the weather widget.
- Click the weather icon for current conditions, a scrollable hourly forecast
  for the rest of the day, and the next few days. The panel has a deeper sky-blue
  background with yellow suns and solid white clouds.
- Omarchy’s Floating workspace layout provides window controls. Each open window
  appears after the workspace numbers on the bottom bar. The active window is
  underlined and minimized windows are dimmed. Click an icon to focus a window
  or restore it to the current workspace. The dock plugin is disabled,
  with dock visibility set to `hidden` internally so Omarchy's minimize button
  still works.
- New app windows open maximized. Dialogs and apps with their own floating
  rules keep their usual size.
- A maximized floating window comes forward when selected and its focus border
  is hidden. Super + middle-click closes the focused window.
- Traditional mouse wheel scrolling and natural (inverted) touchpad scrolling.
- Voxtype dictation shortcuts, including Right Alt, when Voxtype is configured.
- Terminal preferences for Alacritty, Ghostty, Foot, and Kitty. Foot uses a
  Selenized Black color scheme with a black background.

## Compatibility

Captured on Omarchy **4.6.0-1**, Hyprland **0.57.2**, on December 6, 2026.
Start with a working Omarchy installation using Lua-based Hyprland configuration
and its Quickshell bar. Omarchy supplies the window controls for this snapshot
through its Floating layout.

## Install on another laptop

```bash
git clone https://github.com/scruff2/omarchy-config.git
cd omarchy-config
./install.py                 # preview the selected files
./install.py --apply         # back up and install the selected files
```

Run as your normal desktop user. The installer backs up each destination and
records which files it creates so they can be removed during restoration.

```bash
hyprctl reload
hyprctl configerrors
omarchy restart shell
omarchy theme set "White"
```

Install any missing apps separately. Launchers appear when their desktop IDs are
installed. In particular, recreate the X and WhatsApp web apps and install Claude if you want
those pins to appear. Use Omarchy's Floating layout on workspaces where you want
its title bars. The weather panel uses the new laptop's configured location or
auto-detection. Check the bar, weather, window controls, shortcuts, and terminals
after reloading.

## Aranet4 indoor temperature

The user-owned `mark.weather` plugin extends Omarchy's weather popup. Click the
cloud icon to show the indoor Fahrenheit reading above the outdoor weather.
Hover over the indoor reading for Celsius, humidity, CO₂, battery percentage,
and the last reception time. The row disappears silently if a refresh fails or
the received data becomes stale, and returns after a successful refresh.

The reader listens for Bluetooth LE advertisements for up to 30 seconds every
15 minutes. It does not connect, pair, request a measurement, or change the
sensor's own measurement interval. The sensor must have **Smart Home
integrations** enabled so advertisements include readings. Bluetooth must be
powered on and the sensor in range. This implementation supports Aranet4.

Dependencies on Arch/Omarchy are `bluez`, `python-dbus`, and `python-gobject`,
in addition to the existing Quickshell installation. If missing, install with
`omarchy pkg add bluez python-dbus python-gobject`.

Set `ARANET_ADDRESS` in your desktop session environment to the sensor's
Bluetooth address and restart the shell. Find the address with
`bluetoothctl devices`. The indoor row appears after a successful reading.
Runtime readings and refresh locks stay under `~/.cache/aranet-bar/`.

The installer includes the weather plugin automatically and backs it up like
other configuration files. Restart with `omarchy restart shell` after installation:
changes to nested popup components may remain cached until the shell restarts.
This popup was visually verified on the source laptop with a live Aranet4 reading.

The copied weather base (`BarWidget.qml`, `Panel.qml`, and `Model.js`) comes from
the installed Omarchy 4.0.6-1 shell, with the popup extended to include
`IndoorTemperature.qml`. Keep the clone reviewed against upstream weather changes
when updating Omarchy. Advertisement decoding follows the
[Aranet4-Python implementation](https://github.com/Anrijs/Aranet4-Python).

## Monitor layout

Monitor settings are **not installed by default**. Keep the new laptop's working
`~/.config/hypr/monitors.lua`. The original layout is saved in
`hardware/monitors.lua`: an HDMI display above the laptop display, with different
scaling on each. Review and adapt output names, scaling, and positions before
using `./install.py --apply --monitors`.

## Optional fingerprint reader

The source laptop's **Validity 138a:0097** reader works with a local adaptation
of existing userspace drivers. Source, licenses, an Arch package recipe,
access-control tests, setup instructions, and rollback steps are saved under
[hardware/fingerprint](hardware/fingerprint/README.md). Installation is a
separate administrator action; the desktop installer does not enable it.
Fingerprint templates, pairing material, calibration, firmware downloads, and
private system backups are excluded. Enroll and verify fingers locally on each
laptop before enabling login.

## Optional sudo timeout preference

The proposed 60-minute sudo authentication cache shared across terminals is
saved under [system/sudo](system/sudo/README.md). It is not applied to the source
laptop and is not installed by `install.py`; applying this system policy requires
separate approval and validation.

## Restore

The installer prints a backup path under
`~/.local/state/omarchy-config/backups/`. To undo an installation:

```bash
./install.py --apply --restore /path/to/the/printed/backup
```

Log out and back in, reload Hyprland, check configuration errors, and restart the
shell. Backups contain your previous local configuration; keep them private.

## Themes and scope

This repository preserves selected layout and configuration preferences.
Install apps and configure browser profiles, credentials, dictation models,
sensor addresses, and fingerprint enrollment on each laptop. The source
laptop uses Omarchy's White theme. Omarchy manages generated theme files.

## Maintain this repository

After changing a preference, copy only the relevant reviewed file into `config/`,
inspect `git diff`, update this explanation, and commit/push. Do not copy your
entire home directory or `.config` directory. Exclude credentials, private URLs,
personal screenshots, generated runtime state, and backup files.

The main Hyprland file still loads Omarchy defaults first, so package defaults
can improve independently. After Omarchy updates, check this setup before
reapplying it, especially the custom weather and app-launcher widgets.
