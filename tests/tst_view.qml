/*
    SPDX-FileCopyrightText: 2026 Elegast707
    SPDX-License-Identifier: GPL-2.0-or-later

    Loads the real TaskManagerView.qml/Task.qml against the mock KDE modules
    in tests/mocks and checks the zoom behaviour with simulated pointer input.

    Run: QT_QPA_PLATFORM=offscreen qmltestrunner -import tests/mocks -input tests/tst_view.qml
    Set SCREENSHOT_DIR to also save PNGs of a few hover states.
*/

import QtQuick
import QtTest
import org.kde.plasma.plasmoid

import "../package/contents/ui"

Item {
    id: root
    width: 640
    height: 80

    // Breeze Dark panel colour, so the (light) indicators are visible.
    Rectangle {
        anchors.fill: parent
        color: "#202326"
    }

    TaskManagerView {
        id: view
        anchors.fill: parent
    }

    TestCase {
        id: tc
        name: "TaskManagerView"
        when: windowShown

        readonly property var apps: ["firefox", "dolphin", "konsole", "kate", "gimp", "spotify", "steam"]

        function tasks() {
            const list = [];
            for (let i = 0; i < view.children.length; ++i) {
                const child = view.children[i];
                if (child.zoom !== undefined && child.index !== undefined) {
                    list[child.index] = child;
                }
            }
            return list;
        }

        function slotPositions() {
            return tasks().map(t => t.x + "," + t.y + "," + t.width + "," + t.height);
        }

        function centreX(i) {
            return view.rowStart + (i + 0.5) * view.step;
        }

        // Saves a PNG into build/screenshots/ if that directory exists
        // (tests/run-tests.sh creates it). Mock icons, real zoom maths.
        function shot(name) {
            const dir = Qt.resolvedUrl("../build/screenshots").toString().replace(/^file:\/\//, "");
            grabImage(root).save(dir + "/" + name + ".png");
        }

        function initTestCase() {
            failOnWarning(/.*/);
            const m = view.taskModel;
            for (let i = 0; i < apps.length; ++i) {
                m.append({
                    display: apps[i], decoration: apps[i], GenericName: "",
                    IsLauncher: i >= 5, IsStartup: false, IsWindow: i < 5,
                    IsGroupParent: i === 1, ChildCount: i === 1 ? 2 : 0,
                    IsActive: i === 0, IsMinimized: i === 3, IsDemandingAttention: i === 4,
                    LauncherUrlWithoutIcon: "applications:" + apps[i] + ".desktop",
                });
            }
            compare(view.count, apps.length);
        }

        function init() {
            failOnWarning(/.*/);
            mouseMove(root, 5, -50);   // outside: no hover
            m_clear();
            tryCompare(view, "hoverAmount", 0);
        }

        function m_clear() {
            view.taskModel.calls = [];
        }

        function test_metrics() {
            // 80px panel, 44px icons, 1.6x fits: 44*1.6 = 70.4 <= 80 - 7 - 2
            compare(view.iconSize, 44);
            fuzzyCompare(view.maxZoom, 1.6, 1e-9);
            compare(view.step, 48);
            // length requested = 7*48 + 2*(0.6*44/2) = 336 + 26.4 -> ceil
            compare(view.preferredLength, Math.ceil(336 + 26.4));
        }

        function test_overlapLayoutNeverChanges() {
            const before = slotPositions();
            const lengthBefore = view.preferredLength;
            for (let x = view.rowStart - 20; x < view.rowStart + view.rowLength + 20; x += 7) {
                mouseMove(root, x, 40);
                compare(slotPositions(), before, "slot geometry changed at x=" + x);
                compare(view.preferredLength, lengthBefore);
            }
        }

        function test_hoveredIconIsBiggestAndOnTop() {
            const t = tasks();
            mouseMove(root, centreX(3), 40);
            tryCompare(view, "hoverAmount", 1);
            fuzzyCompare(t[3].zoom, 1.6, 1e-6);
            verify(t[2].zoom > 1 && t[2].zoom < t[3].zoom);
            fuzzyCompare(t[2].zoom, t[4].zoom, 1e-6);   // symmetric falloff
            verify(t[2].zoom > t[1].zoom);
            compare(t[6].zoom, 1);                        // 3 icons away > spread 2.5
            for (const other of t) {
                if (other !== t[3]) verify(t[3].z > other.z);
            }
            shot("hover-on-icon");
        }

        function test_followsCursorContinuously() {
            const t = tasks();
            // halfway between icon 2 and 3: both equal and below max
            mouseMove(root, view.rowStart + 3 * view.step, 40);
            tryCompare(view, "hoverAmount", 1);
            fuzzyCompare(t[2].zoom, t[3].zoom, 1e-6);
            verify(t[2].zoom < 1.6 && t[2].zoom > 1.4, "zoom " + t[2].zoom);
            shot("hover-between-icons");
        }

        function test_easesOutInPlace() {
            const t = tasks();
            mouseMove(root, centreX(2), 40);
            tryCompare(view, "hoverAmount", 1);
            const cursorBefore = view.cursor;
            mouseMove(root, centreX(2), -50);
            tryCompare(view, "hoverAmount", 0);
            compare(view.cursor, cursorBefore);   // curve shrank in place
            compare(t[2].zoom, 1);
            shot("rest");
        }

        function test_clicks() {
            const x = centreX(0);
            mouseClick(root, x, 40, Qt.LeftButton);
            // active, not minimized -> minimize (minimizeActiveTaskOnClick)
            compare(view.taskModel.calls.filter(c => !c.startsWith("publish")), ["toggleMinimized:0"]);
            m_clear();
            mouseClick(root, centreX(5), 40, Qt.LeftButton);   // launcher
            compare(view.taskModel.calls.filter(c => !c.startsWith("publish")), ["activate:5"]);
            m_clear();
            mouseClick(root, centreX(2), 40, Qt.MiddleButton);
            compare(view.taskModel.calls.filter(c => !c.startsWith("publish")), ["newInstance:2"]);
            m_clear();
            mouseClick(root, centreX(2), 40, Qt.LeftButton, Qt.ShiftModifier);
            compare(view.taskModel.calls.filter(c => !c.startsWith("publish")), ["newInstance:2"]);
        }

        function test_dragReorder() {
            // Dragging icon 0 into slot 1 moves it there. (The mock's move()
            // re-creates delegates, ending the drag; the real TasksModel
            // emits rowsMoved and the dragged delegate survives, so further
            // moves are tested by calling dragMoved directly.)
            const y = 40;
            mousePress(root, centreX(0), y);
            for (let x = centreX(0); x <= centreX(1); x += 4) {
                mouseMove(root, x, y);
            }
            let calls = view.taskModel.calls.filter(c => !c.startsWith("publish"));
            compare(calls, ["move:0>1"]);
            compare(view.taskModel.get(1).display, "firefox");
            mouseRelease(root, centreX(1), y);

            m_clear();
            const t = tasks();
            view.dragSource = t[1];
            view.dragMoved(t[1], root.mapToItem(null, centreX(3), y));
            view.dragFinished();
            calls = view.taskModel.calls.filter(c => !c.startsWith("publish"));
            compare(calls, ["move:1>3", "syncLaunchers:-1"]);
            compare(view.dragSource, null);
            compare(view.taskModel.get(3).display, "firefox");
            // restore the original order for the other tests
            view.taskModel.move(3, 0);
        }

        function test_zoomDisabled() {
            Plasmoid.configuration.zoomEnabled = false;
            mouseMove(root, centreX(3), 40);
            wait(50);
            compare(view.hoverAmount, 0);
            for (const t of tasks()) compare(t.zoom, 1);
            Plasmoid.configuration.zoomEnabled = true;
        }

        function test_limitToThinPanel() {
            root.height = 56;   // thin panel: zoom must be reduced to fit
            verify(view.iconSize * view.maxZoom <= view.thickness - view.indicatorRoom - 2 + 1e-9);
            verify(view.maxZoom >= 1);
            root.height = 80;
        }
    }
}
