// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

RowLayout {
    id: row
    property string label
    property string iconName
    property string iconToolTip
    property int level: 0
    property int from: 0
    property bool dimmed: false
    signal moved(real value)
    signal iconClicked()

    spacing: Kirigami.Units.smallSpacing

    PC3.ToolButton {
        icon.name: row.iconName
        text: row.iconToolTip || row.label
        display: PC3.AbstractButton.IconOnly
        // Sin acción propia, el icono es solo una etiqueta.
        hoverEnabled: row.iconToolTip !== ""
        activeFocusOnTab: row.iconToolTip !== ""
        onClicked: row.iconClicked()
        PC3.ToolTip { text: parent.text }
    }
    PC3.Slider {
        id: slider
        Layout.fillWidth: true
        from: row.from
        to: 100
        stepSize: 1
        opacity: row.dimmed ? 0.5 : 1
        Accessible.name: row.label
        onMoved: row.moved(value)

        // Mientras se arrastra manda el usuario; al soltar, el sistema.
        Binding on value {
            when: !slider.pressed
            value: row.level
            restoreMode: Binding.RestoreNone
        }
        PC3.ToolTip { text: row.label; visible: parent.hovered && !parent.pressed }
    }
    PC3.Label {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.4
        text: i18n("%1%", Math.round(slider.value))
        horizontalAlignment: Text.AlignRight
        font.features: { "tnum": 1 }
        opacity: 0.8
    }
}
