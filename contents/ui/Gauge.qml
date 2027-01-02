// SPDX-License-Identifier: LGPL-2.0-or-later
// A gauge: the ring with the percentage and, next to it, the name and the detail.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Rectangle {
    id: gauge
    property string title
    property string detail
    property real fraction: 0
    property color arcColor: Kirigami.Theme.highlightColor

    // With detail: clicking it opens something more.
    property bool opens: false
    signal clicked()

    readonly property real inset: Kirigami.Units.gridUnit * 0.4

    radius: Kirigami.Units.gridUnit * 0.7 * Plasmoid.configuration.cornerRoundness / 100
    color: Qt.alpha(Kirigami.Theme.textColor, 0.06)

    PC3.AbstractButton {
        id: button
        anchors.fill: parent
        visible: gauge.opens
        text: i18n("Applications using the most: %1", gauge.title)
        onClicked: gauge.clicked()
        background: Rectangle {
            radius: gauge.radius
            color: Qt.alpha(Kirigami.Theme.textColor, button.pressed ? 0.12 : button.hovered ? 0.06 : 0)
            border.width: button.visualFocus ? 2 : 0
            border.color: Kirigami.Theme.focusColor
        }
        PC3.ToolTip { text: parent.text }
    }
    RowLayout {
        anchors.fill: parent
        anchors.margins: gauge.inset
        spacing: Kirigami.Units.gridUnit * 0.5

        Item {
            id: dial
            Layout.preferredWidth: size
            Layout.preferredHeight: size
            Layout.alignment: Qt.AlignVCenter

            readonly property real size: Math.min(gauge.height - gauge.inset * 2, gauge.width * 0.42)
            readonly property real stroke: Math.max(3.5, size * 0.09)
            property real shown: Math.max(0, Math.min(1, gauge.fraction))
            Behavior on shown {
                enabled: Plasmoid.configuration.showAnimations
                NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic }
            }

            component Arc: ShapePath {
                property real sweep: 1
                fillColor: "transparent"
                strokeWidth: dial.stroke
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: dial.width / 2
                    centerY: dial.height / 2
                    radiusX: (dial.size - dial.stroke) / 2
                    radiusY: radiusX
                    startAngle: -90
                    sweepAngle: 360 * sweep
                }
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                Arc { strokeColor: Qt.alpha(Kirigami.Theme.textColor, 0.12) }
                Arc { strokeColor: dial.shown > 0.002 ? gauge.arcColor : "transparent"; sweep: dial.shown }
            }
            PC3.Label {
                anchors.centerIn: parent
                text: i18n("%1%", Math.round(gauge.fraction * 100))
                font.pixelSize: Math.max(10, dial.size * (gauge.fraction >= 0.995 ? 0.21 : 0.24))
                font.weight: Font.DemiBold
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PC3.Label {
                Layout.fillWidth: true
                text: gauge.title
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            PC3.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: gauge.detail
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
        Kirigami.Icon {
            // In a narrow space, the room goes to the text.
            visible: gauge.opens && gauge.width > Kirigami.Units.gridUnit * 12
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
            source: "go-next-symbolic"
            opacity: 0.6
        }
    }
}
