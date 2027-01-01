// SPDX-License-Identifier: LGPL-2.0-or-later
// Modo presentación: ni se apaga la pantalla ni se suspende el equipo. Es el
// mismo bloqueo que el de la batería de KDE, así que los dos van siempre a la par.
import QtQuick
import org.kde.plasma.private.batterymonitor
import org.kde.plasma.workspace.dbus as DBus

Item {
    property Item controls: null
    readonly property bool available: watcher.registered
    readonly property bool active: inhibition.isManuallyInhibited
    readonly property string iconName: "system-suspend-inhibited"
    readonly property string title: i18n("Keep Awake")
    readonly property string status: active ? i18n("Screen stays on") : i18n("Off")
    readonly property string middleHint: active ? i18n("Middle-click to allow sleep again") : i18n("Middle-click to keep the computer awake")
    readonly property string kcm: "kcm_powerdevilprofilesconfig"

    function middleClick(): void { toggle(); }
    // KDE muestra el aviso en pantalla al cambiarlo.
    function toggle(): void { active ? inhibition.uninhibit() : inhibition.inhibit(i18n("Keep Awake is on")); }

    InhibitionControl {
        id: inhibition
        isSilent: false
        onIsManuallyInhibitedErrorChanged: {
            if (isManuallyInhibitedError) {
                isManuallyInhibitedError = false;
                controls?.osd("dialog-error", i18n("Sleep could not be changed"));
            }
        }
    }
    DBus.DBusServiceWatcher {
        id: watcher
        busType: DBus.BusType.Session
        watchedService: "org.kde.Solid.PowerManagement"
    }
}
