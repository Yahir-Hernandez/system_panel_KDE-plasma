// SPDX-License-Identifier: LGPL-2.0-or-later
// Barras que se mueven mientras suena la música.
import QtQuick

Row {
    id: bars
    property real barHeight: 10
    property color color: "white"
    property bool running: false
    spacing: 2

    Repeater {
        model: [0.6, 1, 0.75]
        Item {
            id: bar
            required property real modelData
            required property int index
            property real phase: 0.6
            width: 2
            height: bars.barHeight
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: parent.height * bar.modelData * bar.phase
                radius: 1
                color: bars.color
            }
            SequentialAnimation on phase {
                running: bars.running
                loops: Animation.Infinite
                NumberAnimation { to: 1; duration: 260 + bar.index * 75; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.35; duration: 320 + bar.index * 60; easing.type: Easing.InOutSine }
            }
        }
    }
}
