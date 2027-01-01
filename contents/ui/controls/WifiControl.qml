// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    readonly property bool available: devices.wirelessDeviceAvailable
    readonly property bool active: connections.wirelessEnabled && connections.wirelessHwEnabled
    readonly property string iconName: active && wireless.wifiSSID ? "network-wireless" : "network-wireless-disconnected"
    readonly property string title: i18n("Wi-Fi")
    readonly property string status: !active ? i18n("Off") : wireless.wifiSSID || i18n("Not connected")
    readonly property string kcm: "kcm_networkmanagement"

    function toggle(): void { handler.enableWireless(!connections.wirelessEnabled); }

    PlasmaNM.Handler { id: handler }
    PlasmaNM.AvailableDevices { id: devices }
    PlasmaNM.EnabledConnections { id: connections }
    PlasmaNM.WirelessStatus { id: wireless }
}
