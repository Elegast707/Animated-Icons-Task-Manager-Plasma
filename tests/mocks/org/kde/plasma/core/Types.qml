// SPDX-FileCopyrightText: 2026 Elegast707
// SPDX-License-Identifier: GPL-2.0-or-later
// Test-only stand-in for the real KDE module. Not shipped in the package.
import QtQuick

// Values from libplasma's Plasma::Types
QtObject {
    enum FormFactor { Planar = 0, MediaCenter = 1, Horizontal = 2, Vertical = 3 }
    enum Location { Floating = 0, Desktop = 1, FullScreen = 2, TopEdge = 3, BottomEdge = 4, LeftEdge = 5, RightEdge = 6 }
    enum ImmutabilityType { Mutable = 1, UserImmutable = 2, SystemImmutable = 4 }
    enum ItemStatus { UnknownStatus = 0, PassiveStatus = 1, ActiveStatus = 2, NeedsAttentionStatus = 3 }
}
