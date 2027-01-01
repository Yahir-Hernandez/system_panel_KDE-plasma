// SPDX-License-Identifier: LGPL-2.0-or-later
// El resultado de una cuenta o de una conversión. Al elegirlo se copia.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Item {
    id: answer

    required property int index
    required property var model
    property bool current: false
    property bool copied: false
    readonly property string favoriteId: ""
    readonly property var actions: []
    readonly property string value: model.display ?? ""
    onValueChanged: copied = false

    signal launched()
    signal menuRequested()

    implicitHeight: Kirigami.Units.gridUnit * 3.6
    Accessible.role: Accessible.Button
    Accessible.name: value
    Accessible.onPressAction: launched()

    Rectangle {
        anchors.fill: parent
        radius: Kirigami.Units.gridUnit * 0.8 * Plasmoid.configuration.cornerRoundness / 100
        color: answer.current ? Qt.alpha(Kirigami.Theme.highlightColor, 0.2) : Qt.alpha(Kirigami.Theme.textColor, mouse.containsMouse ? 0.1 : 0.06)
        border.width: answer.current ? 1 : 0
        border.color: Kirigami.Theme.highlightColor
    }
    RowLayout {
        anchors { fill: parent; leftMargin: Kirigami.Units.gridUnit; rightMargin: anchors.leftMargin }
        spacing: Kirigami.Units.gridUnit
        PC3.Label {
            Layout.fillWidth: true
            text: answer.value
            textFormat: Text.PlainText
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.9
            font.weight: Font.DemiBold
            fontSizeMode: Text.HorizontalFit
            minimumPointSize: Kirigami.Theme.defaultFont.pointSize
            elide: Text.ElideRight
            maximumLineCount: 1
        }
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
            source: answer.copied ? "checkmark" : "edit-copy"
        }
        PC3.Label {
            text: answer.copied ? i18n("Copied") : i18n("Copy")
            opacity: 0.8
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: answer.launched()
    }
}
