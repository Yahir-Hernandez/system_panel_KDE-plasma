// SPDX-License-Identifier: LGPL-2.0-or-later
// Último minuto de tráfico: descarga en el color de acento, subida en el del texto.
import QtQuick
import QtQuick.Layouts
import org.kde.coreaddons as KCoreAddons
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.quickcharts as Charts

ColumnLayout {
    id: network
    property real download: 0
    property real upload: 0
    property bool running: false
    property int interval: 2000
    readonly property int samples: Math.max(10, Math.round(60000 / interval))

    spacing: Kirigami.Units.smallSpacing

    component Rate: RowLayout {
        id: rate
        property color swatch
        property string name
        property real value
        spacing: Kirigami.Units.smallSpacing
        Rectangle {
            implicitWidth: Kirigami.Units.gridUnit * 0.5
            implicitHeight: implicitWidth
            radius: width / 2
            color: rate.swatch
        }
        PC3.Label {
            text: i18nc("Download/Upload, then a speed", "%1 %2/s", rate.name, KCoreAddons.Format.formatByteSize(rate.value))
            font: Kirigami.Theme.smallFont
            opacity: 0.85
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.gridUnit * 0.6
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            source: "network-wired"
        }
        PC3.Label { Layout.fillWidth: true; text: i18n("Network"); elide: Text.ElideRight }
        Rate { swatch: Kirigami.Theme.highlightColor; name: i18n("Down"); value: network.download }
        Rate { swatch: Kirigami.Theme.textColor; name: i18n("Up"); value: network.upload }
    }

    Charts.LineChart {
        Layout.fillWidth: true
        Layout.fillHeight: true
        direction: Charts.XYChart.ZeroAtEnd
        lineWidth: 1.5
        fillOpacity: 0.15
        interpolate: true
        // Con la red en reposo, unos bytes sueltos no deben parecer un pico.
        yRange { from: 0; minimum: 10240; automatic: true }
        xRange { from: 0; to: network.samples; automatic: false }
        colorSource: Charts.ArraySource { array: [Kirigami.Theme.highlightColor, Kirigami.Theme.textColor] }
        valueSources: [
            Charts.HistoryProxySource {
                source: Charts.SingleValueSource { value: network.download }
                maximumHistory: network.samples
                interval: network.running ? network.interval : 0
                fillMode: Charts.HistoryProxySource.FillFromStart
            },
            Charts.HistoryProxySource {
                source: Charts.SingleValueSource { value: network.upload }
                maximumHistory: network.samples
                interval: network.running ? network.interval : 0
                fillMode: Charts.HistoryProxySource.FillFromStart
            }
        ]
    }
}
