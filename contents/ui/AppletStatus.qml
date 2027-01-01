// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Estado de un elemento de KDE para su icono del panel. A diferencia de «Más
// ajustes», se crea al iniciar: el de notificaciones es el que muestra los
// avisos en pantalla, y el del portapapeles el que guarda el historial.
import QtQuick
import org.kde.plasma.plasmoid

Item {
    id: status

    required property string name
    required property KdePages pages
    property bool wanted: false
    property int badge: 0
    property Item applet: null

    // El elemento de KDE vive, sin verse, dentro de su icono: con esa posición
    // decide en qué esquina salen los avisos. Sin icono, usa el principal.
    property Item icon: null
    property Item fallback: null
    readonly property Item place: icon ?? fallback
    onPlaceChanged: settle()
    onAppletChanged: settle()
    function settle(): void {
        if (applet && place) {
            applet.parent = place;
            applet.anchors.fill = place;
            applet.opacity = 0;
            applet.enabled = false;
        }
    }

    // KDE pide mostrar el elemento, por ejemplo desde un aviso.
    signal openRequested()

    readonly property bool available: wanted && applet !== null
    readonly property bool active: available
    readonly property string iconName: {
        const icon = String(applet?.Plasmoid.icon ?? "");
        return icon === "" || icon.endsWith("-symbolic") ? icon : icon + "-symbolic";
    }
    readonly property string title: applet?.toolTipMainText || (pages.info[name]?.[0] ?? "")
    readonly property string status: applet?.toolTipSubText ?? ""

    visible: false

    function load(): void {
        applet = pages.find(name);
        if (!applet && wanted) {
            pages.create(name);
        }
    }

    onWantedChanged: start.restart()
    // Primero se restauran los elementos de la sesión anterior.
    Timer { id: start; interval: 800; running: true; onTriggered: status.load() }

    Connections {
        target: status.pages
        function onAdded(id: string): void {
            if (id === status.name && !status.applet) {
                status.applet = status.pages.find(id);
            }
        }
    }
    Connections {
        target: status.applet
        function onExpandedChanged(): void {
            if (status.applet.expanded && status.pages.shown !== status.name) {
                status.openRequested();
            }
        }
    }
}
