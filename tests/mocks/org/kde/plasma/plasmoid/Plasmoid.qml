// SPDX-FileCopyrightText: 2026 Elegast707
// SPDX-License-Identifier: GPL-2.0-or-later
// Test-only stand-in for the real KDE module. Not shipped in the package.
pragma Singleton
import QtQuick

QtObject {
    property int formFactor: 2      // Types.Horizontal
    property int location: 4        // Types.BottomEdge
    property int immutability: 1    // Types.Mutable
    property int status: 0
    property QtObject containment: QtObject {
        property rect screenGeometry: Qt.rect(0, 0, 1920, 1080)
    }
    property QtObject configuration: QtObject {
        property bool zoomEnabled: true
        property real maxZoom: 1.6
        property real zoomSpread: 2.5
        property int animationDuration: 0
        property int iconSize: 44
        property int layoutMode: 0
        property bool limitZoomToPanel: true
        property int spacing: 4
        property var launchers: []
        property bool showOnlyCurrentScreen: false
        property bool showOnlyCurrentDesktop: true
        property bool showOnlyCurrentActivity: true
        property int groupingStrategy: 1
        property var groupingAppIdBlacklist: []
        property var groupingLauncherUrlBlacklist: []
        property int sortingStrategy: 1
        property bool minimizeActiveTaskOnClick: true
        property bool unhideOnAttention: true
    }
    function internalAction(name) { return null; }
    function contextualActionsAboutToShow() {}
}
