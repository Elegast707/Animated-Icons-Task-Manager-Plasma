/*
    SPDX-FileCopyrightText: 2026 Elegast707
    SPDX-License-Identifier: GPL-2.0-or-later

    Pure zoom maths, no QML types: see docs/DESIGN.md §3–§6.
    Unit-tested by tests/tst_zoom.qml.
*/

.pragma library

// Raised-cosine falloff: 1 at d = 0, 0 for |d| >= spread.
// d and spread are in icon widths (slots).
function falloff(d, spread) {
    const a = Math.abs(d);
    if (!(spread > 0) || a >= spread) {
        return 0;
    }
    return (1 + Math.cos(Math.PI * a / spread)) / 2;
}

// Zoom factor (>= 1) of an icon whose base centre is at `centre`, with the
// cursor at `cursor` (same coordinate system, px), slot size `step` (px).
// `amount` in [0, 1] is the animated hover amount.
function scaleAt(centre, cursor, step, maxZoom, spread, amount) {
    if (!(amount > 0) || !(maxZoom > 1) || !(step > 0)) {
        return 1;
    }
    return 1 + (maxZoom - 1) * amount * falloff((centre - cursor) / step, spread);
}

// "Icons overlap" mode: padding at each end of the row so the first/last
// icon isn't cut off at the panel edge when fully zoomed.
function endPadding(iconSize, maxZoom) {
    return Math.max(0, (maxZoom - 1) * iconSize / 2);
}

// Largest zoom that keeps a zoomed icon inside `room` px across the panel,
// never below 1 and never above the configured maximum.
function fitZoom(iconSize, maxZoom, room) {
    if (!(iconSize > 0)) {
        return 1;
    }
    return Math.max(1, Math.min(maxZoom, room / iconSize));
}

function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
}
