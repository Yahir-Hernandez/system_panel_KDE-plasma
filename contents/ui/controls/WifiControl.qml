// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    readonly property bool available: devices.wirelessDeviceAvailable
    readonly property bool active: connections.wirelessEnabled && connections.wirelessHwEnabled
    readonly property bool airplane: PlasmaNM.Configuration.airplaneModeEnabled
    // In airplane mode the icon stays, so the mode can be turned off from there.
    readonly property bool pinned: airplane
    readonly property string iconName: airplane ? "network-flightmode-on-symbolic" : !active || !wireless.wifiSSID ? "network-wireless-disconnected"
        // The same icon as KDE's tray, with the signal. Plain "network-wireless"
        // is an opaque square in some icon themes.
        : connection.connectionIcon.startsWith("network-wireless") ? connection.connectionIcon.replace("-symbolic", "") + "-symbolic" : "network-wireless-signal-excellent-symbolic"
    readonly property string title: i18n("Wi-Fi")
    readonly property string status: airplane ? i18n("Airplane Mode") : !active ? i18n("Off") : wireless.wifiSSID || i18n("Not connected")
    readonly property string kcm: "kcm_networkmanagement"
    readonly property string middleHint: airplane ? i18n("Middle-click to turn off Airplane Mode") : i18n("Middle-click to turn on Airplane Mode")

    // The two steps KDE takes: turn the radios off or on and remember it.
    function middleClick(): void {
        const enable = !airplane;
        handler.enableAirplaneMode(enable);
        PlasmaNM.Configuration.airplaneModeEnabled = enable;
    }

    function toggle(): void { handler.enableWireless(!connections.wirelessEnabled); }

    PlasmaNM.Handler { id: handler }
    PlasmaNM.AvailableDevices { id: devices }
    PlasmaNM.EnabledConnections { id: connections }
    PlasmaNM.WirelessStatus { id: wireless }
    PlasmaNM.ConnectionIcon { id: connection }
}
