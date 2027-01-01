// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import ".."
import org.kde.kirigami as Kirigami

MetricRow {
    readonly property bool available: battery.available
    iconName: battery.iconName
    title: battery.title
    fraction: battery.percent / 100
    barColor: battery.percent <= 15 && !battery.charging ? Kirigami.Theme.negativeTextColor
            : battery.percent <= 30 && !battery.charging ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.highlightColor
    value: battery.status

    BatteryStatus { id: battery; visible: false }
}
