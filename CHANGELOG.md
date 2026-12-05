# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project uses [Semantic Versioning](https://semver.org/).
The version number lives in `package/metadata.json` (`KPlugin.Version`).

## [Unreleased]

## [0.1.0]

### Added
- Working icons-only task manager using only the public `org.kde.taskmanager` module:
  pinned launchers, running windows and window groups, click to activate/minimize
  (click on a group cycles its windows), Shift+click or middle-click for a new instance,
  drag to reorder, drop `.desktop` files to pin and drop files on a task to open them.
- Parabolic hover zoom ("Icons overlap" mode): raised-cosine falloff based on the
  distance from the cursor, follows the cursor continuously, eases in/out on enter/leave.
  Only `scale`/`z` change while hovering; icons are rendered at full size and scaled down
  so they stay sharp.
- Running/active/minimized/attention indicator dots, up to 3 for window groups.
- Minimal context menu: open new window, pin/unpin, minimize, maximize, configure, close.
- Text tooltips (app name).
- "Zoom" settings page: enable, maximum zoom, spread, animation duration, icon size,
  spacing, "keep zoomed icons inside the panel".
- Readable error (and log line) instead of a blank widget if `org.kde.taskmanager`
  can't be loaded.
- QML tests: unit tests for the zoom maths, and an integration test that runs the real
  view against mock KDE modules with simulated hover/click/drag (run in CI).

### Not yet
- "Dock widens" mode (shown but disabled in settings), full context menu,
  window thumbnails, filter/grouping/sorting settings UI, vertical panel testing.

## [0.0.1]

### Added
- Repository scaffolding: KPackage skeleton (`io.github.elegast707.parabolictasks`), install/uninstall
  scripts, README, GPL-2.0-or-later license, issue and PR templates.
- Placeholder widget that checks whether the public `org.kde.taskmanager` QML module loads.
- CI: `metadata.json` validation, shellcheck and `qmllint` (only syntax errors fail).
- Release workflow: pushing a tag `vX.Y.Z` builds `io.github.elegast707.parabolictasks-X.Y.Z.plasmoid`
  and attaches it to a GitHub Release.
- `docs/DESIGN.md`: zoom formula, layout modes, modules used.
