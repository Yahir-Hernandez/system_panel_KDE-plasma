// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    readonly property bool available: devices.wirelessDeviceAvailable
    readonly property bool active: connections.wirelessEnabled && connections.wirelessHwEnabled
    readonly property bool airplane: PlasmaNM.Configuration.airplaneModeEnabled
    // En modo avión el icono se queda, para poder quitarlo desde ahí.
    readonly property bool pinned: airplane
    readonly property string iconName: airplane ? "network-flightmode-on-symbolic" : !active || !wireless.wifiSSID ? "network-wireless-disconnected"
        // El mismo icono que la bandeja de KDE, con la señal. «network-wireless» a
        // secas es un cuadro opaco en algunos temas de iconos.
        : connection.connectionIcon.startsWith("network-wireless") ? connection.connectionIcon.replace("-symbolic", "") + "-symbolic" : "network-wireless-signal-excellent-symbolic"
    readonly property string title: i18n("Wi-Fi")
    readonly property string status: airplane ? i18n("Airplane Mode") : !active ? i18n("Off") : wireless.wifiSSID || i18n("Not connected")
    readonly property string kcm: "kcm_networkmanagement"
    readonly property string middleHint: airplane ? i18n("Middle-click to turn off Airplane Mode") : i18n("Middle-click to turn on Airplane Mode")

    // Los dos pasos que da KDE: apagar o encender las antenas y recordarlo.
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
