// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami

ConfigPage {
    id: page

    property string cfg_panelIcon
    property alias cfg_launcherColumns: columns.value
    property int cfg_launcherIconSize
    property bool cfg_startWithAll
    property bool cfg_sideOnLeft
    property alias cfg_backgroundOpacity: backgroundOpacity.value
    property alias cfg_cornerRoundness: roundness.value
    property alias cfg_showAnimations: animations.checked
    property alias cfg_showUser: user.checked
    property alias cfg_showClock: clock.checked
    property alias cfg_showDate: date.checked
    property alias cfg_showSettingsButton: settingsButton.checked
    property alias cfg_showPowerButton: powerButton.checked

    keys: ["panelIcon", "launcherColumns", "launcherIconSize", "startWithAll", "sideOnLeft", "backgroundOpacity", "cornerRoundness", "showAnimations", "showUser", "showClock", "showDate", "showSettingsButton", "showPowerButton"]

    KIconThemes.IconDialog {
        id: iconDialog
        onIconNameChanged: if (iconName) page.cfg_panelIcon = iconName
    }

    Kirigami.FormLayout {
        QQC2.Button {
            Kirigami.FormData.label: i18n("Panel icon:")
            icon.name: page.cfg_panelIcon
            text: i18n("Choose…")
            onClicked: iconDialog.open()
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Applications")
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("When opened, show:")
            model: [i18n("Favorites"), i18n("All applications")]
            currentIndex: page.cfg_startWithAll ? 1 : 0
            onActivated: index => page.cfg_startWithAll = index === 1
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Icon size:")
            textRole: "text"
            valueRole: "value"
            model: [
                { text: i18nc("icon size", "Small"), value: 32 },
                { text: i18nc("icon size", "Medium"), value: 48 },
                { text: i18nc("icon size", "Large"), value: 64 },
                { text: i18nc("icon size", "Very large"), value: 96 }
            ]
            currentIndex: model.findIndex(size => size.value === page.cfg_launcherIconSize)
            onActivated: index => page.cfg_launcherIconSize = model[index].value
        }
        QQC2.SpinBox {
            id: columns
            Kirigami.FormData.label: i18n("Columns:")
            from: 3
            to: 10
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Appearance")
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Settings and monitor:")
            model: [i18n("On the right"), i18n("On the left")]
            currentIndex: page.cfg_sideOnLeft ? 1 : 0
            onActivated: index => page.cfg_sideOnLeft = index === 1
        }
        QQC2.Slider {
            id: backgroundOpacity
            Kirigami.FormData.label: i18n("Background opacity: %1%", value)
            implicitWidth: Kirigami.Units.gridUnit * 14
            from: 30
            to: 100
            stepSize: 5
            snapMode: QQC2.Slider.SnapAlways
        }
        QQC2.Slider {
            id: roundness
            Kirigami.FormData.label: i18n("Rounded corners: %1%", value)
            implicitWidth: Kirigami.Units.gridUnit * 14
            from: 0
            to: 200
            stepSize: 25
            snapMode: QQC2.Slider.SnapAlways
        }
        QQC2.CheckBox {
            id: animations
            text: i18n("Use animations")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Top bar")
        }
        QQC2.CheckBox { id: user; Kirigami.FormData.label: i18n("Show:"); text: i18n("User") }
        QQC2.CheckBox { id: clock; text: i18n("Time") }
        QQC2.CheckBox { id: date; text: i18n("Date") }
        QQC2.CheckBox { id: settingsButton; text: i18n("System Settings button") }
        QQC2.CheckBox { id: powerButton; text: i18n("Power button") }
    }
}
