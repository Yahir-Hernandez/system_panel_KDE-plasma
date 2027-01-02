// SPDX-License-Identifier: LGPL-2.0-or-later
// Plasma wraps the KDE settings contained in the panel with this file.
// No icon or popup is needed here: their content is shown in the
// quick settings section.
import QtQuick
import org.kde.plasma.plasmoid

Item {
    property Item fullRepresentation
    property Item compactRepresentation
    property PlasmoidItem plasmoidItem
}
