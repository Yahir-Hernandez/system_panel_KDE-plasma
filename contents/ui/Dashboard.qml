// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Ventana a pantalla completa. DashboardWindow es la misma ventana que usa el
// tablero de aplicaciones de KDE: cubre la pantalla del panel, no aparece en la
// barra de tareas y activa el desenfoque del fondo en X11 y en Wayland.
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

    // El fondo lo pinta un Rectangle: el color propio de la ventana no se
    // multiplica por su transparencia y saldría quemado sobre el escritorio.
    backgroundColor: "transparent"
    // Con un ajuste abierto, lo que se escribe es para él (una contraseña, por ejemplo).
    keyEventProxy: quick.settingOpen ? null : launcher.searchField

    onKeyEscapePressed: {
        // Primero se cierra un menú abierto, luego la búsqueda y al final la ventana.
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

    // Al pasar a otra ventana, el panel se quita solo.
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

                // Solo en pantallas muy bajas se desplaza, en vez de cortarse.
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
                            // En pantallas bajas, la lista de aplicaciones necesita el alto.
                            visible: hasContent && !(systemMonitor.tight && systemMonitor.detail !== "")
                            Layout.fillHeight: settingOpen
                            controls: win.controls
                            pages: win.pages
                            active: win.visible
                            animated: win.animated
                            Layout.fillWidth: true
                            onDone: win.close()
                        }

                        // El monitor ocupa el alto que dejan los ajustes, así que los
                        // dos se ven completos sin desplazarse.
                        SystemMonitor {
                            id: systemMonitor
                            // Un ajuste abierto necesita todo el alto de la columna.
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
