// SPDX-FileCopyrightText: 2026 Elegast707
// SPDX-License-Identifier: GPL-2.0-or-later
// Test-only stand-in for the real KDE module. Not shipped in the package.
pragma Singleton
import QtQuick
QtObject {
    readonly property color textColor: "#fcfcfc"
    readonly property color highlightColor: "#3daee9"
    readonly property color negativeTextColor: "#da4453"
}
