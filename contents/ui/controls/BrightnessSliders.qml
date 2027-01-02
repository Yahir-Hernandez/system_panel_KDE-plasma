// SPDX-License-Identifier: LGPL-2.0-or-later
// One slider for each display that allows changing its brightness.
import QtQuick
import QtQuick.Layouts
import ".."
import org.kde.plasma.private.brightnesscontrolplugin

ColumnLayout {
    readonly property int count: screens.count
    readonly property bool available: control.isBrightnessAvailable && screens.count > 0

    ScreenBrightnessControl {
        id: control
        isSilent: true
    }
    Repeater {
        id: screens
        model: control.displays
        SliderRow {
            id: row
            required property string displayName
            required property int brightness
            required property int maxBrightness
            required property var model

            Layout.fillWidth: true
            label: screens.count > 1 ? model.label : i18n("Brightness")
            iconName: "brightness-high"
            from: 1
            level: maxBrightness > 0 ? Math.round(brightness / maxBrightness * 100) : 0
            onChanged: value => control.setBrightness(displayName, Math.max(1, Math.round(value / 100 * maxBrightness)))
        }
    }
}
