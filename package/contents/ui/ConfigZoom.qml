/*
    SPDX-FileCopyrightText: 2026 Elegast707
    SPDX-License-Identifier: GPL-2.0-or-later

    "Zoom" settings page. Values are applied live by the widget.
*/

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami

KCMUtils.SimpleKCM {
    id: page

    property alias cfg_zoomEnabled: zoomEnabled.checked
    property real cfg_maxZoom
    property real cfg_zoomSpread
    property alias cfg_animationDuration: duration.value
    property alias cfg_iconSize: iconSize.value
    property alias cfg_spacing: spacing.value
    property int cfg_layoutMode
    property alias cfg_limitZoomToPanel: limitZoom.checked

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: zoomEnabled
            Kirigami.FormData.label: i18nc("@label", "Hover zoom:")
            text: i18nc("@option:check", "Enabled")
        }

        QQC2.SpinBox {
            id: maxZoom
            Kirigami.FormData.label: i18nc("@label:spinbox", "Maximum zoom:")
            enabled: zoomEnabled.checked
            from: 100
            to: 250
            stepSize: 5
            value: Math.round(page.cfg_maxZoom * 100)
            onValueModified: page.cfg_maxZoom = value / 100
            textFromValue: (v, locale) => Number(v / 100).toLocaleString(locale, "f", 2) + "×"
            valueFromText: (text, locale) => Math.round(Number.fromLocaleString(locale, text.replace("×", "")) * 100)
        }

        QQC2.SpinBox {
            id: spread
            Kirigami.FormData.label: i18nc("@label:spinbox", "Zoom spread:")
            enabled: zoomEnabled.checked
            from: 10
            to: 60
            stepSize: 5
            value: Math.round(page.cfg_zoomSpread * 10)
            onValueModified: page.cfg_zoomSpread = value / 10
            textFromValue: (v, locale) => i18nc("@item:valuesuffix number of icon widths", "%1 icons", Number(v / 10).toLocaleString(locale, "f", 1))
            valueFromText: (text, locale) => Math.round(Number.fromLocaleString(locale, text.split(" ")[0]) * 10)
        }

        QQC2.SpinBox {
            id: duration
            Kirigami.FormData.label: i18nc("@label:spinbox", "Animation duration:")
            enabled: zoomEnabled.checked
            from: 0
            to: 1000
            stepSize: 25
            textFromValue: (v, locale) => i18nc("@item:valuesuffix milliseconds", "%1 ms", v)
            valueFromText: (text, locale) => parseInt(text)
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        QQC2.SpinBox {
            id: iconSize
            Kirigami.FormData.label: i18nc("@label:spinbox", "Icon size:")
            from: 16
            to: 256
            textFromValue: (v, locale) => i18nc("@item:valuesuffix pixels", "%1 px", v)
            valueFromText: (text, locale) => parseInt(text)
        }

        QQC2.SpinBox {
            id: spacing
            Kirigami.FormData.label: i18nc("@label:spinbox", "Spacing:")
            from: 0
            to: 32
            textFromValue: (v, locale) => i18nc("@item:valuesuffix pixels", "%1 px", v)
            valueFromText: (text, locale) => parseInt(text)
        }

        QQC2.CheckBox {
            id: limitZoom
            Kirigami.FormData.label: i18nc("@label", "Panel thickness:")
            text: i18nc("@option:check", "Keep zoomed icons inside the panel")
        }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            text: i18nc("@info", "Icons can't zoom past the panel's edge. For room to zoom, make the panel thicker than icon size × maximum zoom, e.g. an 80 px panel for 44 px icons at 1.6×. When this option is on, the zoom is reduced to fit.")
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        QQC2.RadioButton {
            Kirigami.FormData.label: i18nc("@label", "Zoom layout:")
            text: i18nc("@option:radio", "Icons overlap (row keeps its length)")
            checked: page.cfg_layoutMode === 0
            onToggled: if (checked) page.cfg_layoutMode = 0
        }

        QQC2.RadioButton {
            text: i18nc("@option:radio", "Dock widens (icons push each other apart)")
            enabled: false
            checked: page.cfg_layoutMode === 1
            onToggled: if (checked) page.cfg_layoutMode = 1
        }

        QQC2.Label {
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            text: i18nc("@info", "\"Dock widens\" is coming in the next version.")
        }
    }
}
