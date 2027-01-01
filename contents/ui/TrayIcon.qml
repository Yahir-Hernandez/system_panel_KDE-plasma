// SPDX-License-Identifier: LGPL-2.0-or-later
// Un icono de la bandeja del panel, con su descripción al pasar el cursor.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmaCore.ToolTipArea {
    id: trayIcon

    property bool vertical: false
    property int iconSize: Kirigami.Units.iconSizes.smallMedium
    property var source
    property bool highlighted: false
    // Cantidad sobre el icono, por ejemplo avisos sin leer
    property int badge: 0
    // Punto que indica que algo del icono está activo
    property bool mark: false
    readonly property int cell: iconSize + Plasmoid.configuration.traySpacing * 2

    implicitWidth: cell
    implicitHeight: cell
    Layout.fillWidth: vertical
    Layout.fillHeight: !vertical
    textFormat: Text.PlainText

    Kirigami.Icon {
        anchors.centerIn: parent
        width: trayIcon.iconSize
        height: trayIcon.iconSize
        roundToIconSize: false
        source: trayIcon.source
        active: trayIcon.highlighted

        Rectangle {
            anchors { right: parent.right; bottom: parent.bottom; margins: -height * 0.3 }
            visible: trayIcon.mark
            width: Math.max(6, Math.round(parent.height * 0.32))
            height: width
            radius: height / 2
            color: Kirigami.Theme.highlightColor
        }
        Rectangle {
            anchors { right: parent.right; top: parent.top; margins: -height * 0.25 }
            visible: trayIcon.badge > 0
            height: Math.round(parent.height * 0.6)
            width: Math.max(height, count.implicitWidth + height * 0.5)
            radius: height / 2
            color: Kirigami.Theme.highlightColor
            Text {
                id: count
                anchors.centerIn: parent
                text: trayIcon.badge
                color: Kirigami.Theme.highlightedTextColor
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: Math.round(parent.height * 0.8)
                font.weight: Font.Bold
            }
        }
    }
}
