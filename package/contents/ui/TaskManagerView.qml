/*
    SPDX-FileCopyrightText: 2012-2016 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2026 Elegast707

    SPDX-License-Identifier: GPL-2.0-or-later

    Task list with parabolic hover zoom ("Icons overlap" mode).
    TasksModel setup adapted from plasma-desktop v6.8.3
    applets/taskmanager/qml/main.qml. See docs/DESIGN.md for the maths.
*/

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

import "code/Zoom.js" as Zoom
import "code/TaskTools.js" as TaskTools

Item {
    id: view

    // ---- Orientation -------------------------------------------------------
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    // Which screen edge the panel sits on; icons grow away from it.
    readonly property string edge: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge:
            return vertical ? "left" : "top";
        case PlasmaCore.Types.LeftEdge:
            return "left";
        case PlasmaCore.Types.RightEdge:
            return "right";
        default:
            return vertical ? "left" : "bottom";
        }
    }
    readonly property int growOrigin: {
        switch (edge) {
        case "top": return Item.Top;
        case "left": return Item.Left;
        case "right": return Item.Right;
        default: return Item.Bottom;
        }
    }

    // ---- Metrics (§5, §6, §8 of docs/DESIGN.md) ----------------------------
    readonly property int count: taskRepeater.count
    readonly property real thickness: vertical ? width : height
    readonly property real length: vertical ? height : width

    readonly property int dotSize: Math.max(3, Math.round(Plasmoid.configuration.iconSize / 14))
    readonly property int indicatorMargin: 2
    readonly property real indicatorRoom: dotSize + 2 * indicatorMargin
    // Room across the panel for a (zoomed) icon: keep 2px off the far edge.
    readonly property real roomAcross: Math.max(1, thickness - indicatorRoom - 2)

    readonly property real configuredMaxZoom: Plasmoid.configuration.zoomEnabled ? Plasmoid.configuration.maxZoom : 1
    // Base size, limited by the panel thickness only (never by our own
    // length, which would be a layout loop).
    readonly property real thickIconSize: Math.min(Plasmoid.configuration.iconSize, roomAcross)
    readonly property real maxZoom: Plasmoid.configuration.limitZoomToPanel
        ? Zoom.fitZoom(thickIconSize, configuredMaxZoom, roomAcross)
        : configuredMaxZoom
    readonly property real spread: Plasmoid.configuration.zoomSpread

    // What we ask the panel for. Depends on settings and task count only,
    // so it's constant while hovering.
    readonly property real preferredLength: count === 0
        ? Kirigami.Units.gridUnit
        : Math.ceil(count * (thickIconSize + Plasmoid.configuration.spacing)
                    + 2 * Zoom.endPadding(thickIconSize, maxZoom))

    // If the panel gives us less than we asked for, shrink everything.
    readonly property real lengthFit: length > 0 && preferredLength > length ? length / preferredLength : 1
    readonly property real iconSize: thickIconSize * lengthFit
    readonly property real step: (thickIconSize + Plasmoid.configuration.spacing) * lengthFit
    readonly property real rowLength: count * step
    readonly property real rowStart: (length - rowLength) / 2
    // Distance from the screen edge to the icon's base. Centres the fully
    // zoomed icon when the panel is thick enough.
    readonly property real edgeRoom: Math.max(indicatorRoom, (thickness - iconSize * maxZoom) / 2)

    // ---- Hover state (§3, §4) ----------------------------------------------
    // Cursor position along the row, relative to rowStart. Only written while
    // hovering, so the curve shrinks in place on leave instead of snapping.
    property real cursor: 0
    property Item dragSource: null
    property QtObject openMenu: null

    readonly property bool zoomActive: Plasmoid.configuration.zoomEnabled
        && (hover.hovered || dragSource !== null)
        && openMenu === null
    property real hoverAmount: zoomActive ? 1 : 0
    Behavior on hoverAmount {
        NumberAnimation {
            duration: Plasmoid.configuration.animationDuration
            easing.type: Easing.OutCubic
        }
    }

    function axisPos(pos: point): real {
        return vertical ? pos.y : pos.x;
    }

    function rowCoord(viewAxisPos: real): real {
        return Zoom.clamp(viewAxisPos - rowStart, 0, rowLength);
    }

    HoverHandler {
        id: hover
    }

    Binding {
        target: view
        property: "cursor"
        when: hover.hovered && view.dragSource === null
        value: view.rowCoord(view.axisPos(hover.point.position))
        restoreMode: Binding.RestoreNone
    }

    // ---- Model ---------------------------------------------------------------
    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.TasksModel {
        id: tasksModel

        screenGeometry: Plasmoid.containment.screenGeometry
        activity: activityInfo.currentActivity

        filterByCurrentVirtualDesktop: Plasmoid.configuration.showOnlyCurrentDesktop
        filterByScreen: Plasmoid.configuration.showOnlyCurrentScreen
        filterByActivity: Plasmoid.configuration.showOnlyCurrentActivity

        // Icons-only behaviour, as in the stock "Icons-Only Task Manager".
        hideActivatedLaunchers: true
        separateLaunchers: true
        launchInPlace: Plasmoid.configuration.sortingStrategy === 1
        sortMode: sortModeEnumValue(Plasmoid.configuration.sortingStrategy)

        groupMode: Plasmoid.configuration.groupingStrategy === 0
            ? TaskManager.TasksModel.GroupDisabled : TaskManager.TasksModel.GroupApplications
        groupInline: false
        groupingWindowTasksThreshold: -1

        // Model <-> config sync. The equality checks stop a ping-pong between
        // the two (each side notifies on every write).
        onLauncherListChanged: view.syncList(Plasmoid.configuration, "launchers", launcherList)
        onGroupingAppIdBlacklistChanged: view.syncList(Plasmoid.configuration, "groupingAppIdBlacklist", groupingAppIdBlacklist)
        onGroupingLauncherUrlBlacklistChanged: view.syncList(Plasmoid.configuration, "groupingLauncherUrlBlacklist", groupingLauncherUrlBlacklist)

        function sortModeEnumValue(index: int): int {
            switch (index) {
            case 0: return TaskManager.TasksModel.SortDisabled;
            case 1: return TaskManager.TasksModel.SortManual;
            case 2: return TaskManager.TasksModel.SortAlpha;
            case 3: return TaskManager.TasksModel.SortVirtualDesktop;
            case 4: return TaskManager.TasksModel.SortActivity;
            default: return TaskManager.TasksModel.SortDisabled;
            }
        }

        Component.onCompleted: {
            launcherList = Plasmoid.configuration.launchers;
            groupingAppIdBlacklist = Plasmoid.configuration.groupingAppIdBlacklist;
            groupingLauncherUrlBlacklist = Plasmoid.configuration.groupingLauncherUrlBlacklist;
            // Hook up the view only after the above churn is done (as stock does).
            taskRepeater.model = tasksModel;
        }
    }

    Connections {
        target: Plasmoid.configuration

        function onLaunchersChanged(): void {
            view.syncList(tasksModel, "launcherList", Plasmoid.configuration.launchers);
        }
        function onGroupingAppIdBlacklistChanged(): void {
            view.syncList(tasksModel, "groupingAppIdBlacklist", Plasmoid.configuration.groupingAppIdBlacklist);
        }
        function onGroupingLauncherUrlBlacklistChanged(): void {
            view.syncList(tasksModel, "groupingLauncherUrlBlacklist", Plasmoid.configuration.groupingLauncherUrlBlacklist);
        }
    }

    function syncList(target: QtObject, property: string, value: var): void {
        const current = target[property] ?? [];
        const next = value ?? [];
        if (current.length === next.length && Array.from(next).every((v, i) => String(v) === String(current[i]))) {
            return;
        }
        target[property] = next;
    }

    Binding {
        target: Plasmoid
        property: "status"
        value: tasksModel.anyTaskDemandsAttention && Plasmoid.configuration.unhideOnAttention
            ? PlasmaCore.Types.NeedsAttentionStatus : PlasmaCore.Types.PassiveStatus
        restoreMode: Binding.RestoreBinding
    }

    // ---- Actions used by delegates and the context menu -------------------
    readonly property TaskManager.TasksModel taskModel: tasksModel
    readonly property TaskManager.ActivityInfo activities: activityInfo

    function activate(task: Item, modifiers: int): void {
        TaskTools.activateTask(tasksModel, task.index, task.model, modifiers,
                               Plasmoid.configuration.minimizeActiveTaskOnClick);
    }

    function taskAt(viewAxisPos: real): Item {
        if (step <= 0) {
            return null;
        }
        const i = Math.floor((viewAxisPos - rowStart) / step);
        return i >= 0 && i < count ? taskRepeater.itemAt(i) : null;
    }

    function canEditLaunchers(): bool {
        return Plasmoid.immutability !== PlasmaCore.Types.SystemImmutable;
    }

    // Drag to reorder: called by a delegate's DragHandler with the pointer's
    // scene position. Positions are slot-based, so the dragged icon lands on
    // the slot under the cursor without any layout animation.
    function dragMoved(task: Item, scenePos: point): void {
        const p = view.mapFromItem(null, scenePos.x, scenePos.y);
        cursor = rowCoord(axisPos(p));
        if (tasksModel.sortMode !== TaskManager.TasksModel.SortManual || step <= 0) {
            return;
        }
        const target = Zoom.clamp(Math.floor((axisPos(p) - rowStart) / step), 0, count - 1);
        if (target !== task.index) {
            tasksModel.move(task.index, target);
        }
    }

    function dragFinished(): void {
        dragSource = null;
        tasksModel.syncLaunchers();
    }

    // Tell KWin where each window's icon is (minimize animation target).
    function publishGeometries(): void {
        for (let i = 0; i < taskRepeater.count; ++i) {
            const task = taskRepeater.itemAt(i);
            if (task) {
                task.publishGeometry();
            }
        }
    }

    Timer {
        id: geometryTimer
        interval: 500
        onTriggered: view.publishGeometries()
    }
    onRowStartChanged: geometryTimer.restart()
    onStepChanged: geometryTimer.restart()
    Connections {
        target: Plasmoid.containment
        function onScreenGeometryChanged(): void {
            geometryTimer.restart();
        }
    }

    // ---- Dropping files / .desktop files from outside ----------------------
    DropArea {
        anchors.fill: parent

        onEntered: drag => {
            if (!drag.hasUrls || drag.formats.indexOf("text/x-plasmoidservicename") >= 0) {
                drag.accepted = false;
            }
        }

        onDropped: drop => {
            if (!drop.hasUrls) {
                return;
            }
            const urls = drop.urls;
            if (urls.every(url => TaskTools.isApplicationUrl(url))) {
                if (view.canEditLaunchers()) {
                    urls.forEach(url => tasksModel.requestAddLauncher(url));
                }
                return;
            }
            const task = view.taskAt(view.vertical ? drop.y : drop.x);
            if (task) {
                tasksModel.requestOpenUrls(task.modelIndex(), urls);
            }
        }
    }

    // ---- Delegates -------------------------------------------------------------
    Repeater {
        id: taskRepeater
        // model is set in tasksModel's Component.onCompleted

        delegate: Task {
            tasksView: view
        }
    }
}
