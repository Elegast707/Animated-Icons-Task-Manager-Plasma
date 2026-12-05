/*
    SPDX-FileCopyrightText: 2026 Elegast707
    SPDX-License-Identifier: GPL-2.0-or-later

    Run: qmltestrunner -input tests/tst_zoom.qml
*/

import QtQuick
import QtTest

import "../package/contents/ui/code/Zoom.js" as Zoom

TestCase {
    name: "Zoom"

    function test_falloff() {
        compare(Zoom.falloff(0, 2.5), 1);
        fuzzyCompare(Zoom.falloff(1.25, 2.5), 0.5, 1e-9);
        compare(Zoom.falloff(2.5, 2.5), 0);
        compare(Zoom.falloff(-3, 2.5), 0);
        compare(Zoom.falloff(0.5, 0), 0);
        // symmetric and monotonic
        fuzzyCompare(Zoom.falloff(-0.7, 2.5), Zoom.falloff(0.7, 2.5), 1e-12);
        verify(Zoom.falloff(0.5, 2.5) > Zoom.falloff(1.0, 2.5));
    }

    function test_scaleAt() {
        // cursor exactly on an icon centre -> max zoom
        fuzzyCompare(Zoom.scaleAt(66, 66, 48, 1.6, 2.5, 1), 1.6, 1e-9);
        // two slots away -> small but > 1
        const s2 = Zoom.scaleAt(66 + 96, 66, 48, 1.6, 2.5, 1);
        verify(s2 > 1 && s2 < 1.1, "s2 = " + s2);
        // outside spread -> exactly 1
        compare(Zoom.scaleAt(66 + 3 * 48, 66, 48, 1.6, 2.5, 1), 1);
        // hover amount scales the effect
        fuzzyCompare(Zoom.scaleAt(66, 66, 48, 1.6, 2.5, 0.5), 1.3, 1e-9);
        compare(Zoom.scaleAt(66, 66, 48, 1.6, 2.5, 0), 1);
        // zoom disabled via maxZoom = 1
        compare(Zoom.scaleAt(66, 66, 48, 1.0, 2.5, 1), 1);
    }

    function test_continuous() {
        // moving the cursor by 1px never changes any scale by more than a
        // small amount: no jumping from icon to icon
        let worst = 0;
        for (let c = 0; c < 8 * 48; ++c) {
            for (let i = 0; i < 8; ++i) {
                const centre = (i + 0.5) * 48;
                const d = Math.abs(Zoom.scaleAt(centre, c + 1, 48, 1.6, 2.5, 1)
                                   - Zoom.scaleAt(centre, c, 48, 1.6, 2.5, 1));
                worst = Math.max(worst, d);
            }
        }
        verify(worst < 0.02, "max per-pixel change " + worst);
    }

    function test_endPadding() {
        fuzzyCompare(Zoom.endPadding(44, 1.6), 13.2, 1e-9);
        compare(Zoom.endPadding(44, 1.0), 0);
    }

    function test_fitZoom() {
        compare(Zoom.fitZoom(44, 1.6, 80), 1.6);      // plenty of room
        fuzzyCompare(Zoom.fitZoom(44, 1.6, 55), 1.25, 1e-9); // limited by room
        compare(Zoom.fitZoom(44, 1.6, 30), 1);        // never below 1
    }
}
