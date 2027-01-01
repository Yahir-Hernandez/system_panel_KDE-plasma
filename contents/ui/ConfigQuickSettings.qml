// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

ConfigPage {
    id: page

    property var cfg_quickCards: []
    property var cfg_morePages: []
    property alias cfg_showMedia: media.checked
    property alias cfg_showVolume: volume.checked
    property alias cfg_showBrightness: brightness.checked

    keys: ["quickCards", "morePages", "showMedia", "showVolume", "showBrightness"]

    Kirigami.FormLayout {
        ConfigOrder {
            Kirigami.FormData.label: i18n("Buttons:")
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            choices: ["WifiControl", "BluetoothControl", "DoNotDisturbControl", "NightLightControl", "AwakeControl", "PowerProfileControl"]
            selected: page.cfg_quickCards
            onEdited: selected => page.cfg_quickCards = selected
        }
        QQC2.CheckBox { id: media; Kirigami.FormData.label: i18n("Music:"); text: i18n("Show what is playing") }
        QQC2.CheckBox { id: volume; Kirigami.FormData.label: i18n("Sliders:"); text: i18n("Volume") }
        QQC2.CheckBox { id: brightness; text: i18n("Brightness") }
        ConfigOrder {
            Kirigami.FormData.label: i18n("More settings:")
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            choices: [...Object.keys(names).filter(id => id.includes(".")), "MicrophoneControl"]
            selected: page.cfg_morePages
            onEdited: selected => page.cfg_morePages = selected
        }
    }
}
