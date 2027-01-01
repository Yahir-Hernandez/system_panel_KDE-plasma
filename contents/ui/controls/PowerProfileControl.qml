// SPDX-License-Identifier: LGPL-2.0-or-later
// Cada clic pasa al siguiente perfil de energía disponible.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: control

    property list<string> profiles: []
    property string current: ""
    readonly property bool available: profiles.length > 1
    readonly property bool active: current === "performance" || current === "power-saver"
    readonly property string iconName: current === "performance" ? "battery-profile-performance"
                                     : current === "power-saver" ? "battery-profile-powersave" : "speedometer"
    readonly property string title: i18n("Power Profile")
    readonly property string status: current === "performance" ? i18n("Performance")
                                   : current === "power-saver" ? i18n("Power Saver")
                                   : current === "balanced" ? i18n("Balanced") : current
    readonly property string kcm: "kcm_powerdevilprofilesconfig"

    function call(member: string, args: list<var>, signature: string): var {
        return DBus.SessionBus.asyncCall({
            service: "org.kde.Solid.PowerManagement",
            path: "/org/kde/Solid/PowerManagement/Actions/PowerProfile",
            iface: "org.kde.Solid.PowerManagement.Actions.PowerProfile",
            member: member, arguments: args, signature: signature
        });
    }

    function load(): void {
        const choices = call("profileChoices", [], "");
        choices.finished.connect(() => { if (!choices.isError) profiles = Array.from(choices.value ?? [], String); });
        const now = call("currentProfile", [], "");
        now.finished.connect(() => { if (!now.isError) current = String(now.value); });
    }

    function toggle(): void {
        call("setProfile", [profiles[(profiles.indexOf(current) + 1) % profiles.length]], "(s)");
    }

    DBus.DBusServiceWatcher {
        id: watcher
        busType: DBus.BusType.Session
        watchedService: "org.kde.Solid.PowerManagement"
        onRegisteredChanged: if (registered) control.load()
    }
    Component.onCompleted: load()

    DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: "org.kde.Solid.PowerManagement"
        path: "/org/kde/Solid/PowerManagement/Actions/PowerProfile"
        iface: "org.kde.Solid.PowerManagement.Actions.PowerProfile"
        function dbuscurrentProfileChanged(profile: string): void { control.current = String(profile); }
        function dbusprofileChoicesChanged(choices: var): void { control.profiles = Array.from(choices ?? [], String); }
    }
}
