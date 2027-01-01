// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Icono del panel y, a su lado, la bandeja: ajustes activos y aplicaciones
// abiertas. La ventana completa (Dashboard.qml) se crea la primera vez
// que se abre y después solo se muestra y se oculta.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

ContainmentItem {
    id: root

    property var dashboard: null

    Plasmoid.icon: Plasmoid.configuration.panelIcon || "utilities-system-monitor"
    Plasmoid.status: dashboard && dashboard.visible ? PlasmaCore.Types.RequiresAttentionStatus : PlasmaCore.Types.ActiveStatus
    toolTipMainText: i18n("System Panel")
    toolTipSubText: i18n("Applications, quick settings and system monitor")

    // La ventana no es el popup de Plasma, así que el icono es la única representación.
    preferredRepresentation: fullRepresentation
    compactRepresentation: null
    fullRepresentation: iconComponent

    function toggleDashboard(): void {
        if (!dashboard) {
            const component = Qt.createComponent(Qt.resolvedUrl("Dashboard.qml"));
            if (component.status !== Component.Ready) {
                console.warn("System Panel:", component.errorString());
                return;
            }
            dashboard = component.createObject(root, { applet: root, controls: controls, pages: pages, visualParent: root });
        }
        dashboard.toggle();
    }

    Plasmoid.onActivated: toggleDashboard()

    Component.onCompleted: Plasmoid.activationTogglesExpanded = false

    // Los ajustes de KDE que contiene no repiten su título: ya lo pone la ventana.
    Binding {
        target: Plasmoid
        property: "containmentDisplayHints"
        value: PlasmaCore.Types.ContainmentDrawsPlasmoidHeading
    }

    Controls { id: controls }
    KdePages { id: pages; host: root }

    Component {
        id: iconComponent

        MouseArea {
            id: iconArea

            readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
            readonly property bool inPanel: vertical || Plasmoid.formFactor === PlasmaCore.Types.Horizontal

            readonly property bool trayVisible: inPanel && (Plasmoid.configuration.showActiveSettings || Plasmoid.configuration.showAppIcons)
            readonly property int thickness: vertical ? width : height
            readonly property int iconSize: Math.min(thickness, Plasmoid.configuration.trayIconSize)
            // El icono principal es un cuadrado del grosor del panel.
            readonly property int length: thickness + (trayVisible ? (vertical ? tray.implicitHeight : tray.implicitWidth) : 0)

            Layout.minimumWidth: !inPanel ? Kirigami.Units.iconSizes.medium : vertical ? 0 : length
            Layout.maximumWidth: inPanel && !vertical ? length : -1
            Layout.minimumHeight: !inPanel ? Kirigami.Units.iconSizes.medium : vertical ? length : 0
            Layout.maximumHeight: inPanel && vertical ? length : -1

            hoverEnabled: true
            activeFocusOnTab: true
            Accessible.name: Plasmoid.title
            Accessible.role: Accessible.Button
            Accessible.onPressAction: root.toggleDashboard()
            Keys.onSpacePressed: root.toggleDashboard()
            Keys.onReturnPressed: root.toggleDashboard()
            onClicked: root.toggleDashboard()

            GridLayout {
                id: tray
                visible: parent.trayVisible
                anchors { left: parent.left; top: parent.top }
                width: parent.vertical ? parent.width : implicitWidth
                height: parent.vertical ? implicitHeight : parent.height
                columns: parent.vertical ? 1 : -1
                rows: parent.vertical ? -1 : 1
                flow: parent.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
                columnSpacing: 0
                rowSpacing: 0

                Loader {
                    Layout.fillWidth: iconArea.vertical
                    Layout.fillHeight: !iconArea.vertical
                    active: iconArea.inPanel && Plasmoid.configuration.showAppIcons
                    visible: status === Loader.Ready
                    source: "AppTray.qml"
                    Binding { target: tray.appTray; property: "vertical"; value: iconArea.vertical; when: tray.appTray !== null }
                    Binding { target: tray.appTray; property: "iconSize"; value: iconArea.iconSize; when: tray.appTray !== null }
                    onItemChanged: tray.appTray = item
                }
                property Item appTray: null

                // Solo informan: un clic en cualquiera abre la ventana.
                Repeater {
                    model: Plasmoid.configuration.showActiveSettings ? Array.from(Plasmoid.configuration.trayItems) : []
                    TrayIcon {
                        required property string modelData
                        readonly property Item backend: controls.backends[modelData] ?? null
                        readonly property bool on: backend !== null && backend.active
                        visible: backend !== null && backend.available && (on || Plasmoid.configuration.trayShowInactive)
                        opacity: on ? 1 : 0.45
                        vertical: iconArea.vertical
                        iconSize: iconArea.iconSize
                        source: backend?.iconName ?? ""
                        mainText: backend?.title ?? ""
                        subText: backend?.status ?? ""
                    }
                }
            }
            Kirigami.Icon {
                anchors { right: parent.right; bottom: parent.bottom }
                width: iconArea.inPanel ? iconArea.thickness : parent.width
                height: iconArea.inPanel ? iconArea.thickness : parent.height
                source: Plasmoid.icon
                active: parent.containsMouse
            }
        }
    }
}
