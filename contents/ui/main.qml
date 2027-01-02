// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Panel icon and, next to it, the tray: active settings and open
// applications. The full window (Dashboard.qml) is created the first time
// it is opened and only shown and hidden afterwards.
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
    // With the island in its place, the tooltip would only get in the way.
    readonly property bool islandOnHover: islandLoader.status === Loader.Ready && Plasmoid.configuration.islandOnHover
    toolTipMainText: islandOnHover ? "" : i18n("System Panel")
    toolTipSubText: islandOnHover ? "" : i18n("Applications, quick settings and system monitor")

    // The window is not Plasma's popup, so the icon is the only representation.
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

    // The KDE settings it contains do not repeat their title: the window already shows it.
    Binding {
        target: Plasmoid
        property: "containmentDisplayHints"
        value: PlasmaCore.Types.ContainmentDrawsPlasmoidHeading
    }

    Controls { id: controls }
    KdePages { id: pages; host: root }

    // Clipboard and notifications are KDE's own, in their own small window.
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
        // From a separate file: if the computer lacks something, only the island disappears.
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
            // The main icon is a square as thick as the panel.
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

                // A click opens each one's small window; the wheel and the middle click
                // do the same as in KDE.
                Repeater {
                    model: root.trayItems
                    TrayIcon {
                        id: icon
                        required property string modelData
                        readonly property Item backend: controls.backends[modelData] ?? root.kdeIcons[modelData] ?? null
                        readonly property bool on: backend !== null && backend.active
                        readonly property string page: root.kdeIcons[modelData] ? modelData : pages.related[modelData]
                        readonly property bool open: popup.visible && popup.visualParent === icon
                        // Turned off from here with the middle click: it stays in view so it can be turned back on.
                        property bool kept: false
                        // The notifications icon already shows Do Not Disturb.
                        readonly property bool repeated: modelData === "DoNotDisturbControl" && root.trayItems.includes(notifications.name)
                        visible: backend !== null && backend.available && !repeated && (on || kept || (backend.pinned ?? false) || Plasmoid.configuration.trayShowInactive)
                        opacity: on || (backend?.pinned ?? false) ? 1 : 0.45
                        vertical: iconArea.vertical
                        iconSize: iconArea.iconSize
                        source: backend?.iconName ?? ""
                        mainText: backend?.title ?? ""
                        subText: [backend?.status, backend?.note, backend?.wheelHint, backend?.middleHint].filter(Boolean).join("\n")

                        badge: backend?.badge ?? 0
                        mark: backend?.mark ?? false

                        Component.onCompleted: if (root.kdeIcons[modelData]) root.kdeIcons[modelData].icon = icon
                        Component.onDestruction: if (root.kdeIcons[modelData]?.icon === icon) root.kdeIcons[modelData].icon = null

                        highlighted: mouse.containsMouse || open
                        active: !popup.visible
                        Accessible.role: Accessible.Button
                        Accessible.name: mainText
                        Accessible.onPressAction: popup.open(page, icon)

                        MouseArea {
                            id: mouse
                            property bool wasOpen: false
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | (icon.backend?.middleClick ? Qt.MiddleButton : Qt.NoButton)
                            // By the time of the click, the small window may have closed by itself.
                            onPressed: wasOpen = icon.open
                            onClicked: event => {
                                if (event.button === Qt.MiddleButton) {
                                    icon.kept = true;
                                    icon.backend.middleClick();
                                } else if (wasOpen) {
                                    popup.close();
                                } else {
                                    icon.hideImmediately();
                                    popup.open(icon.page, icon);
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
