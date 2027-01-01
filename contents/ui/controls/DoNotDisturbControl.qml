// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.notificationmanager as NotificationManager

Item {
    readonly property bool available: true
    readonly property bool active: {
        const until = settings.notificationsInhibitedUntil;
        return until && !isNaN(until.getTime()) && until.getTime() > Date.now();
    }
    readonly property string iconName: active ? "notifications-disabled" : "notifications"
    readonly property string title: i18n("Do Not Disturb")
    readonly property string status: active ? i18n("On") : i18n("Off")
    readonly property string kcm: "kcm_notifications"
    readonly property string middleHint: active ? i18n("Middle-click to turn off Do Not Disturb") : i18n("Middle-click to turn on Do Not Disturb")
    function middleClick(): void { toggle(); }

    function toggle(): void {
        if (active) {
            settings.notificationsInhibitedUntil = undefined;
        } else {
            // Igual que Plasma: "hasta que lo apague" es una fecha dentro de un año.
            const until = new Date();
            until.setFullYear(until.getFullYear() + 1);
            settings.notificationsInhibitedUntil = until;
        }
        settings.save();
    }

    NotificationManager.Settings { id: settings }
}
