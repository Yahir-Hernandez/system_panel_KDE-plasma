// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Botón de un control rápido: una cápsula con el icono en un círculo que se
// ilumina al encenderse. La flecha abre el ajuste completo.
import QtQuick
import QtQuick.Layouts
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

PC3.AbstractButton {
    id: card

    required property Item backend
    readonly property bool available: backend !== null && backend.available
    readonly property bool on: available && backend.active
    property bool hasPage: false
    signal pageRequested()
    signal done()

    visible: available
    implicitHeight: Kirigami.Units.gridUnit * 2.6
    padding: Kirigami.Units.gridUnit * 0.35
    text: backend?.title ?? ""
    Accessible.description: backend?.status ?? ""
    Accessible.checkable: true
    Accessible.checked: on

    onClicked: {
        const closes = backend.closesWindow ?? false;
        backend.toggle();
        if (closes) {
            done();
        }
    }

    // Clic derecho: su página en Preferencias del sistema
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: {
            KCMUtils.KCMLauncher.openSystemSettings(card.backend.kcm);
            card.done();
        }
    }

    background: Rectangle {
        radius: height / 2 * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)
        color: card.on ? Qt.alpha(Kirigami.Theme.highlightColor, card.pressed ? 0.34 : card.hovered ? 0.28 : 0.2)
             : Qt.alpha(Kirigami.Theme.textColor, card.pressed ? 0.16 : card.hovered ? 0.11 : 0.06)
        border.width: card.visualFocus ? 2 : 0
        border.color: Kirigami.Theme.focusColor
        Behavior on color { enabled: Plasmoid.configuration.showAnimations; ColorAnimation { duration: 150 } }
    }
    contentItem: RowLayout {
        spacing: Kirigami.Units.gridUnit * 0.45

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: height
            radius: height / 2 * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)
            color: card.on ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.1)
            Behavior on color { enabled: Plasmoid.configuration.showAnimations; ColorAnimation { duration: 150 } }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.small
                height: width
                source: card.backend?.iconName ?? ""
                isMask: true
                color: card.on ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: -1
            PC3.Label {
                Layout.fillWidth: true
                text: card.text
                font.weight: Font.DemiBold
                fontSizeMode: Text.HorizontalFit
                minimumPointSize: Math.max(7, Kirigami.Theme.smallFont.pointSize * 0.85)
                elide: Text.ElideRight
            }
            PC3.Label {
                Layout.fillWidth: true
                text: card.backend?.status ?? ""
                textFormat: Text.PlainText
                opacity: 0.7
                font: Kirigami.Theme.smallFont
                elide: Text.ElideRight
            }
        }
        // Abre el ajuste completo sin cambiar el estado del botón.
        PC3.AbstractButton {
            id: arrow
            visible: card.hasPage
            Layout.fillHeight: true
            implicitWidth: Kirigami.Units.gridUnit * 1.3
            text: i18n("More options for %1", card.text)
            Accessible.name: text
            onClicked: card.pageRequested()
            background: Rectangle {
                radius: width / 2 * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)
                color: Qt.alpha(Kirigami.Theme.textColor, arrow.pressed ? 0.2 : arrow.hovered ? 0.12 : 0)
                border.width: arrow.visualFocus ? 2 : 0
                border.color: Kirigami.Theme.focusColor
            }
            contentItem: Item {
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.small
                    height: width
                    source: "go-next-symbolic"
                    isMask: true
                    color: Kirigami.Theme.textColor
                    opacity: 0.6
                }
            }
        }
    }
}
