/*
    SPDX-FileCopyrightText: 2012-2016 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2026 Elegast707

    SPDX-License-Identifier: GPL-2.0-or-later

    Applet root. Everything that imports org.kde.taskmanager lives in
    TaskManagerView.qml, which is loaded at runtime: if that module is missing
    or changed in a Plasma update, this file still loads and shows the error
    instead of an empty widget.
*/

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    readonly property Component viewComponent: Qt.createComponent("TaskManagerView.qml")
    readonly property bool viewFailed: viewComponent.status === Component.Error
    readonly property Item view: viewLoader.item

    // Length the view asks for along the panel; constant while hovering.
    readonly property real wantedLength: view ? view.preferredLength : Kirigami.Units.gridUnit * 2

    preferredRepresentation: fullRepresentation
    // Ignore the panel's margins: more room across the panel to zoom into.
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    Layout.fillWidth: vertical
    Layout.fillHeight: !vertical
    Layout.minimumWidth: vertical ? 0 : Kirigami.Units.gridUnit
    Layout.minimumHeight: vertical ? Kirigami.Units.gridUnit : 0
    Layout.preferredWidth: vertical ? -1 : (viewFailed ? errorLabel.implicitWidth + errorIcon.width : wantedLength)
    Layout.preferredHeight: vertical ? (viewFailed ? Kirigami.Units.gridUnit * 4 : wantedLength) : -1
    Layout.maximumWidth: vertical ? -1 : Layout.preferredWidth
    Layout.maximumHeight: vertical ? Layout.preferredHeight : -1

    Loader {
        id: viewLoader
        anchors.fill: parent
        active: root.viewComponent.status === Component.Ready
        sourceComponent: root.viewComponent
    }

    Component.onCompleted: {
        if (viewFailed) {
            console.warn("parabolictasks: failed to load TaskManagerView.qml:", viewComponent.errorString());
        }
    }

    RowLayout {
        anchors.fill: parent
        visible: root.viewFailed

        Kirigami.Icon {
            id: errorIcon
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            source: "dialog-error"
        }
        PlasmaComponents3.Label {
            id: errorLabel
            Layout.fillWidth: true
            text: i18n("Parabolic Task Manager can't load the org.kde.taskmanager module. See the plasmashell log.")
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }

    // The full error goes into a tooltip so it can be read without the log.
    PlasmaCore.ToolTipArea {
        anchors.fill: parent
        visible: root.viewFailed
        mainText: i18n("Parabolic Task Manager failed to load")
        subText: root.viewFailed ? root.viewComponent.errorString() : ""
    }
}
