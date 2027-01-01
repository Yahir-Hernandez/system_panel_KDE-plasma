// SPDX-License-Identifier: LGPL-2.0-or-later
// Resultados de un solo buscador de KRunner, con su título.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

ColumnLayout {
    id: group

    // Item: con su tipo, Qt 6.9 ve una dependencia circular y no abre la ventana.
    required property Item results
    required property string runner
    property string title
    property int limit: 6
    property int columns: 2
    // Apagado, no muestra nada aunque encuentre algo
    property bool wanted: true
    property Component delegate
    readonly property var matches: model.count > 0 ? model.modelForRow(0) : null
    readonly property int count: wanted && matches ? Math.min(limit, matches.count) : 0
    readonly property real cellWidth: Math.floor(results.columnWidth / columns)
    readonly property bool querying: model.querying ?? false
    onCountChanged: results.refresh()

    function items(): list<Item> {
        return Array.from(grid.children).filter(item => item.visible && item.favoriteId !== undefined).sort((a, b) => a.index - b.index);
    }

    Layout.fillWidth: true
    visible: count > 0
    spacing: Kirigami.Units.smallSpacing

    // Uno por buscador: con los resultados juntos no se sabría de dónde viene
    // cada uno, y sin separar, uno que no esté instalado los mostraría todos.
    Kicker.RunnerModel {
        id: model
        appletInterface: group.results.applet
        favoritesModel: group.results.favoritesModel
        mergeResults: false
        runners: [group.runner]
        query: group.results.query
    }

    SectionTitle {
        Layout.fillWidth: true
        visible: group.title !== ""
        text: group.title
        opacity: 0.8
    }
    GridLayout {
        id: grid
        Layout.fillWidth: true
        columns: group.columns
        columnSpacing: 0
        rowSpacing: group.columns === 1 ? Kirigami.Units.smallSpacing : 0

        Repeater {
            model: group.matches
            delegate: group.delegate
            onItemAdded: group.results.refresh()
            onItemRemoved: group.results.refresh()
        }
    }

    function launch(index: int): void {
        if (matches.trigger(index, "", null)) {
            results.done();
        }
    }
}
