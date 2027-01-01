// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

ColumnLayout {
    id: gauge
    property string title
    property string detail
    property real fraction: 0
    property color arcColor: Kirigami.Theme.highlightColor

    spacing: Kirigami.Units.smallSpacing

    Item {
        id: dial
        Layout.fillWidth: true
        Layout.fillHeight: true

        readonly property real size: Math.min(width, height)
        readonly property real stroke: Math.max(5, size * 0.09)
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
                startAngle: 135
                sweepAngle: 270 * sweep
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
            font.pixelSize: Math.max(12, dial.size * 0.23)
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }
    }
    PC3.Label {
        Layout.fillWidth: true
        text: gauge.title
        horizontalAlignment: Text.AlignHCenter
    }
    PC3.Label {
        Layout.fillWidth: true
        text: gauge.detail || " " // la línea vacía mantiene iguales los dos medidores
        horizontalAlignment: Text.AlignHCenter
        font: Kirigami.Theme.smallFont
        opacity: 0.75
        elide: Text.ElideRight
    }
}
