// SPDX-License-Identifier: LGPL-2.0-or-later
// Botones de la cabecera de un elemento de KDE: los suyos, como borrar el
// historial, y el de configurarlo.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

RowLayout {
    id: row

    property Item applet: null
    readonly property var configure: applet?.Plasmoid.internalAction("configure") ?? null
    signal done()

    spacing: 0

    Repeater {
        model: row.applet ? Array.from(row.applet.Plasmoid.contextualActions).filter(action => action && !action.isSeparator && !action.checkable && action.priority !== PlasmaCore.Action.LowPriority && action.icon.name).slice(0, 2) : []
        PC3.ToolButton {
            required property var modelData
            visible: modelData.visible
            enabled: modelData.enabled
            icon.name: modelData.icon.name
            text: modelData.text
            display: PC3.AbstractButton.IconOnly
            onClicked: modelData.trigger()
            PC3.ToolTip { text: parent.text }
        }
    }
    PC3.ToolButton {
        visible: row.configure !== null && row.configure.enabled
        icon.name: "configure"
        text: i18n("Configure…")
        display: PC3.AbstractButton.IconOnly
        onClicked: { row.configure.trigger(); row.done(); }
        PC3.ToolTip { text: parent.text }
    }
}
