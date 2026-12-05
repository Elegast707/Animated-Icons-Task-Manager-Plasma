# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project uses [Semantic Versioning](https://semver.org/).
The version number lives in `package/metadata.json` (`KPlugin.Version`).

## [Unreleased]

## [0.0.1]

### Added
- Repository scaffolding: KPackage skeleton (`io.github.elegast707.parabolictasks`), install/uninstall
  scripts, README, GPL-2.0-or-later license, issue and PR templates.
- Placeholder widget that checks whether the public `org.kde.taskmanager` QML module loads.
- CI: `metadata.json` validation, shellcheck and `qmllint` (only syntax errors fail).
- Release workflow: pushing a tag `vX.Y.Z` builds `io.github.elegast707.parabolictasks-X.Y.Z.plasmoid`
  and attaches it to a GitHub Release.
- `docs/DESIGN.md`: zoom formula, layout modes, modules used.
