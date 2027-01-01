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

    implicitHeight: column.implicitHeight + Kirigami.Units.gridUnit * 2

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: Kirigami.Units.gridUnit
        spacing: Kirigami.Units.gridUnit * 0.75

        RowLayout {
            Layout.fillWidth: true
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

        RowLayout {
            visible: monitor.show.showCpu || monitor.show.showMemory
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: Kirigami.Units.gridUnit * 6
            Layout.maximumHeight: Kirigami.Units.gridUnit * 10
            spacing: Kirigami.Units.gridUnit

            Gauge {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                visible: monitor.show.showCpu
                title: i18n("CPU")
                fraction: cpu.number / 100
                arcColor: monitor.usageColor(fraction)
                detail: cpuTemp.ready && cpuTemp.number > 0 ? i18n("%1 °C", Math.round(cpuTemp.number)) : ""
            }
            Gauge {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                visible: monitor.show.showMemory
                title: i18n("Memory")
                fraction: monitor.memFraction
                arcColor: monitor.usageColor(fraction)
                detail: memTotal.number > 0 ? i18nc("used of total", "%1 of %2", monitor.bytes(memUsed.value), monitor.bytes(memTotal.value)) : ""
            }
        }

        MetricRow {
            Layout.fillWidth: true
            iconName: "drive-harddisk"
            visible: monitor.disksVisible
            title: i18n("Disks")
            fraction: monitor.diskFraction
            barColor: monitor.usageColor(fraction)
            value: i18n("%1 free of %2", monitor.bytes(diskTotal.number - diskUsed.number), monitor.bytes(diskTotal.value))
        }
        Loader {
            Layout.fillWidth: true
            id: batteryLoader
            visible: monitor.batteryVisible
            source: "controls/BatteryRow.qml"
        }
        NetworkGraph {
            visible: monitor.show.showNetwork
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: Kirigami.Units.gridUnit * 4.5
            download: down.number
            upload: up.number
            running: monitor.active
            interval: monitor.interval
        }
        // Sin la gráfica, lo demás se queda arriba.
        Item {
            visible: !monitor.show.showNetwork
            Layout.fillHeight: true
        }
    }
}
