// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import ".."

SliderRow {
    readonly property bool available: volume.available
    label: volume.title
    iconName: volume.iconName
    iconToolTip: volume.muted ? i18n("Unmute") : i18n("Mute")
    dimmed: volume.muted
    level: volume.level
    onChanged: value => { volume.sink.muted = false; volume.sink.volume = Math.round(value / 100 * volume.normal); }
    onIconClicked: volume.sink.muted = !volume.sink.muted

    VolumeStatus { id: volume; visible: false }
}
