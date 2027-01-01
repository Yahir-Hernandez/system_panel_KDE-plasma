// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.bluezqt as BluezQt

Item {
    readonly property var manager: BluezQt.Manager
    readonly property bool available: manager.bluetoothBlocked || manager.adapters.length > 0
    readonly property bool active: manager.bluetoothOperational
    readonly property string iconName: active ? "network-bluetooth" : "network-bluetooth-inactive"
    readonly property string title: i18n("Bluetooth")
    readonly property string status: {
        if (!active) {
            return i18n("Off");
        }
        const connected = manager.connectedDevices;
        return connected.length === 0 ? i18n("On")
             : connected.length === 1 ? connected[0].name
             : i18np("%1 device", "%1 devices", connected.length);
    }
    readonly property string kcm: "kcm_bluetooth"
    readonly property string middleHint: active ? i18n("Middle-click to turn off Bluetooth") : i18n("Middle-click to turn on Bluetooth")
    function middleClick(): void { toggle(); }

    function toggle(): void {
        const enable = !manager.bluetoothOperational;
        manager.bluetoothBlocked = !enable;
        manager.adapters.forEach(adapter => adapter.powered = enable);
    }
}
