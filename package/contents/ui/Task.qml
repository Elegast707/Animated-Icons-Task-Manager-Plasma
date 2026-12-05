/*
    SPDX-FileCopyrightText: 2012-2013 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2024 Nate Graham <nate@kde.org>
    SPDX-FileCopyrightText: 2026 Elegast707

    SPDX-License-Identifier: GPL-2.0-or-later

    One task (launcher, window or window group). Input handling adapted from
    plasma-desktop v6.8.3 applets/taskmanager/qml/Task.qml.

    The delegate's own geometry is a fixed slot that never changes during hover
    ("Icons overlap" mode). Only zoomBox.scale and the delegate's z change.
*/

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

import "code/Zoom.js" as Zoom

PlasmaCore.ToolTipArea {
    id: task

    required property var model
    required property int index
    required property Item tasksView

    readonly property real centre: (index + 0.5) * tasksView.step
    readonly property real zoom: Zoom.scaleAt(centre, tasksView.cursor, tasksView.step,
                                              tasksView.maxZoom, tasksView.spread, tasksView.hoverAmount)
    readonly property bool isDragged: tasksView.dragSource === task
    property QtObject contextMenu: null

    // Fixed slot.
    x: tasksView.vertical ? 0 : tasksView.rowStart + index * tasksView.step
    y: tasksView.vertical ? tasksView.rowStart + index * tasksView.step : 0
    width: tasksView.vertical ? tasksView.width : tasksView.step
    height: tasksView.vertical ? tasksView.step : tasksView.height
    // Bigger icons draw on top of their neighbours.
    z: zoom

    // Simple text tooltip for now; window thumbnails come in a later PR.
    mainText: model.display ?? ""
    subText: model.IsLauncher ? (model.GenericName ?? "") : ""
    location: Plasmoid.location
    active: tasksView.dragSource === null && contextMenu === null

    Accessible.name: model.display ?? ""
    Accessible.role: Accessible.Button
    Accessible.onPressAction: tasksView.activate(task, Qt.NoModifier)

    function modelIndex(): var {
        return tasksView.taskModel.makeModelIndex(index);
    }

    function publishGeometry(): void {
        if (model.IsLauncher || model.IsStartup || !task.Window.window) {
            return;
        }
        const topLeft = task.mapToGlobal(0, 0);
        tasksView.taskModel.requestPublishDelegateGeometry(modelIndex(),
            Qt.rect(topLeft.x, topLeft.y, width, height), task);
    }

    function showContextMenu(): void {
        hideImmediately();
        const component = Qt.createComponent("ContextMenu.qml");
        if (component.status !== Component.Ready) {
            console.warn("parabolictasks: context menu failed to load:", component.errorString());
            return;
        }
        contextMenu = component.createObject(task, {
            visualParent: task,
            modelIndex: modelIndex(),
            view: tasksView,
        });
        component.destroy();
        // The menu destroys itself when closed; both references then
        // become null automatically.
        tasksView.openMenu = contextMenu;
        contextMenu.show();
    }

    onIndexChanged: hideToolTip()
    onIsDraggedChanged: if (!isDragged) geometryTimer.restart()

    Timer {
        id: geometryTimer
        interval: 200
        running: true
        onTriggered: task.publishGeometry()
    }
    Connections {
        target: task.model
        ignoreUnknownSignals: true
        function onIsWindowChanged(): void {
            geometryTimer.restart();
        }
    }

    // ---- The zoomed icon ------------------------------------------------------
    Item {
        id: zoomBox

        // Rendered at full zoom size and scaled *down*, so it never blurs.
        readonly property real full: task.tasksView.iconSize * task.tasksView.maxZoom
        width: full
        height: full

        x: {
            switch (task.tasksView.edge) {
            case "left": return task.tasksView.edgeRoom;
            case "right": return task.width - task.tasksView.edgeRoom - full;
            default: return (task.width - full) / 2;
            }
        }
        y: {
            switch (task.tasksView.edge) {
            case "top": return task.tasksView.edgeRoom;
            case "bottom": return task.height - task.tasksView.edgeRoom - full;
            default: return (task.height - full) / 2;
            }
        }

        transformOrigin: task.tasksView.growOrigin
        scale: task.zoom / task.tasksView.maxZoom

        Kirigami.Icon {
            anchors.fill: parent
            source: task.model.decoration
            active: task.containsMouse
            roundToIconSize: false
            opacity: task.isDragged ? 0.6 : (task.model.IsStartup ? 0.5 : 1)
        }
    }

    // ---- Running / active indicators (fixed, between icon and screen edge) --
    Grid {
        id: indicators

        readonly property int dots: task.model.IsLauncher ? 0
            : (task.model.IsGroupParent ? Math.min(task.model.ChildCount, 3) : 1)
        readonly property color dotColor: {
            if (task.model.IsDemandingAttention) {
                return Kirigami.Theme.negativeTextColor;
            }
            if (task.model.IsActive) {
                return Kirigami.Theme.highlightColor;
            }
            return Kirigami.Theme.textColor;
        }

        visible: dots > 0
        rows: task.tasksView.vertical ? dots : 1
        columns: task.tasksView.vertical ? 1 : dots
        spacing: task.tasksView.dotSize

        x: {
            switch (task.tasksView.edge) {
            case "left": return task.tasksView.indicatorMargin;
            case "right": return task.width - task.tasksView.indicatorMargin - width;
            default: return (task.width - width) / 2;
            }
        }
        y: {
            switch (task.tasksView.edge) {
            case "top": return task.tasksView.indicatorMargin;
            case "bottom": return task.height - task.tasksView.indicatorMargin - height;
            default: return (task.height - height) / 2;
            }
        }

        Repeater {
            model: indicators.dots
            delegate: Rectangle {
                width: task.tasksView.dotSize
                height: task.tasksView.dotSize
                radius: width / 2
                color: indicators.dotColor
                opacity: task.model.IsActive || task.model.IsDemandingAttention ? 1
                    : (task.model.IsMinimized ? 0.4 : 0.7)
            }
        }
    }

    // ---- Input -------------------------------------------------------------------
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: (eventPoint, button) => {
            task.hideToolTip();
            task.tasksView.activate(task, point.modifiers);
        }
    }

    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: task.tasksView.taskModel.requestNewInstance(task.modelIndex())
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        onPressedChanged: if (pressed) contextMenuTimer.start()
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton
        acceptedDevices: PointerDevice.TouchScreen | PointerDevice.Stylus
        onLongPressed: task.showContextMenu()
    }

    // Open the menu after the press event is done (as stock does).
    Timer {
        id: contextMenuTimer
        interval: 0
        onTriggered: task.showContextMenu()
    }

    DragHandler {
        id: dragHandler
        target: null
        acceptedButtons: Qt.LeftButton
        enabled: task.tasksView.canEditLaunchers()

        onActiveChanged: {
            if (active) {
                task.hideImmediately();
                task.tasksView.dragSource = task;
            } else if (task.tasksView.dragSource === task) {
                task.tasksView.dragFinished();
            }
        }
        onCentroidChanged: {
            if (active) {
                task.tasksView.dragMoved(task, centroid.scenePosition);
            }
        }
    }
}
