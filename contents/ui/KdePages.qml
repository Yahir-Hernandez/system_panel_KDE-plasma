// SPDX-License-Identifier: LGPL-2.0-or-later
//
// KDE settings (networks, Bluetooth, display...). They are the same items
// shown by the system tray: the panel is a Plasma containment, just like
// the tray, and creates each one the first time it is opened.
import QtQuick
import org.kde.draganddrop as DragDrop
import org.kde.plasma.plasmoid

Item {
    id: pages

    required property ContainmentItem host

    readonly property var info: names.info
    KdePageNames { id: names }

    // The small window opened by each panel icon
    readonly property var related: ({
        WifiControl: "org.kde.plasma.networkmanagement",
        BluetoothControl: "org.kde.plasma.bluetooth",
        DoNotDisturbControl: "org.kde.plasma.notifications",
        NightLightControl: "org.kde.plasma.brightness",
        AwakeControl: "org.kde.plasma.battery",
        PowerProfileControl: "org.kde.plasma.battery",
        BatteryStatus: "org.kde.plasma.battery",
        BrightnessStatus: "org.kde.plasma.brightness",
        VolumeStatus: "org.kde.plasma.volume"
    })

    signal added(string id)
    // The one in view, in the full window or in the small one
    property string shown: ""

    visible: false

    function find(id: string): Item {
        const applet = Array.from(Plasmoid.applets).find(applet => applet.pluginName === id);
        return applet ? host.itemFor(applet) : null;
    }

    // Plasma only lets QML create items as if they were dropped on top.
    function create(id: string): void {
        source.mimeData.setData("text/x-plasmoidservicename", id);
        host.processMimeData(source.mimeData, 0, 0);
    }

    DragDrop.DragArea { id: source; enabled: false }

    Connections {
        target: Plasmoid
        function onAppletAdded(applet: var): void {
            // Its visual part finishes being created after this signal.
            Qt.callLater(() => pages.added(applet.pluginName));
        }
    }
}
