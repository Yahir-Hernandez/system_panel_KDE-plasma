// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("Window")
        icon: "preferences-system-windows"
        source: "ConfigGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Quick settings")
        icon: "configure"
        source: "ConfigQuickSettings.qml"
    }
    ConfigCategory {
        name: i18n("System monitor")
        icon: "utilities-system-monitor"
        source: "ConfigMonitor.qml"
    }
    ConfigCategory {
        name: i18n("Dynamic island")
        icon: "preferences-desktop-notification"
        source: "ConfigIsland.qml"
    }
    ConfigCategory {
        name: i18n("Panel icons")
        icon: "preferences-desktop-icons"
        source: "ConfigTray.qml"
    }
}
