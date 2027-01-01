// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

ConfigPage {
    id: page

    property alias cfg_islandEnabled: enabledBox.checked
    property alias cfg_islandMusic: music.checked
    property alias cfg_islandWifi: wifi.checked
    property alias cfg_islandBluetooth: bluetooth.checked
    property alias cfg_islandSeconds: seconds.value
    property bool cfg_islandCentered
    property alias cfg_islandOnHover: hover.checked

    keys: ["islandEnabled", "islandMusic", "islandWifi", "islandBluetooth", "islandSeconds", "islandCentered", "islandOnHover"]

    Kirigami.FormLayout {
        QQC2.CheckBox { id: enabledBox; text: i18n("Use the dynamic island") }

        QQC2.CheckBox { id: music; enabled: enabledBox.checked; Kirigami.FormData.label: i18n("Show it when this changes:"); text: i18n("The song") }
        QQC2.CheckBox { id: wifi; enabled: enabledBox.checked; text: i18n("Wi-Fi") }
        QQC2.CheckBox { id: bluetooth; enabled: enabledBox.checked; text: i18n("Bluetooth") }

        QQC2.SpinBox {
            id: seconds
            enabled: enabledBox.checked
            Kirigami.FormData.label: i18n("Seconds on screen:")
            from: 2
            to: 15
        }
        QQC2.ComboBox {
            enabled: enabledBox.checked
            Kirigami.FormData.label: i18n("Position:")
            model: [i18n("Center of the panel"), i18n("Next to the icon")]
            currentIndex: page.cfg_islandCentered ? 0 : 1
            onActivated: index => page.cfg_islandCentered = index === 0
        }
        QQC2.CheckBox { id: hover; enabled: enabledBox.checked; Kirigami.FormData.label: i18n("Controls:"); text: i18n("Open when hovering the System Panel icon") }
    }
}
