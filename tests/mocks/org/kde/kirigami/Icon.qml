// SPDX-FileCopyrightText: 2026 Elegast707
// SPDX-License-Identifier: GPL-2.0-or-later
// Test-only stand-in for the real KDE module. Not shipped in the package.
import QtQuick

// Draws a coloured rounded square with the icon name's initial, so
// screenshots show which task is which.
Rectangle {
    property var source
    property bool active
    property bool roundToIconSize
    readonly property string name: String(source)
    radius: width * 0.2
    color: Qt.hsla((name.split("").reduce((a, c) => a + c.charCodeAt(0), 0) % 360) / 360, 0.55, active ? 0.6 : 0.5, 1)
    border.color: Qt.darker(color, 1.4)
    border.width: Math.max(1, width / 40)
    Text {
        anchors.centerIn: parent
        text: parent.name.charAt(0).toUpperCase()
        color: "white"
        font.pixelSize: parent.height * 0.5
        font.bold: true
    }
}
