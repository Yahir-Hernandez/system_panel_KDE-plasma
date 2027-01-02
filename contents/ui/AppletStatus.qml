// SPDX-License-Identifier: LGPL-2.0-or-later
//
// State of a KDE item for its panel icon. Unlike "More settings", it is
// created at startup: the notifications item is the one that shows the
// on-screen notices, and the clipboard item the one that keeps the history.
import QtQuick
import org.kde.plasma.plasmoid

Item {
    id: status

    required property string name
    required property KdePages pages
    property bool wanted: false
    property int badge: 0
    property Item applet: null

    // The KDE item lives, unseen, inside its icon: it uses that position to
    // decide which corner notices appear in. Without an icon, it uses the main one.
    property Item icon: null
    property Item fallback: null
    readonly property Item place: icon ?? fallback
    onPlaceChanged: settle()
    onAppletChanged: settle()
    function settle(): void {
        if (applet && place) {
            applet.parent = place;
            applet.anchors.fill = place;
            applet.opacity = 0;
            applet.enabled = false;
        }
    }

    // KDE asks to show the item, for example from a notice.
    signal openRequested()

    readonly property bool available: wanted && applet !== null
    readonly property bool active: available
    readonly property string iconName: {
        const icon = String(applet?.Plasmoid.icon ?? "");
        return icon === "" || icon.endsWith("-symbolic") ? icon : icon + "-symbolic";
    }
    readonly property string title: applet?.toolTipMainText || (pages.info[name]?.[0] ?? "")
    readonly property string status: applet?.toolTipSubText ?? ""

    visible: false

    function load(): void {
        applet = pages.find(name);
        if (!applet && wanted) {
            pages.create(name);
        }
    }

    onWantedChanged: start.restart()
    // Items from the previous session are restored first.
    Timer { id: start; interval: 800; running: true; onTriggered: status.load() }

    Connections {
        target: status.pages
        function onAdded(id: string): void {
            if (id === status.name && !status.applet) {
                status.applet = status.pages.find(id);
            }
        }
    }
    Connections {
        target: status.applet
        function onExpandedChanged(): void {
            if (status.applet.expanded && status.pages.shown !== status.name) {
                status.openRequested();
            }
        }
    }
}
