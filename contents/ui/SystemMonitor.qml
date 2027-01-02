// SPDX-License-Identifier: LGPL-2.0-or-later
//
// System monitor. Reads the same sensors as KDE's System Monitor, and
// only while the window is open.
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

    // Open detail: "usage", "memory", "gpu_usage" or nothing
    property string detail: ""
    // Returns false if there is nowhere left to go back to.
    function back(): bool {
        if (detail === "") {
            return false;
        }
        if (!(topLoader.item?.cancel() ?? false)) {
            detail = "";
        }
        return true;
    }

    readonly property var show: Plasmoid.configuration
    readonly property bool gpuVisible: show.showGpu && gpu !== null
    readonly property bool disksVisible: show.showDisks && diskTotal.number > 0
    readonly property bool batteryVisible: show.showBattery && batteryLoader.status === Loader.Ready && batteryLoader.item.available
    readonly property bool hasContent: show.showCpu || show.showMemory || gpuVisible || disksVisible || batteryVisible || show.showNetwork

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

    // With two cards (integrated and dedicated) the busiest one is shown.
    component Gpu: QtObject {
        required property int number
        readonly property string path: "gpu/gpu" + number
        readonly property bool on: monitor.active && monitor.show.showGpu
        readonly property Reading usage: Reading { sensorId: path + "/usage"; enabled: on }
        readonly property Reading used: Reading { sensorId: path + "/usedVram"; enabled: on }
        readonly property Reading total: Reading { sensorId: path + "/totalVram"; enabled: on }
        readonly property Reading temperature: Reading { sensorId: path + "/temperature"; enabled: on }
    }
    readonly property list<Gpu> gpus: [Gpu { number: 0 }, Gpu { number: 1 }]
    readonly property Gpu gpu: Array.from(gpus).filter(card => card.usage.ready).sort((a, b) => b.usage.number - a.usage.number)[0] ?? null

    readonly property real memFraction: memTotal.number > 0 ? memUsed.number / memTotal.number : 0
    readonly property real diskFraction: diskTotal.number > 0 ? diskUsed.number / diskTotal.number : 0

    readonly property real pad: Kirigami.Units.gridUnit * 0.75
    // On very short screens the title is removed and the gauges shrink.
    property bool tight: false
    readonly property real tileHeight: Kirigami.Units.gridUnit * (tight ? 2.4 : 2.9)
    readonly property real headerHeight: tight ? 0 : Kirigami.Units.gridUnit * 1.7 + column.spacing
    readonly property int tiles: show.showCpu + show.showMemory + gpuVisible + disksVisible + batteryVisible
    // With an odd number, the last one takes the whole row.
    readonly property string last: batteryVisible ? "battery" : disksVisible ? "disks" : gpuVisible ? "gpu" : show.showMemory ? "memory" : "cpu"
    function span(name: string): int { return tiles % 2 === 1 && last === name ? 2 : 1; }
    readonly property int rows: Math.ceil(tiles / 2)
    // The network graph only appears if it fits without pushing the rest.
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
            visible: !monitor.tight || monitor.detail !== ""
            Layout.maximumHeight: Kirigami.Units.gridUnit * 1.7
            Layout.minimumHeight: Layout.maximumHeight
            SectionTitle {
                visible: monitor.detail === ""
                Layout.fillWidth: true
                text: i18n("System monitor")
            }
            PC3.ToolButton {
                visible: monitor.detail !== ""
                icon.name: "go-previous"
                text: i18n("Back")
                display: PC3.AbstractButton.IconOnly
                onClicked: monitor.detail = ""
                PC3.ToolTip { text: parent.text }
            }
            Repeater {
                model: [["usage", i18n("CPU")], ["memory", i18n("Memory")], ["gpu_usage", i18n("GPU")]]
                SectionChip {
                    required property var modelData
                    Layout.fillHeight: true
                    visible: monitor.detail !== "" && (modelData[0] !== "gpu_usage" || monitor.gpuVisible)
                    text: modelData[1]
                    selected: monitor.detail === modelData[0]
                    onClicked: monitor.detail = modelData[0]
                }
            }
            Item { visible: monitor.detail !== ""; Layout.fillWidth: true }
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
            visible: monitor.tiles > 0 && monitor.detail === ""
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
                Layout.columnSpan: monitor.span("cpu")
                opens: true
                onClicked: monitor.detail = "usage"
                title: i18n("CPU")
                fraction: cpu.number / 100
                arcColor: monitor.usageColor(fraction)
                detail: cpuTemp.ready && cpuTemp.number > 0 ? i18n("%1 °C", Math.round(cpuTemp.number)) : ""
            }
            Tile {
                visible: monitor.show.showMemory
                Layout.columnSpan: monitor.span("memory")
                opens: true
                onClicked: monitor.detail = "memory"
                title: i18n("Memory")
                fraction: monitor.memFraction
                arcColor: monitor.usageColor(fraction)
                detail: memTotal.number > 0 ? i18nc("used of total", "%1 of %2", monitor.bytes(memUsed.value), monitor.bytes(memTotal.value)) : ""
            }
            Tile {
                visible: monitor.gpuVisible
                Layout.columnSpan: monitor.span("gpu")
                opens: true
                onClicked: monitor.detail = "gpu_usage"
                title: i18n("GPU")
                fraction: (monitor.gpu?.usage.number ?? 0) / 100
                arcColor: monitor.usageColor(fraction)
                detail: {
                    const card = monitor.gpu;
                    return !card ? "" : card.total.number > 0 ? i18nc("used of total", "%1 of %2", monitor.bytes(card.used.value), monitor.bytes(card.total.value))
                         : card.temperature.number > 0 ? i18n("%1 °C", Math.round(card.temperature.number)) : "";
                }
            }
            Tile {
                visible: monitor.disksVisible
                Layout.columnSpan: monitor.span("disks")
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
                Layout.columnSpan: monitor.span("battery")
                source: "controls/BatteryGauge.qml"
            }
        }
        Loader {
            id: topLoader
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            Layout.preferredHeight: 0
            visible: monitor.detail !== ""
            active: visible && monitor.active
            source: "controls/TopApps.qml"
            Binding { target: topLoader.item; property: "by"; value: monitor.detail; when: topLoader.item !== null && monitor.detail !== "" }
            Binding { target: topLoader.item; property: "active"; value: monitor.active; when: topLoader.item !== null }
        }
        NetworkGraph {
            id: network
            visible: monitor.show.showNetwork && monitor.detail === ""
            Layout.fillWidth: true
            Layout.fillHeight: monitor.graphVisible
            graphVisible: monitor.graphVisible
            download: down.number
            upload: up.number
            running: monitor.active
            interval: monitor.interval
        }
        // Any leftover space stays at the bottom.
        Item {
            visible: !monitor.graphVisible && monitor.detail === ""
            Layout.fillHeight: true
            Layout.preferredHeight: 0
        }
    }
}
