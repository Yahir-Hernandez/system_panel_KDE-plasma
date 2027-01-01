// SPDX-License-Identifier: LGPL-2.0-or-later
// Una opción de la pestaña «Más ajustes».
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

PC3.AbstractButton {
    id: tile
    property string iconName
    // Las que son un interruptor no abren una página.
    property bool opensPage: true

    implicitHeight: Kirigami.Units.gridUnit * 1.85
    padding: Kirigami.Units.gridUnit * 0.4

    background: Rectangle {
        radius: Kirigami.Units.gridUnit * 0.6 * Plasmoid.configuration.cornerRoundness / 100
        color: Qt.alpha(Kirigami.Theme.textColor, tile.pressed ? 0.16 : tile.hovered ? 0.1 : 0)
        border.width: tile.visualFocus ? 2 : 0
        border.color: Kirigami.Theme.focusColor
    }
    contentItem: RowLayout {
        spacing: Kirigami.Units.gridUnit * 0.6
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            source: tile.iconName
        }
        PC3.Label {
            Layout.fillWidth: true
            text: tile.text
            elide: Text.ElideRight
            fontSizeMode: Text.HorizontalFit
            minimumPointSize: Math.max(7, Kirigami.Theme.smallFont.pointSize * 0.85)
        }
        Kirigami.Icon {
            visible: tile.opensPage
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
            source: "go-next-symbolic"
            opacity: 0.5
        }
    }
}
