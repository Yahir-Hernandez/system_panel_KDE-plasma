// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Deslizador en forma de cápsula, con el icono y el porcentaje adentro.
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

T.Slider {
    id: row
    property string label
    property string iconName
    property string iconToolTip
    property int level: 0
    property bool dimmed: false
    // `moved` ya existe en Slider, sin el valor.
    signal changed(real value)
    signal iconClicked()

    readonly property real fillWidth: height + visualPosition * (width - height)
    readonly property real rounding: height / 2 * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)

    implicitHeight: Kirigami.Units.gridUnit * 1.9
    implicitWidth: Kirigami.Units.gridUnit * 8
    to: 100
    stepSize: 1
    wheelEnabled: true
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.name: label
    onMoved: changed(value)

    // Mientras se arrastra manda el usuario; al soltar, el sistema.
    Binding on value {
        when: !row.pressed
        value: row.level
        restoreMode: Binding.RestoreNone
    }

    component Percent: PC3.Label {
        text: i18n("%1%", Math.round(row.value))
        font: Kirigami.Theme.smallFont
        verticalAlignment: Text.AlignVCenter
        height: row.height
        x: row.width - width - Kirigami.Units.gridUnit * 0.7
    }

    background: Rectangle {
        radius: row.rounding
        color: Qt.alpha(Kirigami.Theme.textColor, row.hovered ? 0.13 : 0.09)
        Percent { opacity: 0.8 }

        // La parte llena repite el porcentaje en el color que contrasta con ella.
        Item {
            width: row.fillWidth
            height: parent.height
            clip: true
            opacity: row.dimmed ? 0.45 : 1
            Rectangle {
                width: parent.width
                height: parent.height
                radius: row.rounding
                color: Kirigami.Theme.highlightColor
            }
            Percent { color: Kirigami.Theme.highlightedTextColor }
        }
        Rectangle {
            anchors.fill: parent
            visible: row.visualFocus
            radius: row.rounding
            color: "transparent"
            border.width: 2
            border.color: Kirigami.Theme.textColor
        }
        Kirigami.Icon {
            x: (row.height - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.iconSizes.small
            height: width
            source: row.iconName
            isMask: true
            color: Kirigami.Theme.highlightedTextColor
        }
    }
    handle: Item {}

    // El icono es un botón cuando tiene acción propia.
    PC3.AbstractButton {
        width: row.height
        height: row.height
        visible: row.iconToolTip !== ""
        text: row.iconToolTip
        onClicked: row.iconClicked()
        background: Rectangle {
            radius: row.rounding
            color: Qt.alpha(Kirigami.Theme.highlightedTextColor, parent.pressed ? 0.25 : parent.hovered ? 0.15 : 0)
            border.width: parent.visualFocus ? 2 : 0
            border.color: Kirigami.Theme.highlightedTextColor
        }
        PC3.ToolTip { text: parent.text }
    }
    PC3.ToolTip { text: row.label; visible: row.hovered && !row.pressed }
}
