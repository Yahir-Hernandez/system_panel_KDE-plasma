// SPDX-License-Identifier: LGPL-2.0-or-later
// Ventana pequeña junto al panel con un elemento de KDE, como la de su bandeja.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmaCore.AppletPopup {
    id: popup

    required property KdePages pages
    readonly property string current: setting.current

    function open(id: string, icon: Item): void {
        visualParent = icon;
        setting.open(id);
        visible = true;
        requestActivate();
    }

    popupDirection: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge: return Qt.BottomEdge;
        case PlasmaCore.Types.LeftEdge: return Qt.RightEdge;
        case PlasmaCore.Types.RightEdge: return Qt.LeftEdge;
        default: return Qt.TopEdge;
        }
    }
    margin: Plasmoid.containmentDisplayHints & PlasmaCore.Types.ContainmentPrefersFloatingApplets ? Kirigami.Units.largeSpacing : 0
    hideOnWindowDeactivate: true
    onVisibleChanged: {
        if (!visible) {
            setting.close();
        }
    }

    mainItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing
        Layout.minimumWidth: Kirigami.Units.gridUnit * 24
        Layout.minimumHeight: Kirigami.Units.gridUnit * 26
        Keys.onEscapePressed: popup.close()

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.largeSpacing
            SectionTitle {
                Layout.fillWidth: true
                text: popup.pages.info[setting.current]?.[0] ?? ""
            }
            AppletActions {
                applet: setting.applet
                onDone: popup.close()
            }
        }
        SettingPage {
            id: setting
            Layout.fillWidth: true
            Layout.fillHeight: true
            pages: popup.pages
            onDismissed: popup.close()
        }
    }
}
