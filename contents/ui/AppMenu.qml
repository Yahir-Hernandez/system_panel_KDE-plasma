// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Menu of a tray application. The application publishes it over D-Bus
// (com.canonical.dbusmenu) and it is drawn here with Plasma's native menu.
import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: root

    property var current: null

    visible: false

    Component { id: menuComponent; PlasmaExtras.Menu {} }
    Component { id: itemComponent; PlasmaExtras.MenuItem {} }

    function request(message: var, done: var): void {
        const reply = DBus.SessionBus.asyncCall(message);
        reply.finished.connect(() => {
            done(reply.isError ? null : reply.values);
            reply.destroy();
        });
    }

    // fallback is called if the application does not publish a menu.
    function open(icon: Item, service: string, path: string, fallback: var): void {
        request({
            service: service, path: path, iface: "org.freedesktop.DBus.Properties",
            member: "Get", arguments: ["org.kde.StatusNotifierItem", "Menu"], signature: "(ss)"
        }, values => {
            const menuPath = values ? String(values[0]) : "";
            if (menuPath.length < 2 || menuPath === "/NO_DBUSMENU") {
                fallback();
                return;
            }
            const menuCall = (member, args, signature, done) => request({
                service: service, path: menuPath, iface: "com.canonical.dbusmenu",
                member: member, arguments: args, signature: signature
            }, done);
            // The application updates its menu before it is read; not all of them implement this.
            menuCall("AboutToShow", [new DBus.int32(0)], "(i)", () => {
                menuCall("GetLayout", [new DBus.int32(0), new DBus.int32(-1), []], "(iias)", layout => {
                    const entries = layout?.[1]?.[2] ?? [];
                    if (entries.length === 0) {
                        fallback();
                        return;
                    }
                    show(icon, entries, id => menuCall("Event",
                        [new DBus.int32(id), "clicked", new DBus.variant(""), new DBus.uint32(Math.floor(Date.now() / 1000))], "(isvu)", () => {}));
                });
            });
        });
    }

    function show(icon: Item, entries: var, clicked: var): void {
        current?.destroy();
        current = menuComponent.createObject(root, {
            visualParent: icon,
            placement: Plasmoid.location === PlasmaCore.Types.TopEdge ? PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
                     : Plasmoid.location === PlasmaCore.Types.LeftEdge ? PlasmaExtras.Menu.RightPosedTopAlignedPopup
                     : Plasmoid.location === PlasmaCore.Types.RightEdge ? PlasmaExtras.Menu.LeftPosedTopAlignedPopup
                     : PlasmaExtras.Menu.TopPosedLeftAlignedPopup
        });
        fill(current, entries, clicked);
        current.openRelative();
    }

    // Each entry is [id, properties, children].
    function fill(menu: var, entries: var, clicked: var): void {
        for (const [id, properties, children] of entries) {
            const text = name => String(properties[name] ?? "");
            const flag = name => text(name) !== "false";
            if (!flag("visible")) {
                continue;
            }
            const item = itemComponent.createObject(menu, {
                separator: text("type") === "separator",
                // On D-Bus the access key is marked with "_"; in Qt, with "&".
                text: text("label").replace(/&/g, "&&").replace(/_(.)/g, (match, letter) => letter === "_" ? "_" : "&" + letter),
                enabled: flag("enabled"),
                checkable: text("toggle-type") !== "",
                checked: text("toggle-state") === "1"
            });
            if (text("icon-name") !== "") {
                item.icon = text("icon-name");
            }
            menu.addMenuItem(item);
            if (text("children-display") === "submenu") {
                const submenu = menuComponent.createObject(item, { visualParent: item.action });
                fill(submenu, children, clicked);
            } else {
                item.clicked.connect(() => clicked(Number(id)));
            }
        }
    }
}
