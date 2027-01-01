// SPDX-License-Identifier: LGPL-2.0-or-later
// Superficie de las secciones: un velo del color del texto, para que funcione
// igual con temas claros, oscuros y transparentes.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Rectangle {
    radius: Kirigami.Units.gridUnit * 0.8 * Plasmoid.configuration.cornerRoundness / 100
    color: Qt.alpha(Kirigami.Theme.textColor, 0.05)
    border.width: 1
    border.color: Qt.alpha(Kirigami.Theme.textColor, 0.09)

    // Los clics dentro de la sección no cierran la ventana.
    MouseArea { anchors.fill: parent }
}
