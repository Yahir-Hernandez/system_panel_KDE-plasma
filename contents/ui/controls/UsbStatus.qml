// SPDX-License-Identifier: LGPL-2.0-or-later
// Flash drives and disks connected over USB, according to UDisks.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: usb

    // UDisks path: name
    property var devices: ({})
    readonly property bool available: true
    readonly property bool active: Object.keys(devices).length > 0

    readonly property string driveInterface: "org.freedesktop.UDisks2.Drive"

    function nameOf(interfaces: var): string {
        const drive = interfaces?.[driveInterface];
        if (!drive || String(drive.ConnectionBus ?? "") !== "usb") {
            return "";
        }
        return [drive.Vendor, drive.Model].map(part => String(part ?? "").trim()).filter(Boolean).join(" ") || i18n("Storage device");
    }
    function add(path: string, interfaces: var): void {
        const name = nameOf(interfaces);
        if (name !== "") {
            devices = Object.assign({}, devices, { [path]: name });
        }
    }

    Component.onCompleted: {
        const reply = DBus.SystemBus.asyncCall({
            service: "org.freedesktop.UDisks2", path: "/org/freedesktop/UDisks2",
            iface: "org.freedesktop.DBus.ObjectManager", member: "GetManagedObjects"
        });
        reply.finished.connect(() => {
            if (!reply.isError) {
                for (const path in reply.value) {
                    add(path, reply.value[path]);
                }
            }
            reply.destroy();
        });
    }

    DBus.SignalWatcher {
        busType: DBus.BusType.System
        service: "org.freedesktop.UDisks2"
        path: "/org/freedesktop/UDisks2"
        iface: "org.freedesktop.DBus.ObjectManager"
        function dbusInterfacesAdded(path: var, interfaces: var): void { usb.add(String(path), interfaces); }
        function dbusInterfacesRemoved(path: var, interfaces: var): void {
            const key = String(path);
            if (key in usb.devices && Array.from(interfaces, String).includes(usb.driveInterface)) {
                const left = Object.assign({}, usb.devices);
                delete left[key];
                usb.devices = left;
            }
        }
    }
}
