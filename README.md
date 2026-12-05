# Parabolic Task Manager for Plasma

A KDE Plasma 6 panel widget that works like the stock **Icons-Only Task Manager** and adds
**macOS-style parabolic zoom** on hover. The icon under the cursor grows the most and its
neighbours grow less with a smooth falloff that follows the cursor continuously.

![Demo](docs/demo.gif)
<!-- TODO: record docs/demo.gif once the MVP works -->

> **Status:** early development (0.1.0). Working: launchers, running windows, parabolic zoom in
> "Icons overlap" mode, a minimal context menu. Coming: "Dock widens" mode, full context menu,
> thumbnails, more settings, tested vertical panels. See [`docs/DESIGN.md`](docs/DESIGN.md) for
> how it works.

Plugin ID: `io.github.elegast707.parabolictasks`. It installs **next to** the stock task manager and
doesn't replace it.

## Install

### From a release (recommended)

Download `io.github.elegast707.parabolictasks-<version>.plasmoid` from the
[Releases page](https://github.com/Elegast707/Animated-Icons-Task-Manager-Plasma/releases), then:

```bash
kpackagetool6 -t Plasma/Applet -i io.github.elegast707.parabolictasks-<version>.plasmoid
```

To upgrade an existing install, use `-u` instead of `-i`. Then right-click your panel →
**Add or Manage Widgets…** → search for **Parabolic Task Manager**. Or right-click the stock task
manager → **Show Alternatives…**.

### From source

```bash
git clone https://github.com/Elegast707/Animated-Icons-Task-Manager-Plasma.git
cd Animated-Icons-Task-Manager-Plasma
./install.sh        # installs, or upgrades if already installed
```

`install.sh` runs `kpackagetool6 -t Plasma/Applet -i package/`, or `-u` if it's already installed.
Nothing needs to be compiled. To remove it, take it off your panels first, then run `./uninstall.sh`.

## Recommended panel setup

A Plasma panel can't draw outside its own window on Wayland. So the zoomed icons have to fit
**inside** the panel, and the base icon size must be smaller than the panel thickness.

- **Panel thickness** ≥ icon size × max zoom + a few pixels. Example: an **80 px** panel with
  **44 px** icons at 1.6× (44 × 1.6 ≈ 70 px).
- **Icons overlap** mode (default): the widget keeps a fixed length plus a small padding at each end,
  so the end icons aren't cut off. Works with any panel width mode.
- **Dock widens** mode: the widget reserves extra length up front so the row can grow while you hover,
  without the panel resizing (and re-centring) under your cursor. With default settings that's about
  33 px at each end, which you'll see as empty space when not hovering. Works well with a centred
  "Fit content" panel.

_(Details and screenshots will follow with the corresponding PRs.)_

## Settings

| Setting | Default | Meaning |
|---|---|---|
| Enable zoom | on | Turns the hover zoom on or off. |
| Maximum zoom | 1.6 | Size of the icon directly under the cursor (1.0–2.5×). |
| Zoom spread | 2.5 | How far the zoom reaches, in icon widths, from the cursor. |
| Animation duration | 150 ms | How fast the zoom eases in on enter and out on leave. |
| Icon size | 44 px | Base (unzoomed) icon size. Keep it below the panel thickness. |
| Spacing | 4 px | Gap between icons. |
| Keep zoomed icons inside the panel | on | Lowers the zoom (and if needed the icon size) so a zoomed icon always fits in the panel's thickness. Turn off to see what happens on your panel. |
| Zoom layout mode | Icons overlap | **Icons overlap**: fixed row, icons scale in place and overlap. **Dock widens** _(next version)_: icons push each other apart, row grows around the cursor. |

Plus the useful stock options: show only tasks from the current desktop/screen/activity, grouping,
sort mode. They already work with the stock defaults (current desktop and activity only, grouped
by app, manual sorting); their settings page comes in a later PR.

### Mouse

| Action | Result |
|---|---|
| Left click | Start a launcher, activate a window, or minimize it if it's already active. On a group, cycle through its windows. |
| Middle click / Shift + left click | Open a new instance. |
| Right click | Context menu: Open New Window, Pin/Unpin, Minimize, Maximize, Configure, Close. |
| Drag an icon | Reorder (manual sorting). Pinned launchers keep the new order. |
| Drop a `.desktop` file | Pin it as a launcher. |
| Drop other files on an icon | Open them with that application. |

## Testing and debugging

Restart plasmashell after installing or upgrading:

```bash
systemctl --user restart plasma-plasmashell
```

Follow the plasmashell log live:

```bash
journalctl --user -f -t plasmashell
```

Only this widget's messages (they're prefixed with `parabolictasks`, plus QML errors that name its files):

```bash
journalctl --user -b -t plasmashell --no-pager | grep -iE 'parabolictasks|qml' | tail -n 50
```

Or run plasmashell in a terminal to see QML errors directly (Ctrl+C, then
`systemctl --user start plasma-plasmashell` to go back to normal):

```bash
plasmashell --replace
```

### Automated tests

`tests/run-tests.sh` runs the zoom maths unit tests and an integration test that loads the real
`TaskManagerView.qml` and `Task.qml` against small mock versions of the KDE modules
(`tests/mocks/`, test-only, not installed), with simulated hover, clicks and drags. It needs
`qmltestrunner` (on Tumbleweed, find the package with `zypper se --provides qmltestrunner`) and runs headless.
CI runs it on every PR. Screenshots of a few hover states end up in `build/screenshots/`.

## Known limitations

- Zoomed icons can't extend past the panel (Wayland clipping, see above).
- 0.1.0: only "Icons overlap" mode; horizontal panels are the tested case (vertical panels use the
  same code but are untested); tooltips show the app name only.
- Context menu: no jump lists, "Places" or "Recent documents". In the stock applet those come from
  C++ code that is compiled into the stock applet itself, and this widget is pure QML.
- Uses the public `org.kde.taskmanager` QML module, which KDE doesn't guarantee to be stable for
  third-party widgets. If a Plasma update breaks it, the widget shows an error message; please
  [open an issue](https://github.com/Elegast707/Animated-Icons-Task-Manager-Plasma/issues).
- No private Plasma QML modules are used.

## Tested on

| Plasma | Qt | Session | Distribution |
|---|---|---|---|
| 6.8.3 | 6.12.1 | Wayland | openSUSE Tumbleweed |

## Credits

Based on the Task Manager applet from KDE's
[plasma-desktop](https://invent.kde.org/plasma/plasma-desktop/-/tree/v6.8.3/applets/taskmanager)
(tag v6.8.3) by Eike Hein, Kai Uwe Broulik, Nate Graham and the other KDE contributors.
Window data comes from `libtaskmanager` in
[plasma-workspace](https://invent.kde.org/plasma/plasma-workspace/-/tree/v6.8.3/libtaskmanager).
Files that reuse their code keep the original copyright lines.

## License

GPL-2.0-or-later. See [LICENSE](LICENSE).
