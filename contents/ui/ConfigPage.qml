// SPDX-License-Identifier: LGPL-2.0-or-later
// Base de las páginas de configuración, con el botón que restaura sus valores.
import QtQuick
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: page

    // Claves de main.xml que se editan en esta página
    required property list<string> keys

    actions: Kirigami.Action {
        icon.name: "edit-undo"
        text: i18n("Restore defaults")
        onTriggered: page.keys.forEach(key => page["cfg_" + key] = Plasmoid.configuration[key + "Default"])
    }
}
