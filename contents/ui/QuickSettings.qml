// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Ajustes rápidos. La sección tiene tres páginas que se deslizan: los botones,
// «Más ajustes» y el ajuste de KDE que esté abierto.
import QtQuick
import QtQuick.Layouts
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Panel {
    id: quick
    required property Controls controls
    required property KdePages pages
    property bool active: false
    property bool animated: true
    signal done()

    property int page: 0
    // Página a la que regresa el botón de volver
    property int origin: 1
    readonly property bool settingOpen: page === 2
    // La página de sonido es propia; las demás son de KDE.
    property bool soundOpen: false

    // Ajuste de KDE que corresponde a cada botón
    readonly property var related: ({
        WifiControl: "org.kde.plasma.networkmanagement",
        BluetoothControl: "org.kde.plasma.bluetooth",
        DoNotDisturbControl: "org.kde.plasma.notifications",
        NightLightControl: "org.kde.plasma.brightness",
        AwakeControl: "org.kde.kscreen",
        PowerProfileControl: "org.kde.plasma.battery"
    })
    readonly property var installed: installedLoader.status === Loader.Ready ? Array.from(installedLoader.item.names) : []
    readonly property var more: Array.from(Plasmoid.configuration.morePages).filter(id => id === "MicrophoneControl" ? microphone !== null : pages.info[id] && installed.includes(id))
    readonly property Item microphone: controls.backends.MicrophoneControl?.available ? controls.backends.MicrophoneControl : null

    readonly property bool cardsVisible: Array.from(Plasmoid.configuration.quickCards).some(name => controls.backends[name]?.available ?? false)
    readonly property bool mediaVisible: Plasmoid.configuration.showMedia && media.status === Loader.Ready
    readonly property bool volumeVisible: Plasmoid.configuration.showVolume && volume.status === Loader.Ready && volume.item.available
    readonly property bool brightnessVisible: Plasmoid.configuration.showBrightness && brightness.status === Loader.Ready && brightness.item.available
    readonly property bool hasContent: cardsVisible || mediaVisible || volumeVisible || brightnessVisible || more.length > 0

    function openSetting(id: string): void {
        origin = page;
        page = 2;
        soundOpen = false;
        setting.open(id);
    }
    function openSound(): void {
        origin = page;
        page = 2;
        setting.close();
        soundOpen = true;
    }
    // Devuelve false si ya no hay a dónde volver.
    function back(): bool {
        if (page === 0) {
            return false;
        }
        const target = page === 2 ? origin : 0;
        setting.close();
        page = target;
        return true;
    }
    function reset(): void {
        setting.close();
        page = 0;
    }

    readonly property real pad: Kirigami.Units.gridUnit * 0.75
    implicitHeight: header.height + body.implicitHeight + pad * 3
    clip: true

    // Se carga con la primera apertura de la ventana, no con Plasma.
    Loader { id: installedLoader; source: "InstalledPages.qml"; visible: false }

    RowLayout {
        id: header
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: quick.pad }
        height: Kirigami.Units.gridUnit * 1.7
        spacing: Kirigami.Units.smallSpacing

        SectionTitle {
            visible: !quick.settingOpen && quick.more.length === 0
            Layout.fillWidth: true
            text: i18n("Quick settings")
        }
        SectionChip {
            Layout.fillHeight: true
            visible: !quick.settingOpen && quick.more.length > 0
            text: i18n("Quick settings")
            selected: quick.page === 0
            onClicked: quick.page = 0
        }
        SectionChip {
            Layout.fillHeight: true
            visible: !quick.settingOpen && quick.more.length > 0
            text: i18n("More settings")
            selected: quick.page === 1
            onClicked: quick.page = 1
        }
        PC3.ToolButton {
            visible: quick.settingOpen
            icon.name: "go-previous"
            text: i18n("Back")
            display: PC3.AbstractButton.IconOnly
            onClicked: quick.back()
            PC3.ToolTip { text: parent.text }
        }
        SectionTitle {
            visible: quick.settingOpen
            Layout.fillWidth: true
            text: quick.soundOpen ? i18n("Sound") : quick.pages.info[setting.current]?.[0] ?? ""
        }
        AppletActions {
            visible: quick.settingOpen && !quick.soundOpen
            applet: setting.applet
            onDone: quick.done()
        }
        PC3.ToolButton {
            visible: quick.settingOpen && quick.soundOpen
            icon.name: "configure"
            text: i18n("All sound settings")
            display: PC3.AbstractButton.IconOnly
            onClicked: {
                KCMUtils.KCMLauncher.openSystemSettings("kcm_pulseaudio");
                quick.done();
            }
            PC3.ToolTip { text: parent.text }
        }
        Item { visible: !quick.settingOpen && quick.more.length > 0; Layout.fillWidth: true }
    }

    Item {
        id: body
        anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom; margins: quick.pad }
        // Las dos pestañas miden lo mismo: nada salta al cambiar de una a otra.
        implicitHeight: Math.max(column.implicitHeight, quick.more.length > 0 ? list.implicitHeight : 0)
        clip: true

        // Deslizar con el panel táctil o el dedo cambia de pestaña.
        DragHandler {
            target: null
            enabled: quick.page < 2 && quick.more.length > 0
            acceptedDevices: PointerDevice.TouchScreen | PointerDevice.TouchPad
            yAxis.enabled: false
            onActiveChanged: {
                if (!active && Math.abs(activeTranslation.x) > Kirigami.Units.gridUnit * 2) {
                    quick.page = activeTranslation.x < 0 ? 1 : 0;
                }
            }
        }

        Item {
            id: strip
            readonly property real step: body.width + Kirigami.Units.gridUnit
            height: body.height
            x: -quick.page * step
            Behavior on x {
                enabled: quick.active && quick.animated
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }

            component Page: Item {
                property int number
                x: number * strip.step
                width: body.width
                height: body.height
                // Las páginas fuera de la vista no reciben el foco del teclado.
                enabled: quick.page === number
                visible: enabled || (x + strip.x > -strip.step && x + strip.x < strip.step)
            }

            Page {
                number: 0
                ColumnLayout {
                    id: column
                    width: parent.width
                    spacing: Kirigami.Units.gridUnit * 0.5

                    GridLayout {
                        visible: quick.cardsVisible
                        Layout.fillWidth: true
                        columns: 2
                        uniformCellWidths: true
                        columnSpacing: Kirigami.Units.gridUnit * 0.5
                        rowSpacing: columnSpacing

                        Repeater {
                            model: Array.from(Plasmoid.configuration.quickCards)
                            ToggleCard {
                                required property string modelData
                                backend: quick.controls.backends[modelData] ?? null
                                hasPage: quick.installed.includes(quick.related[modelData])
                                Layout.fillWidth: true
                                onPageRequested: quick.openSetting(quick.related[modelData])
                                onDone: quick.done()
                            }
                        }
                    }
                    Loader {
                        id: media
                        Layout.fillWidth: true
                        visible: quick.mediaVisible
                        active: Plasmoid.configuration.showMedia
                        source: "controls/MediaCard.qml"
                        Binding { target: media.item; property: "active"; value: quick.active && quick.page === 0; when: media.status === Loader.Ready }
                        Connections {
                            target: media.item
                            ignoreUnknownSignals: true
                            function onDone(): void { quick.done(); }
                        }
                    }
                    GridLayout {
                        Layout.fillWidth: true
                        visible: quick.volumeVisible || quick.brightnessVisible
                        // Volumen y brillo comparten renglón, salvo con varias pantallas.
                        columns: quick.volumeVisible && quick.brightnessVisible && brightness.item.count === 1 ? 2 : 1
                        uniformCellWidths: true
                        columnSpacing: Kirigami.Units.gridUnit * 0.5
                        rowSpacing: columnSpacing
                        RowLayout {
                            Layout.fillWidth: true
                            visible: quick.volumeVisible
                            spacing: Kirigami.Units.smallSpacing
                            Loader {
                                id: volume
                                Layout.fillWidth: true
                                source: "controls/VolumeSlider.qml"
                            }
                            PC3.AbstractButton {
                                id: soundButton
                                Layout.fillHeight: true
                                Layout.preferredWidth: height
                                text: i18n("Output and volume of each application")
                                onClicked: quick.openSound()
                                background: Rectangle {
                                    radius: height / 2 * Math.min(1, Plasmoid.configuration.cornerRoundness / 100)
                                    color: Qt.alpha(Kirigami.Theme.textColor, soundButton.pressed ? 0.2 : soundButton.hovered ? 0.14 : 0.09)
                                    border.width: soundButton.visualFocus ? 2 : 0
                                    border.color: Kirigami.Theme.focusColor
                                }
                                contentItem: Item {
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: Kirigami.Units.iconSizes.small
                                        height: width
                                        source: "go-next-symbolic"
                                    }
                                }
                                PC3.ToolTip { text: parent.text }
                            }
                        }
                        Loader {
                            id: brightness
                            Layout.fillWidth: true
                            visible: quick.brightnessVisible
                            source: "controls/BrightnessSliders.qml"
                        }
                    }
                }
            }
            Page {
                number: 1
                GridLayout {
                    id: list
                    width: parent.width
                    columns: 2
                    uniformCellWidths: true
                    columnSpacing: Kirigami.Units.smallSpacing
                    rowSpacing: 0
                    Repeater {
                        model: quick.more
                        SettingTile {
                            required property string modelData
                            readonly property bool isMicrophone: modelData === "MicrophoneControl"
                            Layout.fillWidth: true
                            text: isMicrophone ? quick.microphone?.title ?? "" : quick.pages.info[modelData][0]
                            iconName: isMicrophone ? quick.microphone?.iconName ?? "" : quick.pages.info[modelData][1]
                            opensPage: !isMicrophone
                            onClicked: isMicrophone ? quick.microphone.toggle() : quick.openSetting(modelData)
                        }
                    }
                }
            }
            Page {
                number: 2
                SettingPage {
                    id: setting
                    anchors.fill: parent
                    visible: !quick.soundOpen
                    pages: quick.pages
                    onDismissed: quick.done()
                }
                Loader {
                    anchors.fill: parent
                    active: quick.soundOpen && quick.active
                    source: "controls/SoundPage.qml"
                }
            }
        }
    }
}
