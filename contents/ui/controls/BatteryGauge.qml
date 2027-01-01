// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import ".."
import org.kde.kirigami as Kirigami

Gauge {
    readonly property bool available: battery.available
    title: battery.title
    fraction: battery.percent / 100
    arcColor: battery.percent <= 15 && !battery.charging ? Kirigami.Theme.negativeTextColor
            : battery.percent <= 30 && !battery.charging ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.highlightColor
    detail: battery.detail

    BatteryStatus { id: battery; visible: false }
}
