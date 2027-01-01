// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.battery

Item {
    readonly property bool charging: battery.state === BatteryControlModel.Charging
    readonly property int percent: battery.percent
    readonly property bool pluggedIn: battery.pluggedIn
    readonly property real remaining: Number(battery.smoothedRemainingMsec)

    readonly property bool available: battery.hasInternalBatteries
    readonly property bool active: available
    readonly property string iconName: "battery-" + String(Math.round(percent / 10) * 10).padStart(3, "0") + (charging ? "-charging" : "")
    // Como en KDE, el clic central de este icono controla la suspensión.
    property Item controls: null
    readonly property Item related: controls?.backends.AwakeControl ?? null
    readonly property string middleHint: related?.available ? related.middleHint : ""
    readonly property bool mark: related?.active ?? false
    readonly property string note: mark ? i18n("The computer stays awake") : ""
    function middleClick(): void {
        if (related?.available) {
            related.middleClick();
        }
    }
    readonly property string title: i18n("Battery")
    readonly property string status: {
        const text = i18n("%1%", percent);
        if (battery.state === BatteryControlModel.FullyCharged) {
            return i18n("%1, full", text);
        }
        if (remaining > 0) {
            const time = KCoreAddons.Format.formatDuration(remaining, KCoreAddons.FormatTypes.HideSeconds);
            return charging ? i18n("%1, full in %2 h", text, time) : i18n("%1, %2 h left", text, time);
        }
        return charging ? i18n("%1, charging", text) : text;
    }

    // Lo mismo sin el porcentaje, para el medidor que ya lo muestra.
    readonly property string detail: {
        if (battery.state === BatteryControlModel.FullyCharged) {
            return i18n("Full");
        }
        if (remaining > 0) {
            const time = KCoreAddons.Format.formatDuration(remaining, KCoreAddons.FormatTypes.HideSeconds);
            return charging ? i18n("Full in %1 h", time) : i18n("%1 h left", time);
        }
        return charging ? i18n("Charging") : "";
    }

    BatteryControlModel { id: battery }
}
