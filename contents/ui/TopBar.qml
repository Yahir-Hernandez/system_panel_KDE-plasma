// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Layouts
import org.kde.coreaddons as KCoreAddons
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.components as Components
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Item {
    id: bar

    property bool active: false
    property date now: new Date()
    signal done()
    function closeMenu(): bool { return powerLoader.item ? powerLoader.item.closeMenu() : false; }

    readonly property var show: Plasmoid.configuration

    implicitHeight: Math.max(row.implicitHeight, center.implicitHeight)
    visible: show.showUser || show.showClock || show.showDate || show.showSettingsButton || show.showPowerButton

    Timer {
        interval: 1000
        repeat: true
        running: bar.active
        triggeredOnStart: true
        onTriggered: bar.now = new Date()
    }

    KCoreAddons.KUser { id: user }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing

        Components.Avatar {
            visible: bar.show.showUser
            implicitWidth: Kirigami.Units.gridUnit * 2
            implicitHeight: implicitWidth
            name: user.fullName || user.loginName
            source: user.faceIconUrl
        }
        ColumnLayout {
            visible: bar.show.showUser
            spacing: 0
            PC3.Label {
                text: user.fullName || user.loginName
                font.weight: Font.DemiBold
            }
            PC3.Label {
                text: user.host
                opacity: 0.7
                font: Kirigami.Theme.smallFont
            }
        }
        Item { Layout.fillWidth: true }
        PC3.ToolButton {
            visible: bar.show.showSettingsButton
            icon.name: "configure"
            text: i18n("System Settings")
            display: PC3.AbstractButton.IconOnly
            onClicked: { KCMUtils.KCMLauncher.openSystemSettings(""); bar.done(); }
            PC3.ToolTip { text: parent.text }
        }
        Loader {
            id: powerLoader
            visible: bar.show.showPowerButton
            source: "controls/PowerButton.qml"
            Connections {
                target: powerLoader.item
                ignoreUnknownSignals: true
                function onDone() { bar.done(); }
            }
        }
    }

    // Centrado en la ventana, no en el espacio que dejan los lados.
    RowLayout {
        id: center
        anchors.centerIn: parent
        spacing: Kirigami.Units.largeSpacing
        PC3.Label {
            visible: bar.show.showClock
            text: bar.now.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.7
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }
        PC3.Label {
            visible: bar.show.showDate
            text: bar.now.toLocaleDateString(Qt.locale(), Locale.LongFormat)
            opacity: 0.75
        }
    }
}
