// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Sound: where it plays and the volume of each application.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid
import org.kde.plasma.private.volume
import ".."

Flickable {
    id: page

    readonly property int normal: 65536 // 100% in PulseAudio and PipeWire

    // The outputs: each device, or each port if it has several (on many
    // laptops the speakers and the headphones are two ports of the same device).
    readonly property var outputs: {
        const list = [];
        for (let i = 0; i < sinks.count; ++i) {
            const sink = sinks.objectAt(i)?.sink;
            // Virtual ones (an equalizer, for example) only appear if they are in use.
            if (!sink || (sink.virtualDevice && sink !== PreferredDevice.sink)) {
                continue;
            }
            const ports = Array.from(sink.ports);
            const usable = ports.map((port, index) => index).filter(index => ports[index].availability !== Port.Unavailable);
            const named = usable.length > 1;
            for (const index of named ? usable : [sink.activePortIndex]) {
                const port = ports[index];
                list.push({
                    sink: sink,
                    port: named ? index : -1,
                    title: (named ? port.description : "") || sink.description || sink.name,
                    detail: named ? sink.description : "",
                    icon: iconFor(`${port?.name ?? ""} ${port?.description ?? ""} ${sink.formFactor ?? ""} ${sink.name} ${sink.description}`)
                });
            }
        }
        return list;
    }
    function iconFor(words: string): string {
        return /head-?set/i.test(words) ? "audio-headset"
             : /head-?phone|bluez/i.test(words) ? "audio-headphones"
             : /hdmi|displayport/i.test(words) ? "video-television" : "audio-speakers";
    }
    function isCurrent(output: var): bool {
        return output.sink === PreferredDevice.sink && (output.port < 0 || output.sink.activePortIndex === output.port);
    }
    function choose(output: var): void {
        if (output.port >= 0) {
            output.sink.activePortIndex = output.port;
        }
        output.sink.default = true;
    }

    // Each application only once, even if it plays through several streams
    // (the tabs of a browser, for example).
    property var apps: ({})
    property list<string> names: []
    function group(): void {
        const found = {};
        for (let i = 0; i < streams.count; ++i) {
            const stream = streams.objectAt(i);
            if (!stream?.sound) {
                continue;
            }
            if (!found[stream.app]) {
                found[stream.app] = { icon: "", media: stream.media, sounds: [] };
            }
            const app = found[stream.app];
            app.icon = app.icon || stream.icon;
            app.sounds.push(stream.sound);
        }
        apps = found;
        // The list is only rebuilt if it changed, so the slider being dragged is not released.
        const sorted = Object.keys(found).sort((a, b) => a.localeCompare(b));
        if (sorted.join("\n") !== names.join("\n")) {
            names = sorted;
        }
    }

    contentHeight: column.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    QQC2.ScrollBar.vertical: PC3.ScrollBar { visible: size < 1 }

    Instantiator {
        id: sinks
        model: PulseObjectFilterModel {
            filterOutInactiveDevices: true
            sourceModel: SinkModel {}
        }
        delegate: QtObject {
            required property var model
            readonly property var sink: model.PulseObject
        }
    }
    Instantiator {
        id: streams
        model: PulseObjectFilterModel {
            filters: [
                { role: "VirtualStream", value: false },
                { role: "Client", value: client => client?.name !== "libcanberra" }
            ]
            sourceModel: SinkInputModel {}
        }
        delegate: QtObject {
            required property var model
            readonly property var sound: model.PulseObject
            readonly property string app: model.Client?.name || model.Name || i18n("Unknown application")
            readonly property string icon: model.IconName ?? ""
            readonly property string media: {
                const name = String(sound?.properties["media.name"] ?? "");
                return /playback|audio|stream|alsa|pulse|pipewire/i.test(name) ? "" : name;
            }
            onAppChanged: Qt.callLater(page.group)
            onMediaChanged: Qt.callLater(page.group)
        }
        onObjectAdded: Qt.callLater(page.group)
        onObjectRemoved: Qt.callLater(page.group)
    }

    ColumnLayout {
        id: column
        width: page.width - (page.contentHeight > page.height ? Kirigami.Units.gridUnit * 0.8 : 0)
        spacing: Kirigami.Units.gridUnit * 0.5

        VolumeSlider { Layout.fillWidth: true; visible: available }

        SectionTitle {
            Layout.topMargin: Kirigami.Units.smallSpacing
            text: i18n("Output")
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            Repeater {
                model: page.outputs
                PC3.AbstractButton {
                    id: output
                    required property var modelData
                    readonly property bool current: page.isCurrent(modelData)
                    Layout.fillWidth: true
                    implicitHeight: Kirigami.Units.gridUnit * 2.5
                    padding: Kirigami.Units.gridUnit * 0.4
                    text: modelData.title
                    Accessible.role: Accessible.RadioButton
                    Accessible.checked: current
                    onClicked: page.choose(modelData)
                    background: Rectangle {
                        radius: Kirigami.Units.gridUnit * 0.7 * Plasmoid.configuration.cornerRoundness / 100
                        color: output.current ? Qt.alpha(Kirigami.Theme.highlightColor, output.hovered ? 0.28 : 0.2)
                             : Qt.alpha(Kirigami.Theme.textColor, output.pressed ? 0.16 : output.hovered ? 0.11 : 0.06)
                        border.width: output.visualFocus ? 2 : 0
                        border.color: Kirigami.Theme.focusColor
                    }
                    contentItem: RowLayout {
                        spacing: Kirigami.Units.gridUnit * 0.5
                        Kirigami.Icon {
                            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                            source: output.modelData.icon + "-symbolic"
                            fallback: output.modelData.icon
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: -1
                            PC3.Label {
                                Layout.fillWidth: true
                                text: output.text
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                            }
                            PC3.Label {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: output.modelData.detail
                                textFormat: Text.PlainText
                                font: Kirigami.Theme.smallFont
                                opacity: 0.7
                                elide: Text.ElideRight
                            }
                        }
                        Kirigami.Icon {
                            visible: output.current
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small
                            Layout.preferredHeight: Kirigami.Units.iconSizes.small
                            source: "checkmark"
                        }
                    }
                }
            }
        }

        SectionTitle {
            Layout.topMargin: Kirigami.Units.smallSpacing
            text: i18n("Applications")
        }
        PC3.Label {
            Layout.fillWidth: true
            visible: page.names.length === 0
            text: i18n("Applications show up here while they play sound.")
            wrapMode: Text.Wrap
            opacity: 0.7
        }
        Repeater {
            model: page.names
            RowLayout {
                id: entry
                required property string modelData
                readonly property var app: page.apps[modelData] ?? null
                readonly property var sounds: app?.sounds.filter(Boolean) ?? []
                readonly property bool muted: sounds.length > 0 && sounds.every(sound => sound.muted)
                readonly property int level: Math.round(Math.max(0, ...sounds.map(sound => sound.volume)) / page.normal * 100)
                Layout.fillWidth: true
                spacing: Kirigami.Units.gridUnit * 0.5

                Kirigami.Icon {
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                    source: entry.app?.icon || entry.modelData.toLowerCase()
                    fallback: "audio-volume-high"
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    PC3.Label {
                        Layout.fillWidth: true
                        text: entry.sounds.length === 1 && entry.app.media ? i18nc("application: what it is playing", "%1: %2", entry.modelData, entry.app.media) : entry.modelData
                        textFormat: Text.PlainText
                        font: Kirigami.Theme.smallFont
                        elide: Text.ElideRight
                    }
                    SliderRow {
                        Layout.fillWidth: true
                        implicitHeight: Kirigami.Units.gridUnit * 1.5
                        label: entry.modelData
                        iconName: entry.muted || entry.level === 0 ? "audio-volume-muted" : "audio-volume-high"
                        iconToolTip: entry.muted ? i18n("Unmute") : i18n("Mute")
                        dimmed: entry.muted
                        level: entry.level
                        onChanged: value => {
                            for (const sound of entry.sounds) {
                                sound.muted = false;
                                sound.volume = Math.round(value / 100 * page.normal);
                            }
                        }
                        onIconClicked: {
                            const mute = !entry.muted;
                            for (const sound of entry.sounds) {
                                sound.muted = mute;
                            }
                        }
                    }
                }
            }
        }
    }
}
