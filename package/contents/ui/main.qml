/*
    SPDX-FileCopyrightText: 2026 Elegast707
    SPDX-License-Identifier: GPL-2.0-or-later

    Scaffolding build: only verifies that the widget installs and that the
    public org.kde.taskmanager QML module can be loaded. The real task
    manager arrives in the MVP pull request.
*/

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    // Try to instantiate a TasksModel from the public module. Done at runtime
    // so that a missing or renamed module produces a readable message instead
    // of a blank widget.
    readonly property string moduleError: {
        try {
            const probe = Qt.createQmlObject(
                "import org.kde.taskmanager as TaskManager\nTaskManager.TasksModel {}",
                root, "moduleProbe");
            probe.destroy();
            return "";
        } catch (e) {
            const msg = (e.qmlErrors && e.qmlErrors.length)
                ? e.qmlErrors.map(err => err.message).join("; ")
                : String(e);
            console.warn("parabolictasks: cannot load org.kde.taskmanager:", msg);
            return msg;
        }
    }

    preferredRepresentation: fullRepresentation

    fullRepresentation: RowLayout {
        Layout.minimumWidth: Kirigami.Units.iconSizes.medium
        Layout.minimumHeight: Kirigami.Units.iconSizes.medium

        Kirigami.Icon {
            Layout.fillHeight: true
            Layout.preferredWidth: height
            source: root.moduleError === "" ? "dialog-ok" : "dialog-error"
        }

        PlasmaComponents3.Label {
            text: root.moduleError === ""
                ? "org.kde.taskmanager OK"
                : "org.kde.taskmanager missing: " + root.moduleError
        }
    }
}
