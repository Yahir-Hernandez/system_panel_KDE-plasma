// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Los controles existen una sola vez y los comparten las tarjetas de la ventana
// y los iconos del panel, así ambos muestran siempre el mismo estado.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: controls

    readonly property list<string> names: ["WifiControl", "BluetoothControl", "DoNotDisturbControl", "NightLightControl", "AwakeControl", "PowerProfileControl", "BatteryStatus", "VolumeStatus", "BrightnessStatus", "MicrophoneControl", "MicrophoneUse", "UsbStatus"]

    property var backends: ({})

    visible: false

    // El aviso en pantalla de KDE, el mismo que sale al cambiar el volumen
    function osd(icon: string, text: string): void {
        DBus.SessionBus.asyncCall({
            service: "org.kde.plasmashell", path: "/org/kde/osdService", iface: "org.kde.osdService",
            member: "showText", arguments: [icon, text], signature: "(ss)"
        });
    }

    // Cada control se carga desde su propio archivo: si un componente de Plasma
    // falta en el equipo, solo desaparece ese control.
    Repeater {
        model: controls.names
        Loader {
            required property string modelData
            source: "controls/" + modelData + ".qml"
            onLoaded: {
                if ("controls" in item) {
                    item.controls = controls;
                }
                controls.backends = Object.assign({}, controls.backends, { [modelData]: item });
            }
        }
    }
}
