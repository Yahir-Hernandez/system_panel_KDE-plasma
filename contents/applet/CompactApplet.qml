// SPDX-License-Identifier: LGPL-2.0-or-later
// Plasma envuelve con este archivo los ajustes de KDE que contiene el panel.
// Aquí no hace falta el icono ni la ventana emergente: su contenido se muestra
// en la sección de ajustes rápidos.
import QtQuick
import org.kde.plasma.plasmoid

Item {
    property Item fullRepresentation
    property Item compactRepresentation
    property PlasmoidItem plasmoidItem
}
