// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Full-screen window. DashboardWindow is the same window used by KDE's
// application dashboard: it covers the panel's screen, stays out of the
// taskbar and enables background blur on both X11 and Wayland.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

Kicker.DashboardWindow {
    id: win

    required property Item applet
    required property Controls controls
    required property KdePages pages

    readonly property int gap: Kirigami.Units.gridUnit
    readonly property bool animated: Plasmoid.configuration.showAnimations && Kirigami.Units.longDuration > 0

    // A Rectangle paints the background: the window's own color is not
    // multiplied by its transparency and would look burnt over the desktop.
    backgroundColor: "transparent"
    // With a setting open, typed text belongs to it (a password, for example).
    keyEventProxy: quick.settingOpen ? null : launcher.searchField

    onKeyEscapePressed: {
        // An open menu is closed first, then the search and finally the window.
        if (launcher.closeMenu() || topBar.closeMenu()) {
            return;
        }
        if (launcher.searching) {
            launcher.clearSearch();
        } else if (!quick.back() && !systemMonitor.back()) {
            close();
        }
    }

    onVisibleChanged: {
        if (visible) {
            launcher.reset();
            if (animated) {
                entrance.restart();
            }
        } else {
            quick.reset();
            systemMonitor.detail = "";
            side.contentY = 0;
        }
    }

    // When switching to another window, the panel goes away on its own.
    onActiveChanged: {
        if (!active && visible) {
            close();
        }
    }

    mainItem: FocusScope {
        id: content

        anchors.fill: parent
        focus: true

        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window

        ParallelAnimation {
            id: entrance
            NumberAnimation { target: layout; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.OutCubic }
            NumberAnimation { target: shift; property: "y"; from: win.gap; to: 0; duration: 220; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Kirigami.Theme.backgroundColor, Plasmoid.configuration.backgroundOpacity / 100)

            MouseArea {
                anchors.fill: parent
                onClicked: win.close()
            }
        }

        ColumnLayout {
            id: layout
            anchors.fill: parent
            anchors.margins: win.gap
            spacing: win.gap
            transform: Translate { id: shift }

            TopBar {
                id: topBar
                Layout.fillWidth: true
                active: win.visible
                onDone: win.close()
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: win.gap
                layoutDirection: Plasmoid.configuration.sideOnLeft ? Qt.RightToLeft : Qt.LeftToRight

                AppLauncher {
                    id: launcher
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    applet: win.applet
                    columns: Plasmoid.configuration.launcherColumns
                    onDone: win.close()
                }

                // Only very short screens scroll, instead of cutting content off.
                Flickable {
                    id: side
                    visible: quick.hasContent || systemMonitor.hasContent
                    Layout.preferredWidth: Math.max(Kirigami.Units.gridUnit * 22, Math.min(content.width * 0.31, Kirigami.Units.gridUnit * 36))
                    Layout.fillHeight: true
                    contentHeight: Math.max(height, sideColumn.implicitHeight)
                    interactive: contentHeight > height
                    boundsBehavior: Flickable.StopAtBounds
                    clip: interactive

                    ColumnLayout {
                        id: sideColumn
                        width: side.width
                        height: side.contentHeight
                        spacing: win.gap

                        QuickSettings {
                            id: quick
                            // On short screens, the application list needs the height.
                            visible: hasContent && !(systemMonitor.tight && systemMonitor.detail !== "")
                            Layout.fillHeight: settingOpen
                            controls: win.controls
                            pages: win.pages
                            active: win.visible
                            animated: win.animated
                            Layout.fillWidth: true
                            onDone: win.close()
                        }

                        // The monitor takes the height left by the settings, so both
                        // are fully visible without scrolling.
                        SystemMonitor {
                            id: systemMonitor
                            // An open setting needs the full height of the column.
                            visible: hasContent && !quick.settingOpen
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            tight: side.height < Kirigami.Units.gridUnit * 35
                            active: win.visible
                            interval: Plasmoid.configuration.refreshInterval * 1000
                            onDone: win.close()
                        }
                    }
                }
            }
        }
    }
}
