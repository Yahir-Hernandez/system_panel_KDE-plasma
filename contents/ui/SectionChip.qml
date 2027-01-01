// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

PC3.AbstractButton {
    id: chip
    property bool selected: false

    height: Kirigami.Units.gridUnit * 1.9
    leftPadding: Kirigami.Units.gridUnit * 0.8
    rightPadding: leftPadding
    Accessible.checked: selected

    background: Rectangle {
        radius: height / 2 * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)
        color: chip.selected ? Kirigami.Theme.highlightColor
             : Qt.alpha(Kirigami.Theme.textColor, chip.hovered || chip.visualFocus ? 0.12 : 0)
    }
    contentItem: PC3.Label {
        text: chip.text
        verticalAlignment: Text.AlignVCenter
        color: chip.selected ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
    }
}
