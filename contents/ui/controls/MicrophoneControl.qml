// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.plasma.private.volume

Item {
    readonly property var mic: PreferredDevice.source
    readonly property bool available: Boolean(mic)
    readonly property bool active: available && !mic.muted
    readonly property string iconName: active ? "microphone-sensitivity-high" : "microphone-sensitivity-muted"
    readonly property string title: active ? i18n("Mute microphone") : i18n("Unmute microphone")

    function toggle(): void { mic.muted = !mic.muted; }
}
