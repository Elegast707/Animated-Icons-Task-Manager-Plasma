// SPDX-FileCopyrightText: 2026 Elegast707
// SPDX-License-Identifier: GPL-2.0-or-later
// Test-only stand-in for the real KDE module. Not shipped in the package.
import QtQuick
QtObject {
    enum Roles { AppId = 257, AppName, GenericName, LauncherUrl, LauncherUrlWithoutIcon, WinIdList,
        MimeType, MimeData, IsWindow, IsStartup, IsLauncher, HasLauncher, IsGroupParent, ChildCount,
        IsGroupable, IsActive, IsClosable, IsMovable, IsResizable, IsMaximizable, IsMaximized,
        IsMinimizable, IsMinimized, IsHidden, IsKeepAbove, IsKeepBelow, IsFullScreenable,
        IsFullScreen, IsShadeable, IsShaded, IsVirtualDesktopsChangeable, VirtualDesktops,
        IsOnAllVirtualDesktops, ScreenGeometry, Activities, IsDemandingAttention, SkipTaskbar,
        SkipPager, AppPid, StackingOrder, LastActivated, ApplicationMenuServiceName,
        ApplicationMenuObjectPath, IsHovered, IsExcludedFromCapture, CanLaunchNewInstance }
}
