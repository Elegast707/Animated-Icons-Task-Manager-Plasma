#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Elegast707
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Removes the widget for the current user. Remove it from your panels first.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

id="$(sed -n 's/.*"Id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' package/metadata.json | head -n1)"
if [[ -z "$id" ]]; then
    echo "Could not read KPlugin.Id from package/metadata.json" >&2
    exit 1
fi

if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qxF "$id"; then
    kpackagetool6 -t Plasma/Applet -r "$id"
    echo "Removed $id. Restart plasmashell: systemctl --user restart plasma-plasmashell"
else
    echo "$id is not installed."
fi
