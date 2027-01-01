// SPDX-License-Identifier: LGPL-2.0-or-later
// Modo presentación: ni se apaga la pantalla ni se suspende el equipo.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: control

    property int cookie: -1
    property bool waiting: false
    readonly property bool available: watcher.registered
    readonly property bool active: cookie >= 0
    readonly property string iconName: "system-suspend-inhibited"
    readonly property string title: i18n("Keep Awake")
    readonly property string status: active ? i18n("Screen stays on") : i18n("Off")
    readonly property string middleHint: active ? i18n("Middle-click to allow sleep again") : i18n("Middle-click to keep the computer awake")
    function middleClick(): void { toggle(); }
    readonly property string kcm: "kcm_powerdevilprofilesconfig"

    function call(member: string, args: list<var>, signature: string): var {
        return DBus.SessionBus.asyncCall({
            service: "org.kde.Solid.PowerManagement.PolicyAgent",
            path: "/org/kde/Solid/PowerManagement/PolicyAgent",
            iface: "org.kde.Solid.PowerManagement.PolicyAgent",
            member: member, arguments: args, signature: signature
        });
    }

    function toggle(): void {
        if (waiting) {
            return;
        }
        if (active) {
            call("ReleaseInhibition", [new DBus.uint32(cookie)], "(u)");
            cookie = -1;
            return;
        }
        waiting = true;
        // 1 = no suspender, 4 = no apagar la pantalla
        const reply = call("AddInhibition", [new DBus.uint32(1 | 4), i18n("System Panel"), i18n("Keep Awake is on")], "(uss)");
        reply.finished.connect(() => {
            waiting = false;
            if (reply.isError) {
                console.warn("System Panel:", reply.error.message);
            } else {
                cookie = Number(reply.value);
            }
        });
    }

    DBus.DBusServiceWatcher {
        id: watcher
        busType: DBus.BusType.Session
        watchedService: "org.kde.Solid.PowerManagement.PolicyAgent"
        // Si el servicio se reinicia, el bloqueo anterior ya no existe.
        onRegisteredChanged: if (!registered) control.cookie = -1
    }
}
