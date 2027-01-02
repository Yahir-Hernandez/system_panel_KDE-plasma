// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: control

    readonly property bool available: Boolean(night.properties.available)
    readonly property bool configured: Boolean(night.properties.enabled)
    readonly property bool inhibited: configured && Boolean(night.properties.inhibited)
    readonly property bool active: configured && Boolean(night.properties.running) && !inhibited
    readonly property string iconName: active ? "redshift-status-on" : "redshift-status-off"
    readonly property string title: i18n("Night Light")
    readonly property string status: !configured ? i18n("Not set up") : active ? i18n("On") : i18n("Paused")
    readonly property string kcm: "kcm_nightlight"
    readonly property string middleHint: !configured ? i18n("Middle-click to set up Night Light") : inhibited ? i18n("Middle-click to resume Night Light") : i18n("Middle-click to suspend Night Light")
    function middleClick(): void { toggle(); }
    // When not set up, the button opens System Settings and the window must go away.
    readonly property bool closesWindow: !configured

    function toggle(): void {
        if (!configured) {
            KCMUtils.KCMLauncher.openSystemSettings(kcm);
            return;
        }
        // The same pause used by KDE's brightness setting. KWin shows the notice.
        if (!inhibited || NightLightInhibitor.inhibited) {
            NightLightInhibitor.toggleInhibition();
            return;
        }
        // KWin's keyboard shortcut paused it: only that shortcut can resume it.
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
