// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Tarjeta de un control rápido.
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
    readonly property color foreground: on ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
    property bool hasPage: false
    signal pageRequested()
    signal done()

    visible: available
    implicitHeight: Kirigami.Units.gridUnit * 3.4
    padding: Kirigami.Units.gridUnit * 0.6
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
        radius: Kirigami.Units.gridUnit * 0.6 * Plasmoid.configuration.cornerRoundness / 100
        color: card.on ? Qt.lighter(Kirigami.Theme.highlightColor, card.hovered ? 1.08 : 1)
             : Qt.alpha(Kirigami.Theme.textColor, card.pressed ? 0.16 : card.hovered ? 0.12 : 0.07)
        border.width: card.visualFocus ? 2 : 0
        border.color: Kirigami.Theme.focusColor
    }
    contentItem: RowLayout {
        spacing: Kirigami.Units.gridUnit * 0.6
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            source: card.backend?.iconName ?? ""
            isMask: true
            color: card.foreground
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PC3.Label {
                Layout.fillWidth: true
                text: card.text
                color: card.foreground
                font.weight: Font.DemiBold
                fontSizeMode: Text.HorizontalFit
                minimumPointSize: Math.max(7, Kirigami.Theme.smallFont.pointSize * 0.9)
                elide: Text.ElideRight
            }
            PC3.Label {
                Layout.fillWidth: true
                text: card.backend?.status ?? ""
                textFormat: Text.PlainText
                color: card.foreground
                opacity: 0.8
                font: Kirigami.Theme.smallFont
                elide: Text.ElideRight
            }
        }
        // Abre el ajuste completo sin cambiar el estado del botón.
        PC3.AbstractButton {
            id: arrow
            visible: card.hasPage
            Layout.fillHeight: true
            Layout.rightMargin: -Kirigami.Units.smallSpacing
            implicitWidth: Kirigami.Units.gridUnit * 1.4
            text: i18n("More options for %1", card.text)
            Accessible.name: text
            onClicked: card.pageRequested()
            background: Rectangle {
                radius: Kirigami.Units.gridUnit * 0.4 * Plasmoid.configuration.cornerRoundness / 100
                color: Qt.alpha(card.foreground, arrow.pressed ? 0.25 : arrow.hovered ? 0.15 : 0)
                border.width: arrow.visualFocus ? 2 : 0
                border.color: card.foreground
            }
            contentItem: Item {
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.small
                    height: width
                    source: "go-next-symbolic"
                    isMask: true
                    color: card.foreground
                }
            }
        }
    }
}
