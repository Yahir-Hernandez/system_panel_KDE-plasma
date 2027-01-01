// SPDX-License-Identifier: LGPL-2.0-or-later
// Qué elementos de Plasma hay instalados, para no ofrecer los que faltan.
import QtQuick
import org.kde.plasma.private.shell as Shell

Item {
    id: installed

    property list<string> names: []

    Shell.WidgetExplorer { id: explorer }
    Instantiator {
        model: explorer.widgetsModel
        delegate: QtObject { required property string pluginName }
        onObjectAdded: (index, object) => installed.names.push(object.pluginName)
    }
}
