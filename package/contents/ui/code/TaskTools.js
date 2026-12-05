/*
    SPDX-FileCopyrightText: 2012-2016 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2020 Nate Graham <nate@kde.org>
    SPDX-FileCopyrightText: 2026 Elegast707

    SPDX-License-Identifier: GPL-2.0-or-later

    Adapted from plasma-desktop v6.8.3 applets/taskmanager/qml/code/TaskTools.js.
    Only uses the public org.kde.taskmanager module.
*/

.pragma library

.import org.kde.taskmanager as TaskManager

// Model index of the child with the highest value for `role`, or undefined.
function groupTopTask(tasksModel, childIndexes, role) {
    let top = -1;
    let topIndex = undefined;
    for (const childIndex of childIndexes) {
        const value = tasksModel.data(childIndex, role);
        if (value !== undefined && value > top) {
            top = value;
            topIndex = childIndex;
        }
    }
    return topIndex;
}

// Left click on a task (stock behaviour, "cycle through group" visualization).
function activateTask(tasksModel, row, model, modifiers, minimizeActiveOnClick) {
    const index = tasksModel.makeModelIndex(row);

    if (modifiers & Qt.ShiftModifier) {
        tasksModel.requestNewInstance(index);
        return;
    }

    if (model.IsGroupParent) {
        const children = [];
        for (let i = 0; i < tasksModel.rowCount(index); ++i) {
            children.push(tasksModel.makeModelIndex(row, i));
        }
        const activePos = children.findIndex(child =>
            tasksModel.data(child, TaskManager.AbstractTasksModel.IsActive));

        if (activePos >= 0) {
            // Active window is in this group: cycle in stable model order.
            tasksModel.requestActivate(children[(activePos + 1) % children.length]);
        } else {
            // Bring forward the most recently used window of the group.
            let top = groupTopTask(tasksModel, children, TaskManager.AbstractTasksModel.LastActivated);
            if (top === undefined) {
                top = groupTopTask(tasksModel, children, TaskManager.AbstractTasksModel.StackingOrder);
            }
            if (top !== undefined) {
                tasksModel.requestActivate(top);
            }
        }
        return;
    }

    if (model.IsMinimized) {
        tasksModel.requestToggleMinimized(index);
        tasksModel.requestActivate(index);
    } else if (model.IsActive && minimizeActiveOnClick) {
        tasksModel.requestToggleMinimized(index);
    } else {
        // For launchers this starts the application.
        tasksModel.requestActivate(index);
    }
}

// Dropped URLs that should become pinned launchers rather than be opened.
function isApplicationUrl(url) {
    const s = String(url);
    return s.startsWith("applications:") || s.endsWith(".desktop");
}
