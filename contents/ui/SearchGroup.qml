// SPDX-License-Identifier: LGPL-2.0-or-later
// Results from a single KRunner runner, with its title.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

ColumnLayout {
    id: group

    // Item: with its real type, Qt 6.9 sees a cyclic dependency and the window does not open.
    required property Item results
    required property string runner
    property string title
    property int limit: 6
    property int columns: 2
    // When off, it shows nothing even if it finds something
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

    // One per runner: with the results together there would be no telling where each
    // one comes from, and without this, a runner that is not installed would show them all.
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
