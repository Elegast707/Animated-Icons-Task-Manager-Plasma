#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Elegast707
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Installs (or upgrades) the widget for the current user from ./package.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "kpackagetool6 not found. On openSUSE: sudo zypper in kf6-kpackage" >&2
    exit 1
fi

id="$(sed -n 's/.*"Id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' package/metadata.json | head -n1)"
if [[ -z "$id" ]]; then
    echo "Could not read KPlugin.Id from package/metadata.json" >&2
    exit 1
fi

if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qxF "$id"; then
    echo "Upgrading $id ..."
    kpackagetool6 -t Plasma/Applet -u package/
else
    echo "Installing $id ..."
    kpackagetool6 -t Plasma/Applet -i package/
fi

cat <<MSG

Done. If the widget was already on a panel, restart plasmashell to load the new code:
    systemctl --user restart plasma-plasmashell
Then add/check "Parabolic Task Manager" via the panel's "Add Widgets..." dialog.
MSG
