// SPDX-License-Identifier: LGPL-2.0-or-later
// Section surface: a veil of the text color, so it works equally well with
// light, dark and transparent themes.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Rectangle {
    radius: Kirigami.Units.gridUnit * 0.8 * Plasmoid.configuration.cornerRoundness / 100
    color: Qt.alpha(Kirigami.Theme.textColor, 0.05)
    border.width: 1
    border.color: Qt.alpha(Kirigami.Theme.textColor, 0.09)

    // Clicks inside the section do not close the window.
    MouseArea { anchors.fill: parent }
}
