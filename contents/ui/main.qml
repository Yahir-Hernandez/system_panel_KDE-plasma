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
    // Con la isla en su lugar, la descripción solo estorbaría.
    readonly property bool islandOnHover: islandLoader.status === Loader.Ready && Plasmoid.configuration.islandOnHover
    toolTipMainText: islandOnHover ? "" : i18n("System Panel")
    toolTipSubText: islandOnHover ? "" : i18n("Applications, quick settings and system monitor")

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
        popup.close();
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

    // Portapapeles y notificaciones son los de KDE, en su propia ventana pequeña.
    readonly property var trayItems: Plasmoid.configuration.showActiveSettings ? Array.from(Plasmoid.configuration.trayItems) : []
    readonly property var kdeIcons: ({ [clipboard.name]: clipboard, [notifications.name]: notifications })
    AppletStatus {
        id: clipboard
        name: "org.kde.plasma.clipboard"
        pages: pages
        wanted: root.trayItems.includes(name)
        fallback: root.mainIcon
        onOpenRequested: root.openPopup(name)
    }
    AppletStatus {
        id: notifications
        name: "org.kde.plasma.notifications"
        pages: pages
        wanted: root.trayItems.includes(name)
        badge: applet?.unreadCount ?? 0
        fallback: root.mainIcon
        onOpenRequested: root.openPopup(name)
        function middleClick(): void { controls.backends.DoNotDisturbControl?.toggle(); }
    }
    property Item iconRow: null
    TrayPopup {
        id: popup
        pages: pages
    }
    function openPopup(name: string): void {
        const icon = Array.from(iconRow?.children ?? []).find(item => item.modelData === name && item.visible);
        if (icon && !(dashboard && dashboard.visible)) {
            popup.open(name, icon);
        }
    }

    property Item mainIcon: null
    property bool mainIconHovered: false
    Loader {
        id: islandLoader
        readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property bool wanted: Plasmoid.configuration.islandEnabled && inPanel && root.mainIcon !== null
        // Desde un archivo aparte: si le falta algo al equipo, solo desaparece la isla.
        onWantedChanged: wanted ? setSource("Island.qml", { controls: controls, widget: root.mainIcon }) : setSource("")
        Binding { target: islandLoader.item; property: "widgetHovered"; value: root.mainIconHovered; when: islandLoader.item !== null }
        Binding { target: islandLoader.item; property: "blocked"; value: popup.visible || (root.dashboard !== null && root.dashboard.visible); when: islandLoader.item !== null }
    }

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
                Component.onCompleted: root.iconRow = this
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

                // Informan, y un clic abre la ventana, o la lista del portapapeles y las
                // notificaciones. La rueda y el clic central hacen lo mismo que en KDE.
                Repeater {
                    model: root.trayItems
                    TrayIcon {
                        id: icon
                        required property string modelData
                        readonly property Item backend: controls.backends[modelData] ?? root.kdeIcons[modelData] ?? null
                        readonly property bool on: backend !== null && backend.active
                        readonly property bool opensPopup: root.kdeIcons[modelData] !== undefined
                        // Apagado desde aquí con el clic central: se queda a la vista para volver a encenderlo.
                        property bool kept: false
                        // El icono de notificaciones ya indica No molestar.
                        readonly property bool repeated: modelData === "DoNotDisturbControl" && root.trayItems.includes(notifications.name)
                        visible: backend !== null && backend.available && !repeated && (on || kept || (backend.pinned ?? false) || Plasmoid.configuration.trayShowInactive)
                        opacity: on || (backend?.pinned ?? false) ? 1 : 0.45
                        vertical: iconArea.vertical
                        iconSize: iconArea.iconSize
                        source: backend?.iconName ?? ""
                        mainText: backend?.title ?? ""
                        subText: [backend?.status, backend?.wheelHint, backend?.middleHint].filter(Boolean).join("\n")

                        badge: backend?.badge ?? 0

                        Component.onCompleted: if (opensPopup) backend.icon = icon
                        Component.onDestruction: if (root.kdeIcons[modelData]?.icon === icon) root.kdeIcons[modelData].icon = null

                        highlighted: opensPopup && (mouse.containsMouse || (popup.visible && popup.current === modelData))
                        active: !(opensPopup && popup.visible)
                        Accessible.role: Accessible.Button
                        Accessible.name: mainText
                        Accessible.onPressAction: opensPopup ? popup.open(modelData, icon) : root.toggleDashboard()

                        MouseArea {
                            id: mouse
                            property bool wasOpen: false
                            anchors.fill: parent
                            hoverEnabled: icon.opensPopup
                            acceptedButtons: (icon.opensPopup ? Qt.LeftButton : Qt.NoButton) | (icon.backend?.middleClick ? Qt.MiddleButton : Qt.NoButton)
                            // Al hacer clic, la ventana pequeña ya pudo cerrarse sola.
                            onPressed: wasOpen = popup.visible && popup.current === icon.modelData
                            onClicked: event => {
                                if (event.button === Qt.MiddleButton) {
                                    icon.kept = true;
                                    icon.backend.middleClick();
                                } else if (wasOpen) {
                                    popup.close();
                                } else {
                                    icon.hideImmediately();
                                    popup.open(icon.modelData, icon);
                                }
                            }
                        }
                        WheelHandler {
                            enabled: parent.backend?.wheelHint !== undefined
                            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                            onWheel: event => {
                                const delta = (event.inverted ? -1 : 1) * (event.angleDelta.y || -event.angleDelta.x);
                                if (delta !== 0) {
                                    parent.backend.wheel(delta, Boolean(event.modifiers & Qt.ShiftModifier));
                                }
                            }
                        }
                    }
                }
            }
            Kirigami.Icon {
                Component.onCompleted: root.mainIcon = this
                HoverHandler { onHoveredChanged: root.mainIconHovered = hovered }
                anchors { right: parent.right; bottom: parent.bottom }
                width: iconArea.inPanel ? iconArea.thickness : parent.width
                height: iconArea.inPanel ? iconArea.thickness : parent.height
                source: Plasmoid.icon
                active: parent.containsMouse
            }
        }
    }
}
