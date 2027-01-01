// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Item {
    id: tile

    required property int index
    required property var model
    property bool current: false
    property int iconSize: Kirigami.Units.iconSizes.huge
    readonly property string favoriteId: model.favoriteId ?? ""
    readonly property var actions: model.hasActionList ? Array.from(model.actionList ?? []) : []

    signal launched()
    signal menuRequested()
    function openMenu(): void { menuRequested(); }

    Accessible.role: Accessible.Button
    Accessible.name: model.display ?? ""
    Accessible.onPressAction: launched()

    Rectangle {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing / 2
        radius: Kirigami.Units.gridUnit * 0.6 * Plasmoid.configuration.cornerRoundness / 100
        color: tile.current ? Qt.alpha(Kirigami.Theme.highlightColor, 0.25)
             : Qt.alpha(Kirigami.Theme.textColor, mouse.pressed ? 0.14 : mouse.containsMouse ? 0.08 : 0)
        border.width: tile.current ? 1 : 0
        border.color: Kirigami.Theme.highlightColor
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: tile.iconSize
            Layout.preferredHeight: tile.iconSize
            source: tile.model.decoration ?? "application-x-executable"
            animated: false
        }
        PC3.Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            text: tile.model.display ?? ""
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignTop
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? tile.menuRequested() : tile.launched()
        PC3.ToolTip {
            text: tile.model.description ?? ""
            visible: mouse.containsMouse && text !== "" && !mouse.pressed
        }
    }
}
