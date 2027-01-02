// SPDX-License-Identifier: LGPL-2.0-or-later
// Base of the settings pages, with the button that restores their defaults.
import QtQuick
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: page

    // main.xml keys edited on this page
    required property list<string> keys

    actions: Kirigami.Action {
        icon.name: "edit-undo"
        text: i18n("Restore defaults")
        onTriggered: page.keys.forEach(key => page["cfg_" + key] = Plasmoid.configuration[key + "Default"])
    }
}
