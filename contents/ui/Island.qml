// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Dynamic island: a small window next to the panel. It appears by itself for a
// few seconds when the music, the network, the battery or a USB drive changes
// ("notice"), and grows to show the controls while hovered ("open").
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.mpris as Mpris

PlasmaCore.Dialog {
    id: island

    required property Controls controls
    required property Item widget
    // The cursor is over the panel icon.
    property bool widgetHovered: false
    // The full window already shows all of this.
    property bool blocked: false

    readonly property var settings: Plasmoid.configuration
    readonly property bool animated: settings.showAnimations && Kirigami.Units.longDuration > 0
    readonly property var player: mpris.currentPlayer
    readonly property bool playing: Boolean(player) && player.playbackStatus === Mpris.PlaybackStatus.Playing

    property string mode: "" // "", "notice" or "open"
    // What is being announced: { kind, icon, title, detail, on }
    property var notice: ({ kind: "" })
    // The ones waiting their turn
    property var queue: []

    function announce(what: var): void {
        const quiet = controls.backends.DoNotDisturbControl?.active ?? false;
        if (blocked || quiet || mode === "open") {
            return;
        }
        if (mode === "notice" && notice.kind !== what.kind) {
            queue = [...queue.filter(other => other.kind !== what.kind), what];
            return;
        }
        notice = what;
        if (mode === "") {
            place(settings.islandCentered);
        }
        mode = "notice";
        leave.restart();
    }
    function open(): void {
        if (blocked) {
            return;
        }
        leave.stop();
        if (mode === "") {
            place(false);
        }
        queue = [];
        mode = "open";
    }
    function close(): void {
        leave.stop();
        queue = [];
        mode = "";
    }

    // Center of the panel, or above the System Panel icon
    property real anchorX: 0
    function place(centered: bool): void {
        const view = widget.Window.window;
        const parent = centered && view ? view.contentItem : widget;
        visualParent = parent;
        // Dialog moves the window so that it fits on the screen; the island keeps
        // pointing at its place inside it.
        const left = widget.Screen.virtualX;
        const center = parent.mapToGlobal(parent.width / 2, 0).x;
        const x = Math.max(left, Math.min(left + widget.Screen.width - frame.width, center - frame.width / 2));
        anchorX = center - x;
    }

    onBlockedChanged: if (blocked) close()
    onWidgetHoveredChanged: {
        if (!widgetHovered) {
            enter.stop();
            if (mode === "open") {
                leave.restart();
            }
        } else if (settings.islandOnHover) {
            enter.restart();
        }
    }

    // --- Changes that are announced ---

    // On login everything "changes" at once; that is not announced.
    property bool ready: false

    property var known: ({})
    function snapshot(): var {
        const state = name => {
            const backend = controls.backends[name];
            return backend?.available ? [backend.active, backend.status].join("\n") : "";
        };
        const battery = controls.backends.BatteryStatus?.available ? controls.backends.BatteryStatus : null;
        return {
            song: playing ? [player.track, player.artist].join("\n") : "",
            wifi: state("WifiControl"),
            bluetooth: state("BluetoothControl"),
            power: battery ? String(battery.pluggedIn) : "",
            // 0: fine, 1: low, 2: at half of what is considered low
            low: !battery || battery.pluggedIn || battery.percent > settings.islandBatteryLevel ? 0 : battery.percent > settings.islandBatteryLevel / 2 ? 1 : 2,
            usb: controls.backends.UsbStatus?.devices ?? {},
            microphone: Array.from(controls.backends.MicrophoneUse?.apps ?? [])
        };
    }
    function remember(): void {
        const now = snapshot();
        // The song is remembered while paused: resuming it is not a change.
        known = Object.assign(now, { song: now.song || (known.song ?? "") });
    }
    readonly property var watched: snapshot()
    onWatchedChanged: if (ready) settle.restart()

    location: Plasmoid.location
    type: PlasmaCore.Dialog.Notification // below full-screen applications
    flags: Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
    backgroundHints: PlasmaCore.Dialog.NoBackground
    hideOnWindowDeactivate: false
    visible: mode !== "" || shape.opacity > 0

    mainItem: Item {
        id: frame

        readonly property int gap: Kirigami.Units.smallSpacing * 2
        readonly property real noticeHeight: Kirigami.Units.gridUnit * 2.6
        readonly property real openWidth: Kirigami.Units.gridUnit * 21
        readonly property real openHeight: panel.implicitHeight + Kirigami.Units.gridUnit * 1.2
        readonly property bool tall: island.mode === "open" || shape.height > noticeHeight + 1
        readonly property bool onTop: Plasmoid.location === PlasmaCore.Types.TopEdge

        width: openWidth + gap * 2
        // While it only announces, it covers no more than what is seen.
        height: (tall ? openHeight : noticeHeight) + gap * 2

        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window

        Rectangle {
            id: shape

            readonly property bool open: island.mode === "open"
            readonly property real targetWidth: open ? frame.openWidth : island.mode === "notice" ? Math.min(frame.openWidth, row.implicitWidth + Kirigami.Units.gridUnit * 1.4) : frame.noticeHeight
            readonly property real targetHeight: open ? frame.openHeight : frame.noticeHeight

            x: Math.max(frame.gap, Math.min(frame.width - width - frame.gap, island.anchorX - width / 2))
            y: frame.onTop ? frame.gap : frame.height - height - frame.gap
            width: targetWidth
            height: targetHeight
            opacity: island.mode === "" ? 0 : 1
            radius: Math.min(height / 2, Kirigami.Units.gridUnit * 1.3) * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)
            color: Kirigami.Theme.backgroundColor
            border.width: 1
            border.color: Qt.alpha(Kirigami.Theme.textColor, 0.14)
            clip: true

            Behavior on width { enabled: island.animated; NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }
            Behavior on height { enabled: island.animated; NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }
            Behavior on opacity { enabled: island.animated; NumberAnimation { duration: 180 } }

            HoverHandler {
                id: hover
                onHoveredChanged: {
                    if (hovered) {
                        leave.stop();
                        if (island.mode === "notice") {
                            grow.restart();
                        }
                    } else {
                        grow.stop();
                        if (island.mode !== "") {
                            leave.restart();
                        }
                    }
                }
            }
            TapHandler {
                enabled: island.mode === "notice"
                onTapped: island.open()
            }

            // Notice
            RowLayout {
                id: row
                anchors.centerIn: parent
                width: Math.min(implicitWidth, frame.openWidth - Kirigami.Units.gridUnit * 1.4)
                height: frame.noticeHeight
                spacing: Kirigami.Units.gridUnit * 0.6
                opacity: shape.open || island.mode === "" ? 0 : 1
                visible: opacity > 0
                Behavior on opacity { enabled: island.animated; NumberAnimation { duration: 140 } }

                Rectangle {
                    implicitWidth: Kirigami.Units.gridUnit * 1.8
                    implicitHeight: implicitWidth
                    radius: island.notice.kind === "music" ? Kirigami.Units.gridUnit * 0.45 : width / 2
                    color: island.notice.alert ? Kirigami.Theme.negativeTextColor : island.notice.on ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.12)
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: Kirigami.Units.iconSizes.small
                        height: width
                        source: island.notice.icon ?? ""
                        isMask: true
                        color: island.notice.alert ? Kirigami.Theme.backgroundColor : island.notice.on ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                    }
                    Kirigami.ShadowedImage {
                        anchors.fill: parent
                        visible: island.notice.kind === "music" && status === Image.Ready
                        radius: parent.radius
                        source: island.notice.kind === "music" ? island.player?.artUrl ?? "" : ""
                        sourceSize: Qt.size(96, 96)
                        fillMode: Image.PreserveAspectCrop
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -1
                    PC3.Label {
                        Layout.fillWidth: true
                        text: island.notice.title ?? ""
                        textFormat: Text.PlainText
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    PC3.Label {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: island.notice.detail ?? ""
                        textFormat: Text.PlainText
                        font: Kirigami.Theme.smallFont
                        opacity: 0.75
                        elide: Text.ElideRight
                    }
                }
                SoundBars {
                    visible: island.notice.kind === "music"
                    Layout.leftMargin: Kirigami.Units.smallSpacing
                    barHeight: Kirigami.Units.gridUnit * 0.9
                    color: Kirigami.Theme.highlightColor
                    running: island.playing && island.animated && island.mode === "notice"
                }
            }

            // Controls
            ColumnLayout {
                id: panel
                anchors.horizontalCenter: parent.horizontalCenter
                y: Kirigami.Units.gridUnit * 0.6
                width: frame.openWidth - Kirigami.Units.gridUnit * 1.2
                spacing: Kirigami.Units.gridUnit * 0.5
                opacity: shape.open ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { enabled: island.animated; NumberAnimation { duration: 200 } }

                Loader {
                    id: media
                    Layout.fillWidth: true
                    source: "controls/MediaCard.qml"
                    Binding { target: media.item; property: "active"; value: shape.open; when: media.status === Loader.Ready }
                    Connections {
                        target: media.item
                        ignoreUnknownSignals: true
                        function onDone(): void { island.close(); }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: panel.spacing
                    uniformCellSizes: true
                    visible: (island.controls.backends.WifiControl?.available || island.controls.backends.BluetoothControl?.available) ?? false
                    Repeater {
                        model: ["WifiControl", "BluetoothControl"]
                        ToggleCard {
                            required property string modelData
                            backend: island.controls.backends[modelData] ?? null
                            Layout.fillWidth: true
                            onDone: island.close()
                        }
                    }
                }
                Loader {
                    id: volume
                    Layout.fillWidth: true
                    visible: status === Loader.Ready && item.available
                    source: "controls/VolumeSlider.qml"
                }
            }
        }

        Mpris.Mpris2Model { id: mpris }

        Timer { id: enter; interval: 300; onTriggered: island.open() }
        Timer { id: grow; interval: 120; onTriggered: island.open() }
        Timer {
            id: leave
            interval: island.mode === "open" ? 450 : Plasmoid.configuration.islandSeconds * 1000
            onTriggered: {
                if (island.mode === "notice" && island.queue.length > 0) {
                    const [next, ...rest] = island.queue;
                    island.queue = rest;
                    island.notice = next;
                    restart();
                } else if (!hover.hovered && !island.widgetHovered) {
                    island.close();
                }
            }
        }
        Timer { interval: 6000; running: true; onTriggered: { island.remember(); island.ready = true; } }
        // The title, the artist and the cover do not arrive at once, nor do the network and its name.
        Timer {
            id: settle
            interval: 700
            onTriggered: {
                const before = island.known;
                const now = island.snapshot();
                island.remember();
                const status = (kind, name) => {
                    const backend = island.controls.backends[name];
                    island.announce({ kind: kind, icon: backend.iconName, title: backend.title, detail: backend.status, on: backend.active });
                };
                const settings = island.settings;
                const battery = island.controls.backends.BatteryStatus;
                if (settings.islandBattery && now.low > before.low) {
                    island.announce({ kind: "low", icon: "battery-caution-symbolic", title: i18n("Battery low"), detail: battery.status, on: true, alert: true });
                }
                if (settings.islandPower && now.power && before.power && now.power !== before.power) {
                    island.announce({ kind: "power", icon: battery.iconName, title: battery.pluggedIn ? i18n("Charger connected") : i18n("Charger disconnected"), detail: battery.status, on: battery.pluggedIn });
                }
                if (settings.islandUsb) {
                    const added = Object.keys(now.usb).find(path => !(path in before.usb));
                    const removed = Object.keys(before.usb).find(path => !(path in now.usb));
                    if (added || removed) {
                        island.announce({ kind: "usb", icon: "drive-removable-media-usb-symbolic", title: added ? i18n("USB connected") : i18n("USB disconnected"), detail: added ? now.usb[added] : before.usb[removed], on: Boolean(added) });
                    }
                }
                const recording = now.microphone.filter(app => !before.microphone.includes(app));
                if (settings.islandMicrophone && recording.length > 0) {
                    island.announce({ kind: "microphone", icon: "microphone-sensitivity-high-symbolic", title: i18n("Microphone in use"), detail: recording.join(", "), on: true });
                }
                if (settings.islandWifi && now.wifi && before.wifi && now.wifi !== before.wifi) {
                    status("wifi", "WifiControl");
                }
                if (settings.islandBluetooth && now.bluetooth && before.bluetooth && now.bluetooth !== before.bluetooth) {
                    status("bluetooth", "BluetoothControl");
                }
                if (settings.islandMusic && now.song.trim() && now.song !== before.song) {
                    island.announce({ kind: "music", icon: "emblem-music-symbolic", title: island.player.track || island.player.identity, detail: island.player.artist || island.player.identity, on: false });
                }
            }
        }
    }
}
