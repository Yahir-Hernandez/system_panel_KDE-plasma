// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Ajustes de KDE (redes, Bluetooth, pantalla...). Son los mismos elementos que
// muestra la bandeja del sistema: el panel es un contenedor de Plasma, igual
// que ella, y crea cada uno la primera vez que se abre.
import QtQuick
import org.kde.draganddrop as DragDrop
import org.kde.plasma.plasmoid

Item {
    id: pages

    required property ContainmentItem host

    readonly property var info: names.info
    KdePageNames { id: names }

    // La ventana pequeña que abre cada icono del panel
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
    // El que está a la vista, en la ventana completa o en la pequeña
    property string shown: ""

    visible: false

    function find(id: string): Item {
        const applet = Array.from(Plasmoid.applets).find(applet => applet.pluginName === id);
        return applet ? host.itemFor(applet) : null;
    }

    // Plasma solo deja crear elementos desde QML como si se soltaran encima.
    function create(id: string): void {
        source.mimeData.setData("text/x-plasmoidservicename", id);
        host.processMimeData(source.mimeData, 0, 0);
    }

    DragDrop.DragArea { id: source; enabled: false }

    Connections {
        target: Plasmoid
        function onAppletAdded(applet: var): void {
            // Su pieza visual termina de crearse después de esta señal.
            Qt.callLater(() => pages.added(applet.pluginName));
        }
    }
}
