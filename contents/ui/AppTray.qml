// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Iconos de las aplicaciones abiertas. Usa el mismo modelo que la bandeja de
// KDE, así que salen las mismas aplicaciones y con el mismo icono.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.private.systemtray as SystemTray
import org.kde.plasma.workspace.dbus as DBus

GridLayout {
    id: tray

    property bool vertical: false
    property int iconSize

    columns: vertical ? 1 : -1
    rows: vertical ? -1 : 1
    flow: vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
    columnSpacing: 0
    rowSpacing: 0

    AppMenu { id: menu }

    Repeater {
        model: SystemTray.StatusNotifierModel {}

        TrayIcon {
            id: app

            required property var model
            // "servicio/ruta/del/objeto"
            readonly property string address: model.DataEngineSource ?? ""
            readonly property string service: address.slice(0, address.indexOf("/"))
            readonly property string path: address.slice(address.indexOf("/"))
            readonly property bool attention: model.Status === "NeedsAttention"

            function call(member: string, args: list<var>, signature: string): var {
                return DBus.SessionBus.asyncCall({
                    service: service, path: path, iface: "org.kde.StatusNotifierItem",
                    member: member, arguments: args, signature: signature
                });
            }
            function openMenu(x: int, y: int): void {
                menu.open(app, service, path, () => call("ContextMenu", [new DBus.int32(x), new DBus.int32(y)], "(ii)"));
            }
            function activate(member: string, x: int, y: int): void {
                const reply = call(member, [new DBus.int32(x), new DBus.int32(y)], "(ii)");
                reply.finished.connect(() => {
                    // Hay aplicaciones que solo tienen menú.
                    if (reply.isError && member === "Activate") {
                        openMenu(x, y);
                    }
                    reply.destroy();
                });
            }

            // Las aplicaciones marcan como pasivo el icono que no hace falta ver.
            visible: model.Status !== "Passive" && !Array.from(Plasmoid.configuration.hiddenApps).includes(model.itemId ?? "")
            vertical: tray.vertical
            iconSize: tray.iconSize
            source: (attention && (model.AttentionIcon || model.AttentionIconName)) || model.Icon || model.IconName || "application-x-executable"
            highlighted: mouse.containsMouse
            mainText: model.ToolTipTitle || model.Title || model.Id || ""
            subText: model.ToolTipSubTitle ?? ""
            Accessible.role: Accessible.Button
            Accessible.name: mainText
            Accessible.onPressAction: activate("Activate", 0, 0)

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: event => {
                    app.hideImmediately();
                    const at = mapToGlobal(event.x, event.y);
                    if (event.button === Qt.RightButton || (event.button === Qt.LeftButton && app.model.ItemIsMenu)) {
                        app.openMenu(at.x, at.y);
                    } else {
                        app.activate(event.button === Qt.MiddleButton ? "SecondaryActivate" : "Activate", at.x, at.y);
                    }
                }
                onWheel: wheel => {
                    const horizontal = wheel.angleDelta.y === 0;
                    const delta = horizontal ? wheel.angleDelta.x : wheel.angleDelta.y;
                    if (delta !== 0) {
                        app.call("Scroll", [new DBus.int32(delta), horizontal ? "horizontal" : "vertical"], "(is)");
                    }
                }
            }
        }
    }
}
