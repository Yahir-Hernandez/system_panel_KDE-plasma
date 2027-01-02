// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Each control exists only once and is shared by the window's cards and the
// panel icons, so both always show the same state.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: controls

    readonly property list<string> names: ["WifiControl", "BluetoothControl", "DoNotDisturbControl", "NightLightControl", "AwakeControl", "PowerProfileControl", "BatteryStatus", "VolumeStatus", "BrightnessStatus", "MicrophoneControl", "MicrophoneUse", "UsbStatus"]

    property var backends: ({})

    visible: false

    // KDE's on-screen display, the same one that appears when changing the volume
    function osd(icon: string, text: string): void {
        DBus.SessionBus.asyncCall({
            service: "org.kde.plasmashell", path: "/org/kde/osdService", iface: "org.kde.osdService",
            member: "showText", arguments: [icon, text], signature: "(ss)"
        });
    }

    // Each control is loaded from its own file: if a Plasma component is
    // missing on the computer, only that control disappears.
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
