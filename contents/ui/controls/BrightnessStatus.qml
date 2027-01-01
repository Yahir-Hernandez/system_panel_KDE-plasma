// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQml
import QtQuick
import org.kde.plasma.private.brightnesscontrolplugin

Item {
    readonly property bool available: control.isBrightnessAvailable && screens.count > 0
    readonly property bool active: available
    readonly property string iconName: "brightness-high-symbolic"
    // Como en KDE, el clic central de este icono controla la luz nocturna.
    property Item controls: null
    readonly property Item related: controls?.backends.NightLightControl ?? null
    readonly property string middleHint: related?.available ? related.middleHint : ""
    readonly property bool mark: related?.inhibited ?? false
    readonly property string note: mark ? i18n("Night Light suspended") : ""
    function middleClick(): void {
        if (related?.available) {
            related.middleClick();
        }
    }
    readonly property string title: i18n("Brightness")
    readonly property string status: {
        const lines = [];
        for (let i = 0; i < screens.count; ++i) {
            const screen = screens.objectAt(i);
            if (screen) {
                const level = i18n("%1%", screen.level);
                lines.push(screens.count > 1 ? i18nc("screen name: brightness", "%1: %2", screen.name, level) : level);
            }
        }
        return lines.join("\n");
    }
    readonly property string wheelHint: i18n("Scroll to adjust screen brightness")

    // Igual que el icono de brillo de KDE, con su mismo aviso en pantalla.
    function wheel(delta: real, small: bool): void {
        if (Math.abs(delta) < 120) {
            control.adjustBrightnessRatio(delta / 120 * 0.05); // panel táctil
        } else if (small) {
            control.adjustBrightnessStep(delta < 0 ? ScreenBrightnessControl.DecreaseSmall : ScreenBrightnessControl.IncreaseSmall);
        } else {
            control.adjustBrightnessStep(delta < 0 ? ScreenBrightnessControl.Decrease : ScreenBrightnessControl.Increase);
        }
    }

    ScreenBrightnessControl { id: control }
    Instantiator {
        id: screens
        model: control.displays
        QtObject {
            required property int brightness
            required property int maxBrightness
            required property var model
            readonly property string name: model.label ?? ""
            readonly property int level: maxBrightness > 0 ? Math.round(brightness / maxBrightness * 100) : 0
        }
    }
}
