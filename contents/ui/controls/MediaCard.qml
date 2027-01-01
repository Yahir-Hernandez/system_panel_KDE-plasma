// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Reproductor con el diseño del centro de control de macOS. Controla cualquier
// aplicación que publique su reproducción por MPRIS, también los navegadores.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid
import org.kde.plasma.private.mpris as Mpris

Rectangle {
    id: card

    property bool active: false
    signal done()

    readonly property bool available: true
    readonly property var player: mpris.currentPlayer
    readonly property bool hasTrack: Boolean(player) && player.playbackStatus > Mpris.PlaybackStatus.Stopped
    readonly property bool playing: hasTrack && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool animated: active && Plasmoid.configuration.showAnimations && Kirigami.Units.longDuration > 0
    // MPRIS mide en microsegundos.
    readonly property real length: hasTrack ? Number(player.length) / 1e6 : 0
    readonly property real position: hasTrack ? Number(player.position) / 1e6 : 0
    readonly property string art: hasTrack ? player.artUrl : ""

    function time(seconds: real): string {
        const total = Math.max(0, Math.round(seconds));
        const pad = value => String(value).padStart(2, "0");
        const hours = Math.floor(total / 3600);
        const minutes = Math.floor(total / 60) % 60;
        return (hours > 0 ? hours + ":" + pad(minutes) : minutes) + ":" + pad(total % 60);
    }

    implicitHeight: content.implicitHeight + Kirigami.Units.gridUnit * 1.1
    radius: Kirigami.Units.gridUnit * 0.9 * Plasmoid.configuration.cornerRoundness / 100
    color: Qt.alpha(Kirigami.Theme.textColor, 0.07)

    Mpris.Mpris2Model {
        id: mpris
        property int players: 0
        function count(): void { players = rowCount() - 1; }
        onRowsInserted: count()
        onRowsRemoved: count()
        Component.onCompleted: count()
    }

    onActiveChanged: if (active && hasTrack) player.updatePosition()
    Timer {
        interval: 1000
        repeat: true
        running: card.active && card.playing
        triggeredOnStart: true
        onTriggered: card.player.updatePosition()
    }

    // Los colores de la portada, muy ampliados, tiñen la tarjeta. El velo del
    // color de fondo del tema mantiene legible el texto.
    Kirigami.ShadowedImage {
        anchors.fill: parent
        visible: card.art !== ""
        radius: card.radius
        source: card.art
        sourceSize: Qt.size(12, 12)
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill: parent
        visible: card.art !== ""
        radius: card.radius
        color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.62)
    }

    component RoundButton: PC3.AbstractButton {
        id: button
        property bool emphasized: true
        implicitWidth: Kirigami.Units.gridUnit * 2
        implicitHeight: implicitWidth
        opacity: enabled ? (emphasized ? 1 : 0.55) : 0.3
        Accessible.name: text
        background: Rectangle {
            radius: width / 2
            color: Qt.alpha(Kirigami.Theme.textColor, button.pressed ? 0.2 : button.hovered ? 0.12 : 0)
            border.width: button.visualFocus ? 2 : 0
            border.color: Kirigami.Theme.focusColor
        }
        PC3.ToolTip { text: button.text }
    }
    // Triángulo con las puntas redondeadas
    component Triangle: Shape {
        id: triangle
        property bool backwards: false
        preferredRendererType: Shape.CurveRenderer
        rotation: backwards ? 180 : 0
        ShapePath {
            fillColor: Kirigami.Theme.textColor
            strokeColor: Kirigami.Theme.textColor
            strokeWidth: 2
            joinStyle: ShapePath.RoundJoin
            startX: 1; startY: 1
            PathLine { x: triangle.width - 1; y: triangle.height / 2 }
            PathLine { x: 1; y: triangle.height - 1 }
            PathLine { x: 1; y: 1 }
        }
    }
    component SkipButton: RoundButton {
        id: skip
        property bool backwards: false
        contentItem: Item {
            Row {
                anchors.centerIn: parent
                Triangle { width: Kirigami.Units.gridUnit * 0.65; height: Kirigami.Units.gridUnit * 0.75; backwards: skip.backwards }
                Triangle { width: Kirigami.Units.gridUnit * 0.65; height: Kirigami.Units.gridUnit * 0.75; backwards: skip.backwards }
            }
        }
    }

    ColumnLayout {
        id: content
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: Kirigami.Units.gridUnit * 0.55 }
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.gridUnit * 0.6

            Kirigami.ShadowedRectangle {
                implicitWidth: Kirigami.Units.gridUnit * (card.hasTrack ? 2.7 : 1.8)
                implicitHeight: implicitWidth
                radius: Kirigami.Units.gridUnit * 0.5 * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)
                color: Qt.alpha(Kirigami.Theme.textColor, 0.1)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: parent.width * 0.6
                    height: width
                    source: card.hasTrack ? card.player.iconName || "emblem-music-symbolic" : "emblem-music-symbolic"
                    opacity: card.hasTrack ? 1 : 0.6
                }
                Kirigami.ShadowedImage {
                    anchors.fill: parent
                    visible: card.art !== "" && status === Image.Ready
                    radius: parent.radius
                    source: card.art
                    sourceSize: Qt.size(192, 192)
                    fillMode: Image.PreserveAspectCrop
                }
                // Barras que se mueven mientras suena, en una esquina de la portada
                Rectangle {
                    anchors { right: parent.right; bottom: parent.bottom; margins: 2 }
                    visible: card.playing
                    width: bars.width + 8
                    height: Kirigami.Units.gridUnit * 0.9
                    radius: height / 2
                    color: "#a0000000"
                    Row {
                        id: bars
                        anchors.centerIn: parent
                        spacing: 2
                        Repeater {
                            model: [0.6, 1, 0.75]
                            Item {
                                id: bar
                                required property real modelData
                                required property int index
                                property real phase: 0.6
                                width: 2
                                height: Kirigami.Units.gridUnit * 0.55
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width
                                    height: parent.height * bar.modelData * bar.phase
                                    radius: 1
                                    color: "white"
                                }
                                SequentialAnimation on phase {
                                    running: card.playing && card.animated
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 1; duration: 260 + bar.index * 75; easing.type: Easing.InOutSine }
                                    NumberAnimation { to: 0.35; duration: 320 + bar.index * 60; easing.type: Easing.InOutSine }
                                }
                            }
                        }
                    }
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PC3.Label {
                    Layout.fillWidth: true
                    text: card.hasTrack ? card.player.track || card.player.identity : i18n("Not playing")
                    textFormat: Text.PlainText
                    font.weight: card.hasTrack ? Font.Bold : Font.Normal
                    opacity: card.hasTrack ? 1 : 0.7
                    elide: Text.ElideRight
                }
                PC3.Label {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: card.hasTrack ? card.player.artist || card.player.album || (card.player.track ? card.player.identity : "") : ""
                    textFormat: Text.PlainText
                    opacity: 0.75
                    elide: Text.ElideRight
                }
                TapHandler {
                    enabled: card.hasTrack && card.player.canRaise
                    onTapped: { card.player.Raise(); card.done(); }
                }
                HoverHandler { enabled: card.hasTrack && card.player.canRaise; cursorShape: Qt.PointingHandCursor }
            }
            SkipButton {
                visible: card.hasTrack
                backwards: true
                text: i18n("Previous track")
                enabled: card.player?.canGoPrevious ?? false
                onClicked: card.player.Previous()
            }
            RoundButton {
                visible: card.hasTrack
                text: card.playing ? i18n("Pause") : i18n("Play")
                enabled: card.player ? (card.playing ? card.player.canPause : card.player.canPlay) : false
                onClicked: card.player.PlayPause()
                contentItem: Item {
                    Row {
                        anchors.centerIn: parent
                        visible: card.playing
                        spacing: Kirigami.Units.gridUnit * 0.28
                        Repeater {
                            model: 2
                            Rectangle { width: Kirigami.Units.gridUnit * 0.34; height: Kirigami.Units.gridUnit * 1.15; radius: 2; color: Kirigami.Theme.textColor }
                        }
                    }
                    Triangle {
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: 2
                        visible: !card.playing
                        width: Kirigami.Units.gridUnit * 1.05
                        height: Kirigami.Units.gridUnit * 1.15
                    }
                }
            }
            SkipButton {
                visible: card.hasTrack
                text: i18n("Next track")
                enabled: card.player?.canGoNext ?? false
                onClicked: card.player.Next()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: card.hasTrack
            spacing: Kirigami.Units.smallSpacing

            component Time: PC3.Label {
                Layout.preferredWidth: Math.max(implicitWidth, Kirigami.Units.gridUnit * 2)
                font: Kirigami.Theme.smallFont
                opacity: 0.8
            }
            RoundButton {
                implicitWidth: Kirigami.Units.gridUnit * 1.5
                readonly property int mode: card.player?.shuffle ?? 0
                visible: mode !== Mpris.ShuffleStatus.Unknown
                emphasized: mode === Mpris.ShuffleStatus.On
                text: i18n("Shuffle")
                contentItem: Item { Kirigami.Icon { anchors.centerIn: parent; width: Kirigami.Units.iconSizes.small; height: width; source: "media-playlist-shuffle"; isMask: true; color: Kirigami.Theme.textColor } }
                onClicked: card.player.shuffle = emphasized ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On
            }
            Time { text: card.time(seek.shown * card.length) }
            Item {
                id: seek
                readonly property bool usable: card.hasTrack && card.player.canSeek
                readonly property real shown: drag.pressed ? drag.fraction : Math.max(0, Math.min(1, card.position / card.length))
                Layout.fillWidth: true
                implicitHeight: Kirigami.Units.gridUnit
                Accessible.role: Accessible.ProgressBar
                Accessible.name: i18n("Position")

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: drag.containsMouse || drag.pressed ? 8 : 6
                    radius: height / 2
                    color: Qt.alpha(Kirigami.Theme.textColor, 0.22)
                    Rectangle {
                        width: parent.width * seek.shown
                        height: parent.height
                        radius: parent.radius
                        color: Kirigami.Theme.textColor
                    }
                }
                MouseArea {
                    id: drag
                    readonly property real fraction: Math.max(0, Math.min(1, mouseX / width))
                    anchors.fill: parent
                    enabled: seek.usable
                    hoverEnabled: true
                    preventStealing: true
                    onReleased: card.player.position = Math.round(fraction * card.length * 1e6)
                }
            }
            Time { text: "-" + card.time((1 - seek.shown) * card.length); horizontalAlignment: Text.AlignRight }
            RoundButton {
                implicitWidth: Kirigami.Units.gridUnit * 1.5
                readonly property int mode: card.player?.loopStatus ?? 0
                visible: mode !== Mpris.LoopStatus.Unknown
                emphasized: mode > Mpris.LoopStatus.None
                text: mode === Mpris.LoopStatus.Track ? i18n("Repeat track") : i18n("Repeat")
                contentItem: Item { Kirigami.Icon { anchors.centerIn: parent; width: Kirigami.Units.iconSizes.small; height: width; source: parent.parent.mode === Mpris.LoopStatus.Track ? "media-playlist-repeat-song" : "media-playlist-repeat"; isMask: true; color: Kirigami.Theme.textColor } }
                onClicked: card.player.loopStatus = mode === Mpris.LoopStatus.None ? Mpris.LoopStatus.Playlist : mode === Mpris.LoopStatus.Playlist ? Mpris.LoopStatus.Track : Mpris.LoopStatus.None
            }
            // La fila 0 de mpris es «el reproductor más reciente»; las demás, cada uno.
            RoundButton {
                implicitWidth: Kirigami.Units.gridUnit * 1.5
                visible: mpris.players > 1
                text: i18n("Switch player")
                contentItem: Item { Kirigami.Icon { anchors.centerIn: parent; width: Kirigami.Units.iconSizes.small; height: width; source: "exchange-positions-symbolic"; isMask: true; color: Kirigami.Theme.textColor } }
                onClicked: {
                    // La fila 0 repite uno de los demás: se salta el que ya se ve.
                    const before = card.player;
                    for (let i = 0; i < mpris.players && card.player === before; ++i) {
                        mpris.currentIndex = mpris.currentIndex % mpris.players + 1;
                    }
                }
            }
        }
    }
}
