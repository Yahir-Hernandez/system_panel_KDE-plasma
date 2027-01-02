// SPDX-License-Identifier: LGPL-2.0-or-later
// Applications that are recording with the microphone.
import QtQml
import QtQuick
import org.kde.plasma.private.volume

Item {
    id: use

    property list<string> apps: []
    readonly property bool available: true
    readonly property bool active: apps.length > 0
    readonly property string iconName: "microphone-sensitivity-high"
    readonly property string title: i18n("Microphone in use")
    readonly property string status: apps.join(", ")

    function update(): void {
        const microphones = new Set();
        for (let i = 0; i < sources.count; ++i) {
            microphones.add(sources.objectAt(i)?.index);
        }
        const names = [];
        for (let i = 0; i < streams.count; ++i) {
            const stream = streams.objectAt(i);
            const name = stream?.name ?? "";
            // Plasma listens to the microphone to draw its level.
            // And whoever records what is playing uses none: its source is not in the list.
            if (name !== "" && name !== "plasmashell" && microphones.has(stream.source) && !names.includes(name)) {
                names.push(name);
            }
        }
        apps = names;
    }

    Instantiator {
        id: sources
        model: SourceModel {}
        delegate: QtObject {
            required property var model
            readonly property int index: model.Index
        }
        onObjectAdded: Qt.callLater(use.update)
        onObjectRemoved: Qt.callLater(use.update)
    }
    Instantiator {
        id: streams
        model: PulseObjectFilterModel {
            filters: [{ role: "VirtualStream", value: false }]
            sourceModel: SourceOutputModel {}
        }
        delegate: QtObject {
            required property var model
            readonly property string name: model.Client?.properties["application.name"] ?? model.Client?.name ?? model.Name ?? ""
            readonly property int source: model.DeviceIndex ?? -1
            onNameChanged: Qt.callLater(use.update)
            onSourceChanged: Qt.callLater(use.update)
        }
        onObjectAdded: Qt.callLater(use.update)
        onObjectRemoved: Qt.callLater(use.update)
    }
}
