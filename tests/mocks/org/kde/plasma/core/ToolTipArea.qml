// SPDX-FileCopyrightText: 2026 Elegast707
// SPDX-License-Identifier: GPL-2.0-or-later
// Test-only stand-in for the real KDE module. Not shipped in the package.
import QtQuick

Item {
    property string mainText
    property string subText
    property int location
    property bool active: true
    readonly property bool containsMouse: hh.hovered
    function hideToolTip() {}
    function hideImmediately() {}
    HoverHandler { id: hh }
}
