// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ConfigPage {
    id: page

    property alias cfg_showActiveSettings: activeSettings.checked
    property var cfg_trayItems: []
    property alias cfg_trayShowInactive: showInactive.checked
    property alias cfg_showAppIcons: appIcons.checked
    property var cfg_hiddenApps: []
    property int cfg_trayIconSize
    property alias cfg_traySpacing: spacing.value

    keys: ["showActiveSettings", "trayItems", "trayShowInactive", "showAppIcons", "hiddenApps", "trayIconSize", "traySpacing"]

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Icon size:")
            model: [
                { text: i18nc("icon size", "Small"), value: 16 },
                { text: i18nc("icon size", "Medium"), value: 22 },
                { text: i18nc("icon size", "Large"), value: 32 },
                { text: i18nc("icon size", "Very large"), value: 48 }
            ]
            textRole: "text"
            currentIndex: model.findIndex(size => size.value === page.cfg_trayIconSize)
            onActivated: index => page.cfg_trayIconSize = model[index].value
        }
        QQC2.Slider {
            id: spacing
            Kirigami.FormData.label: i18n("Space between icons: %1 px", value * 2)
            implicitWidth: Kirigami.Units.gridUnit * 14
            from: 0
            to: 12
            stepSize: 1
            snapMode: QQC2.Slider.SnapAlways
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Settings")
        }
        QQC2.CheckBox {
            id: activeSettings
            text: i18n("Show active settings")
        }
        QQC2.CheckBox {
            id: showInactive
            enabled: activeSettings.checked
            text: i18n("Also show the ones that are off, dimmed")
        }
        ConfigOrder {
            enabled: activeSettings.checked
            Kirigami.FormData.label: i18n("Icons:")
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            choices: ["org.kde.plasma.clipboard", "org.kde.plasma.notifications", "DoNotDisturbControl", "AwakeControl", "NightLightControl", "PowerProfileControl", "BluetoothControl", "BatteryStatus", "WifiControl", "BrightnessStatus", "VolumeStatus"]
            selected: page.cfg_trayItems
            onEdited: selected => page.cfg_trayItems = selected
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Applications")
        }
        QQC2.CheckBox {
            id: appIcons
            text: i18n("Show icons of running applications")
        }
        Loader {
            id: apps
            Kirigami.FormData.label: i18n("Visible applications:")
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            enabled: appIcons.checked
            source: "ConfigApps.qml"
            Binding { target: apps.item; property: "hidden"; value: page.cfg_hiddenApps; when: apps.status === Loader.Ready }
            Connections {
                target: apps.item
                ignoreUnknownSignals: true
                function onEdited(hidden: var): void { page.cfg_hiddenApps = hidden; }
            }
        }
    }
}
