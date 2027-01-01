// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

PC3.Label {
    font.weight: Font.DemiBold
    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05
    elide: Text.ElideRight
}
