// SPDX-License-Identifier: LGPL-2.0-or-later
// Nombre e icono de cada ajuste de KDE.
import QtQml

QtObject {
    readonly property var info: ({
        "org.kde.plasma.networkmanagement": [i18n("Networks"), "network-wireless-signal-excellent"],
        "org.kde.plasma.bluetooth": [i18n("Bluetooth"), "network-bluetooth"],
        "org.kde.plasma.volume": [i18n("Sound"), "audio-volume-high"],
        "org.kde.plasma.brightness": [i18n("Brightness and color"), "video-display-brightness"],
        "org.kde.kscreen": [i18n("Display configuration"), "osd-duplicate"],
        "org.kde.plasma.battery": [i18n("Power and battery"), "battery-080"],
        "org.kde.plasma.notifications": [i18n("Notifications"), "notifications"],
        "org.kde.plasma.clipboard": [i18n("Clipboard"), "klipper-symbolic"],
        "org.kde.plasma.devicenotifier": [i18n("Disks and devices"), "drive-removable-media"],
        "org.kde.plasma.diskquota": [i18n("Disk quota"), "disk-quota"],
        "org.kde.plasma.vault": [i18n("Vaults"), "plasmavault"],
        "org.kde.plasma.manage-inputmethod": [i18n("Input method"), "input-keyboard-virtual-on"],
        "org.kde.plasma.mediacontroller": [i18n("Media player"), "media-playback-playing"],
        "org.kde.kdeconnect": [i18n("KDE Connect"), "kdeconnect"]
    })
}
