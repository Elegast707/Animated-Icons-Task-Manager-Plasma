/*
    SPDX-FileCopyrightText: 2012-2016 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2026 Elegast707

    SPDX-License-Identifier: GPL-2.0-or-later

    Minimal context menu for the MVP, items adapted from plasma-desktop v6.8.3
    applets/taskmanager/qml/ContextMenu.qml. The full menu (desktops,
    activities, more window actions) comes in a later PR. Jump lists, Places
    and Recent files need the stock applet's C++ backend and aren't available.
*/

import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

PlasmaExtras.Menu {
    id: menu

    required property var modelIndex
    required property Item view

    readonly property TaskManager.TasksModel tasksModel: view.taskModel

    placement: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.LeftEdge:
            return PlasmaExtras.Menu.RightPosedTopAlignedPopup;
        case PlasmaCore.Types.TopEdge:
            return PlasmaExtras.Menu.BottomPosedLeftAlignedPopup;
        case PlasmaCore.Types.RightEdge:
            return PlasmaExtras.Menu.LeftPosedTopAlignedPopup;
        default:
            return PlasmaExtras.Menu.TopPosedLeftAlignedPopup;
        }
    }

    onStatusChanged: {
        if (status === PlasmaExtras.Menu.Closed) {
            menu.destroy();
        }
    }

    function get(role: int): var {
        return tasksModel.data(modelIndex, role);
    }

    function show(): void {
        Plasmoid.contextualActionsAboutToShow();
        openRelative();
    }

    readonly property bool isLauncher: get(TaskManager.AbstractTasksModel.IsLauncher) === true
    readonly property bool isStartup: get(TaskManager.AbstractTasksModel.IsStartup) === true
    readonly property bool isWindowTask: !isLauncher && !isStartup
    readonly property bool canEditLaunchers: view.canEditLaunchers()
        && view.activities.numberOfRunningActivities < 2

    PlasmaExtras.MenuItem {
        visible: menu.get(TaskManager.AbstractTasksModel.CanLaunchNewInstance) === true
        text: i18nc("action:inmenu", "Open New Window")
        icon: "window-new"
        onClicked: menu.tasksModel.requestNewInstance(menu.modelIndex)
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        id: pinItem
        readonly property url launcherUrl: menu.get(TaskManager.AbstractTasksModel.LauncherUrlWithoutIcon) ?? ""
        readonly property bool pinned: launcherUrl.toString() !== ""
            && menu.tasksModel.launcherPosition(launcherUrl) !== -1

        visible: menu.canEditLaunchers && !menu.isStartup && !pinned
        enabled: launcherUrl.toString() !== ""
        text: i18nc("action:inmenu", "&Pin to Task Manager")
        icon: "window-pin"
        onClicked: menu.tasksModel.requestAddLauncher(menu.get(TaskManager.AbstractTasksModel.LauncherUrl))
    }

    PlasmaExtras.MenuItem {
        visible: menu.canEditLaunchers && !menu.isStartup && pinItem.pinned
        text: i18nc("action:inmenu", "Unpin from Task Manager")
        icon: "window-unpin"
        onClicked: menu.tasksModel.requestRemoveLauncher(pinItem.launcherUrl)
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        visible: menu.isWindowTask
        enabled: menu.get(TaskManager.AbstractTasksModel.IsMinimizable) === true
        checkable: true
        checked: menu.get(TaskManager.AbstractTasksModel.IsMinimized) === true
        text: i18nc("@action:inmenu", "Mi&nimize")
        icon: "window-minimize"
        onClicked: menu.tasksModel.requestToggleMinimized(menu.modelIndex)
    }

    PlasmaExtras.MenuItem {
        visible: menu.isWindowTask
        enabled: menu.get(TaskManager.AbstractTasksModel.IsMaximizable) === true
        checkable: true
        checked: menu.get(TaskManager.AbstractTasksModel.IsMaximized) === true
        text: i18nc("@action:inmenu", "Ma&ximize")
        icon: "window-maximize"
        onClicked: menu.tasksModel.requestToggleMaximized(menu.modelIndex)
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        property PlasmaCore.Action configureAction: null

        enabled: configureAction && configureAction.enabled
        visible: configureAction && configureAction.visible
        text: configureAction ? configureAction.text : ""
        icon: configureAction ? configureAction.icon : ""
        onClicked: configureAction.trigger()

        Component.onCompleted: configureAction = Plasmoid.internalAction("configure")
    }

    PlasmaExtras.MenuItem {
        separator: true
    }

    PlasmaExtras.MenuItem {
        visible: menu.isWindowTask
        enabled: menu.get(TaskManager.AbstractTasksModel.IsClosable) === true
        text: menu.get(TaskManager.AbstractTasksModel.IsGroupParent) === true
            ? i18nc("@action:inmenu", "&Close All") : i18nc("@action:inmenu", "&Close")
        icon: "window-close"
        onClicked: menu.tasksModel.requestClose(menu.modelIndex)
    }
}
