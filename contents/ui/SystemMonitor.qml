// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Monitor del sistema. Lee los mismos sensores que el Monitor del sistema de
// KDE, y solo mientras la ventana está abierta.
import QtQuick
import QtQuick.Layouts
import org.kde.coreaddons as KCoreAddons
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Panel {
    id: monitor

    property bool active: false
    property int interval: 2000
    signal done()

    readonly property var show: Plasmoid.configuration
    readonly property bool disksVisible: show.showDisks && diskTotal.number > 0
    readonly property bool batteryVisible: show.showBattery && batteryLoader.status === Loader.Ready && batteryLoader.item.available
    readonly property bool hasContent: show.showCpu || show.showMemory || disksVisible || batteryVisible || show.showNetwork

    function usageColor(fraction: real): color {
        return fraction > 0.9 ? Kirigami.Theme.negativeTextColor
             : fraction > 0.75 ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.highlightColor;
    }
    function bytes(value: var): string { return KCoreAddons.Format.formatByteSize(Number(value) || 0); }

    component Reading: Sensors.Sensor {
        readonly property bool ready: status === Sensors.Sensor.Ready && value !== undefined
        readonly property real number: Number(value) || 0
        enabled: monitor.active
        updateRateLimit: monitor.interval
    }

    Reading { id: cpu; sensorId: "cpu/all/usage"; enabled: monitor.active && monitor.show.showCpu }
    Reading { id: cpuTemp; sensorId: "cpu/all/averageTemperature"; enabled: monitor.active && monitor.show.showCpu }
    Reading { id: memUsed; sensorId: "memory/physical/used"; enabled: monitor.active && monitor.show.showMemory }
    Reading { id: memTotal; sensorId: "memory/physical/total"; enabled: monitor.active && monitor.show.showMemory }
    Reading { id: diskUsed; sensorId: "disk/all/used" }
    Reading { id: diskTotal; sensorId: "disk/all/total" }
    Reading { id: down; sensorId: "network/all/download"; enabled: monitor.active && monitor.show.showNetwork }
    Reading { id: up; sensorId: "network/all/upload"; enabled: monitor.active && monitor.show.showNetwork }

    readonly property real memFraction: memTotal.number > 0 ? memUsed.number / memTotal.number : 0
    readonly property real diskFraction: diskTotal.number > 0 ? diskUsed.number / diskTotal.number : 0

    readonly property real pad: Kirigami.Units.gridUnit * 0.75
    // En pantallas muy bajas se quita el título y los medidores se achican.
    property bool tight: false
    readonly property real tileHeight: Kirigami.Units.gridUnit * (tight ? 2.4 : 2.9)
    readonly property real headerHeight: tight ? 0 : Kirigami.Units.gridUnit * 1.7 + column.spacing
    readonly property int tiles: show.showCpu + show.showMemory + disksVisible + batteryVisible
    readonly property int rows: Math.ceil(tiles / 2)
    // La gráfica de red solo sale si cabe sin empujar a lo demás.
    property bool graphVisible: false
    function fit(): void { graphVisible = height - implicitHeight >= Kirigami.Units.gridUnit * 2; }
    onHeightChanged: Qt.callLater(fit)
    onImplicitHeightChanged: Qt.callLater(fit)

    implicitHeight: headerHeight - column.spacing + pad * 2 + rows * (tileHeight + column.spacing)
                  + (show.showNetwork ? Kirigami.Units.gridUnit * 2 + column.spacing : 0)

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: monitor.pad
        spacing: Kirigami.Units.gridUnit * 0.5

        RowLayout {
            Layout.fillWidth: true
            visible: !monitor.tight
            Layout.maximumHeight: Kirigami.Units.gridUnit * 1.7
            Layout.minimumHeight: Layout.maximumHeight
            SectionTitle {
                Layout.fillWidth: true
                text: i18n("System monitor")
            }
            Loader {
                id: openLoader
                source: "controls/OpenMonitorButton.qml"
                Connections {
                    target: openLoader.item
                    ignoreUnknownSignals: true
                    function onDone() { monitor.done(); }
                }
            }
        }

        GridLayout {
            id: grid
            visible: monitor.tiles > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.maximumHeight: monitor.rows * Kirigami.Units.gridUnit * 7
            columns: 2
            uniformCellWidths: true
            uniformCellHeights: true
            columnSpacing: Kirigami.Units.gridUnit * 0.5
            rowSpacing: columnSpacing

            component Tile: Gauge {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: monitor.tileHeight
            }
            Tile {
                visible: monitor.show.showCpu
                Layout.columnSpan: monitor.tiles === 1 ? 2 : 1
                title: i18n("CPU")
                fraction: cpu.number / 100
                arcColor: monitor.usageColor(fraction)
                detail: cpuTemp.ready && cpuTemp.number > 0 ? i18n("%1 °C", Math.round(cpuTemp.number)) : ""
            }
            Tile {
                visible: monitor.show.showMemory
                Layout.columnSpan: !monitor.batteryVisible && !monitor.disksVisible && monitor.tiles % 2 ? 2 : 1
                title: i18n("Memory")
                fraction: monitor.memFraction
                arcColor: monitor.usageColor(fraction)
                detail: memTotal.number > 0 ? i18nc("used of total", "%1 of %2", monitor.bytes(memUsed.value), monitor.bytes(memTotal.value)) : ""
            }
            Tile {
                visible: monitor.disksVisible
                Layout.columnSpan: !monitor.batteryVisible && monitor.tiles % 2 ? 2 : 1
                title: i18n("Disks")
                fraction: monitor.diskFraction
                arcColor: monitor.usageColor(fraction)
                detail: i18n("%1 free", monitor.bytes(diskTotal.number - diskUsed.number))
            }
            Loader {
                id: batteryLoader
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: monitor.tileHeight
                visible: monitor.batteryVisible
                // Con un número impar, el último ocupa el renglón.
                Layout.columnSpan: monitor.tiles % 2 + 1
                source: "controls/BatteryGauge.qml"
            }
        }
        NetworkGraph {
            id: network
            visible: monitor.show.showNetwork
            Layout.fillWidth: true
            Layout.fillHeight: monitor.graphVisible
            graphVisible: monitor.graphVisible
            download: down.number
            upload: up.number
            running: monitor.active
            interval: monitor.interval
        }
        // Lo que sobra queda abajo.
        Item {
            visible: !monitor.graphVisible
            Layout.fillHeight: true
            Layout.preferredHeight: 0
        }
    }
}
