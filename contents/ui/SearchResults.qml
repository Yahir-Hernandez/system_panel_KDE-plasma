// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Resultados de la búsqueda, por secciones: la cuenta, las aplicaciones, las
// páginas de Preferencias del sistema, los archivos y las carpetas.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.workspace.dbus as DBus

Flickable {
    id: results

    required property Item applet
    required property var favoritesModel
    property string query
    property int columns: 6
    property int iconSize: 64
    // Deja sitio a la barra de desplazamiento
    readonly property real columnWidth: width - Kirigami.Units.gridUnit

    readonly property list<SearchGroup> groups: [answer, units, apps, settings, files, recent, places]
    readonly property bool empty: Array.from(groups).every(group => group.count === 0)
    readonly property bool querying: Array.from(groups).some(group => group.querying)

    // El elegido con las flechas; si no se ha movido, el primero de la lista.
    property Item picked: null
    property Item first: null
    readonly property Item current: picked ?? first

    signal done()
    signal menuRequested(Item tile, var source)

    function items(): var {
        let all = [];
        for (const group of groups) {
            if (group.visible) {
                all = all.concat(Array.from(group.items()));
            }
        }
        return all;
    }
    function refresh(): void { Qt.callLater(update); }
    function update(): void { first = items()[0] ?? null; }
    function launchCurrent(): void { current?.launched(); }

    // Pasa al más cercano en esa dirección.
    function move(dx: int, dy: int): void {
        if (!current) {
            return;
        }
        const center = item => item.mapToItem(contentItem, item.width / 2, item.height / 2);
        const from = center(current);
        let best = null;
        let score = Infinity;
        for (const item of items()) {
            const to = center(item);
            const ahead = dx !== 0 ? (to.x - from.x) * dx : (to.y - from.y) * dy;
            const aside = dx !== 0 ? Math.abs(to.y - from.y) : Math.abs(to.x - from.x);
            if (ahead < 2 || (dx !== 0 && aside > 2)) {
                continue;
            }
            const distance = ahead * 4 + aside;
            if (distance < score) {
                score = distance;
                best = item;
            }
        }
        if (best) {
            picked = best;
            const top = best.mapToItem(contentItem, 0, 0).y;
            contentY = Math.max(0, Math.min(Math.max(0, contentHeight - height), Math.max(top + best.height - height, Math.min(contentY, top - Kirigami.Units.gridUnit * 2))));
        }
    }

    onQueryChanged: {
        picked = null;
        contentY = 0;
        refresh();
    }

    contentHeight: column.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    QQC2.ScrollBar.vertical: PC3.ScrollBar { visible: size < 1 }

    component Row: ResultRow {
        property SearchGroup group
        Layout.preferredWidth: group.cellWidth
        visible: index < group.limit
        current: results.current === this
        onLaunched: group.launch(index)
        onMenuRequested: results.menuRequested(this, group.matches)
    }
    component Answer: ResultAnswer {
        property SearchGroup group
        Layout.preferredWidth: group.cellWidth
        visible: index < group.limit
        current: results.current === this
        onLaunched: {
            // Su acción es copiar; elegirlo sin más solo lo escribiría en el buscador.
            const copy = Array.from(model.actionList ?? [])[0];
            if (copy) {
                group.matches.trigger(index, copy.actionId, copy.actionArgument);
            } else {
                clipboard.text = value;
                clipboard.selectAll();
                clipboard.copy();
            }
            copied = true;
        }
    }

    TextEdit {
        id: clipboard
        visible: false
    }

    ColumnLayout {
        id: column
        width: results.columnWidth
        spacing: Kirigami.Units.gridUnit * 0.75

        SearchGroup {
            id: answer
            results: results
            runner: "calculator"
            limit: 1
            columns: 1
            delegate: Answer { group: answer }
        }
        SearchGroup {
            id: units
            results: results
            runner: "unitconverter"
            limit: 3
            columns: 1
            delegate: Answer { group: units }
        }
        SearchGroup {
            id: apps
            results: results
            runner: "krunner_services"
            title: i18n("Applications")
            limit: results.columns * 2
            columns: results.columns
            delegate: AppTile {
                Layout.preferredWidth: apps.cellWidth
                Layout.preferredHeight: results.iconSize + Kirigami.Units.gridUnit * 3.6
                visible: index < apps.limit
                iconSize: results.iconSize
                current: results.current === this
                onLaunched: apps.launch(index)
                onMenuRequested: results.menuRequested(this, apps.matches)
            }
        }
        SearchGroup {
            id: settings
            results: results
            runner: "krunner_systemsettings"
            title: i18n("System Settings")
            delegate: Row { group: settings }
        }
        SearchGroup {
            id: files
            results: results
            runner: "baloosearch"
            title: i18n("Files")
            limit: 10
            delegate: Row { group: files }
        }
        SearchGroup {
            id: recent
            results: results
            runner: "krunner_recentdocuments"
            title: i18n("Recent files")
            // Solo si el índice de archivos no encontró nada, para no repetirlos.
            wanted: files.count === 0
            delegate: Row { group: recent }
        }
        SearchGroup {
            id: places
            results: results
            runner: "krunner_placesrunner"
            title: i18n("Places")
            limit: 4
            delegate: Row { group: places }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: !baloo.registered && files.count === 0 && answer.count === 0 && units.count === 0 && results.query.trim().length > 2
            spacing: Kirigami.Units.gridUnit * 0.6
            PC3.Label {
                Layout.fillWidth: true
                text: i18n("File search is turned off in KDE, so only recent files show up.")
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                opacity: 0.75
            }
            PC3.Button {
                text: i18n("Turn on…")
                icon.name: "configure"
                onClicked: {
                    KCMUtils.KCMLauncher.openSystemSettings("kcm_baloofile");
                    results.done();
                }
            }
        }
    }

    // El servicio que lleva el índice de archivos
    DBus.DBusServiceWatcher {
        id: baloo
        busType: DBus.BusType.Session
        watchedService: "org.kde.baloo"
    }
}
