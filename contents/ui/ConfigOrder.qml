// SPDX-License-Identifier: LGPL-2.0-or-later
// List to choose which controls are shown and in which order.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: list

    // All the possible controls and the chosen ones, in order
    required property list<string> choices
    property var selected: []
    // The chosen ones first; the rest at the end.
    readonly property list<string> rows: [...Array.from(selected).filter(id => choices.includes(id)), ...choices.filter(id => !Array.from(selected).includes(id))]
    signal edited(var selected)

    readonly property var names: Object.assign({
        WifiControl: [i18n("Wi-Fi"), "network-wireless-signal-excellent"],
        BluetoothControl: [i18n("Bluetooth"), "network-bluetooth"],
        DoNotDisturbControl: [i18n("Do Not Disturb"), "notifications-disabled"],
        NightLightControl: [i18n("Night Light"), "redshift-status-on"],
        AwakeControl: [i18n("Keep Awake"), "system-suspend-inhibited"],
        PowerProfileControl: [i18n("Power Profile"), "speedometer"],
        BatteryStatus: [i18n("Battery"), "battery-080"],
        BrightnessStatus: [i18n("Brightness"), "brightness-high"],
        VolumeStatus: [i18n("Volume"), "audio-volume-high"],
        MicrophoneControl: [i18n("Microphone"), "audio-input-microphone"]
    }, kde.info)
    readonly property KdePageNames kde: KdePageNames {}

    function toggle(id: string): void {
        const now = Array.from(selected);
        edited(now.includes(id) ? now.filter(other => other !== id) : [...now, id]);
    }
    function move(id: string, step: int): void {
        const now = Array.from(selected);
        const from = now.indexOf(id);
        now.splice(from, 1);
        now.splice(from + step, 0, id);
        edited(now);
    }

    spacing: 0

    Repeater {
        model: list.rows
        RowLayout {
            id: row
            required property string modelData
            readonly property int position: Array.from(list.selected).indexOf(modelData)
            readonly property string name: list.names[modelData][0]
            spacing: Kirigami.Units.smallSpacing

            QQC2.CheckBox {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 13
                text: row.name
                icon.name: list.names[row.modelData][1]
                checked: row.position >= 0
                onToggled: list.toggle(row.modelData)
            }
            QQC2.ToolButton {
                icon.name: "go-up"
                text: i18n("Move %1 up", row.name)
                display: QQC2.AbstractButton.IconOnly
                enabled: row.position > 0
                onClicked: list.move(row.modelData, -1)
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
            }
            QQC2.ToolButton {
                icon.name: "go-down"
                text: i18n("Move %1 down", row.name)
                display: QQC2.AbstractButton.IconOnly
                enabled: row.position >= 0 && row.position < list.selected.length - 1
                onClicked: list.move(row.modelData, 1)
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
            }
        }
    }
}
