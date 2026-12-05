// SPDX-FileCopyrightText: 2026 Elegast707
// SPDX-License-Identifier: GPL-2.0-or-later
// Test-only stand-in for the real KDE module. Not shipped in the package.
import QtQuick

// ListModel with the TasksModel API surface the widget uses. Records every
// request in `calls` so tests can assert on them.
ListModel {
    id: m
    enum SortMode { SortDisabled, SortManual, SortAlpha, SortVirtualDesktop, SortActivity, SortLastActivated, SortWindowPositionHorizontal }
    enum GroupMode { GroupDisabled, GroupApplications }

    property var launcherList: []
    property var groupingAppIdBlacklist: []
    property var groupingLauncherUrlBlacklist: []
    property rect screenGeometry
    property string activity
    property bool filterByCurrentVirtualDesktop
    property bool filterByScreen
    property bool filterByActivity
    property bool hideActivatedLaunchers
    property bool separateLaunchers
    property bool launchInPlace
    property int sortMode
    property int groupMode
    property bool groupInline
    property int groupingWindowTasksThreshold
    property bool anyTaskDemandsAttention: false
    property var calls: []

    function log(name, row) { calls.push(name + ":" + row); }
    function makeModelIndex(row, child) { return { row: row, child: child === undefined ? -1 : child }; }
    function rowCount(index) { return 0; }
    function data(index, role) {
        const item = get(index.row);
        return item ? item[Object.keys(item).find(k => k === roleName(role))] : undefined;
    }
    function roleName(role) {
        const keys = ["AppId","AppName","GenericName","LauncherUrl","LauncherUrlWithoutIcon","WinIdList",
            "MimeType","MimeData","IsWindow","IsStartup","IsLauncher","HasLauncher","IsGroupParent","ChildCount",
            "IsGroupable","IsActive","IsClosable","IsMovable","IsResizable","IsMaximizable","IsMaximized",
            "IsMinimizable","IsMinimized"];
        return keys[role - 257];
    }
    function requestActivate(i) { log("activate", i.row); }
    function requestNewInstance(i) { log("newInstance", i.row); }
    function requestToggleMinimized(i) { log("toggleMinimized", i.row); }
    function requestClose(i) { log("close", i.row); }
    function requestOpenUrls(i, urls) { log("openUrls", i.row); }
    function requestAddLauncher(url) { log("addLauncher", url); return true; }
    function requestRemoveLauncher(url) { log("removeLauncher", url); return true; }
    function requestPublishDelegateGeometry(i, rect, item) { log("publish", i.row); }
    function launcherPosition(url) { return -1; }
    // TasksModel::move(row, newPos); ListModel's own move() takes 3 args.
    function move(from, to) {
        log("move", from + ">" + to);
        const item = JSON.parse(JSON.stringify(get(from)));
        remove(from);
        insert(to, item);
        return true;
    }
    function syncLaunchers() { log("syncLaunchers", -1); }
}
