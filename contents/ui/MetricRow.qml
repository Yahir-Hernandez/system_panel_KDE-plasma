// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

RowLayout {
    id: metric
    property string iconName
    property string title
    property string value
    property real fraction: 0
    property color barColor: Kirigami.Theme.highlightColor

    spacing: Kirigami.Units.gridUnit * 0.6

    Kirigami.Icon {
        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
        source: metric.iconName
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        RowLayout {
            Layout.fillWidth: true
            PC3.Label { text: metric.title }
            PC3.Label {
                Layout.fillWidth: true
                text: metric.value
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                opacity: 0.8
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Math.round(Kirigami.Units.gridUnit * 0.33)
            radius: height / 2
            color: Qt.alpha(Kirigami.Theme.textColor, 0.12)
            Rectangle {
                height: parent.height
                width: parent.width * Math.max(0, Math.min(1, metric.fraction))
                radius: height / 2
                color: metric.barColor
            }
        }
    }
}
