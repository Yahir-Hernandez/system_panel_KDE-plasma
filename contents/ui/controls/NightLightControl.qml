// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: control

    readonly property bool available: Boolean(night.properties.available)
    readonly property bool configured: Boolean(night.properties.enabled)
    readonly property bool active: configured && Boolean(night.properties.running) && !Boolean(night.properties.inhibited)
    readonly property string iconName: active ? "redshift-status-on" : "redshift-status-off"
    readonly property string title: i18n("Night Light")
    readonly property string status: !configured ? i18n("Not set up") : active ? i18n("On") : i18n("Paused")
    readonly property string kcm: "kcm_nightlight"
    readonly property string middleHint: !configured ? "" : active ? i18n("Middle-click to suspend Night Light") : i18n("Middle-click to resume Night Light")
    function middleClick(): void {
        if (configured) {
            toggle();
        }
    }
    // Sin configurar, el botón abre Preferencias y la ventana debe quitarse.
    readonly property bool closesWindow: !configured

    function toggle(): void {
        if (!configured) {
            KCMUtils.KCMLauncher.openSystemSettings(kcm);
            return;
        }
        // El atajo global de KWin existe en todas las versiones de Plasma 6;
        // los métodos de su interfaz D-Bus cambian entre versiones.
        DBus.SessionBus.asyncCall({
            service: "org.kde.kglobalaccel",
            path: "/component/kwin",
            iface: "org.kde.kglobalaccel.Component",
            member: "invokeShortcut",
            arguments: ["Toggle Night Color"],
            signature: "(s)"
        });
    }

    DBus.Properties {
        id: night
        busType: DBus.BusType.Session
        service: "org.kde.KWin.NightLight"
        path: "/org/kde/KWin/NightLight"
        iface: "org.kde.KWin.NightLight"
    }
}
