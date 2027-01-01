// SPDX-License-Identifier: LGPL-2.0-or-later
// Un resultado de la búsqueda en forma de renglón: un archivo, una carpeta o un ajuste.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Item {
    id: row

    required property int index
    required property var model
    property bool current: false
    readonly property string favoriteId: model.favoriteId ?? ""
    readonly property var actions: model.hasActionList ? Array.from(model.actionList ?? []) : []

    signal launched()
    signal menuRequested()

    implicitHeight: Kirigami.Units.gridUnit * 2.6
    Accessible.role: Accessible.Button
    Accessible.name: model.display ?? ""
    Accessible.description: model.description ?? ""
    Accessible.onPressAction: launched()

    Rectangle {
        anchors.fill: parent
        radius: Kirigami.Units.gridUnit * 0.6 * Plasmoid.configuration.cornerRoundness / 100
        color: row.current ? Qt.alpha(Kirigami.Theme.highlightColor, 0.25)
             : Qt.alpha(Kirigami.Theme.textColor, mouse.pressed ? 0.14 : mouse.containsMouse ? 0.08 : 0)
        border.width: row.current ? 1 : 0
        border.color: Kirigami.Theme.highlightColor
    }
    RowLayout {
        anchors { fill: parent; leftMargin: Kirigami.Units.gridUnit * 0.6; rightMargin: anchors.leftMargin }
        spacing: Kirigami.Units.gridUnit * 0.6
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            source: row.model.decoration ?? "unknown"
            animated: false
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PC3.Label {
                Layout.fillWidth: true
                text: row.model.display ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideMiddle
                maximumLineCount: 1
            }
            PC3.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: row.model.description ?? ""
                textFormat: Text.PlainText
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                elide: Text.ElideMiddle
                maximumLineCount: 1
            }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? row.menuRequested() : row.launched()
    }
}
