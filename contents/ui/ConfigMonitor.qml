// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

ConfigPage {
    property alias cfg_showCpu: cpu.checked
    property alias cfg_showMemory: memory.checked
    property alias cfg_showGpu: gpu.checked
    property alias cfg_showDisks: disks.checked
    property alias cfg_showBattery: battery.checked
    property alias cfg_showNetwork: network.checked
    property alias cfg_refreshInterval: refresh.value

    keys: ["showCpu", "showMemory", "showGpu", "showDisks", "showBattery", "showNetwork", "refreshInterval"]

    Kirigami.FormLayout {
        QQC2.CheckBox { id: cpu; Kirigami.FormData.label: i18n("Show:"); text: i18n("CPU") }
        QQC2.CheckBox { id: memory; text: i18n("Memory") }
        QQC2.CheckBox { id: gpu; text: i18n("GPU, if the computer reports it") }
        QQC2.CheckBox { id: disks; text: i18n("Disks") }
        QQC2.CheckBox { id: battery; text: i18n("Battery") }
        QQC2.CheckBox { id: network; text: i18n("Network") }
        QQC2.SpinBox {
            id: refresh
            Kirigami.FormData.label: i18n("Update every:")
            from: 1
            to: 30
            textFromValue: value => i18np("%1 second", "%1 seconds", value)
            valueFromText: text => parseInt(text) || 2
        }
    }
}
