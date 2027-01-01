// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Los controles existen una sola vez y los comparten las tarjetas de la ventana
// y los iconos del panel, así ambos muestran siempre el mismo estado.
import QtQuick

Item {
    id: controls

    readonly property list<string> names: ["WifiControl", "BluetoothControl", "DoNotDisturbControl", "NightLightControl", "AwakeControl", "PowerProfileControl", "BatteryStatus", "VolumeStatus", "BrightnessStatus", "MicrophoneControl"]

    property var backends: ({})

    visible: false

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
