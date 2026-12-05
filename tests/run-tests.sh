#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Elegast707
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Runs the QML unit tests (zoom maths) and the integration test (the real
# TaskManagerView.qml/Task.qml against mock KDE modules in tests/mocks).
# Needs qmltestrunner + QtQuick/QtTest QML modules; works headless.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."

RUNNER="${QMLTESTRUNNER:-}"
if [[ -z "$RUNNER" ]]; then
    for candidate in qmltestrunner6 qmltestrunner /usr/lib/qt6/bin/qmltestrunner /usr/lib64/qt6/bin/qmltestrunner; do
        if command -v "$candidate" >/dev/null 2>&1; then
            RUNNER="$candidate"
            break
        fi
    done
fi
if [[ -z "$RUNNER" ]]; then
    echo "qmltestrunner not found" >&2
    exit 1
fi

mkdir -p build/screenshots
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}"

"$RUNNER" -input tests/tst_zoom.qml
"$RUNNER" -import tests/mocks -input tests/tst_view.qml
echo "Screenshots (mock icons): build/screenshots/"
