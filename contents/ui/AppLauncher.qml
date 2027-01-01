// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Menú de aplicaciones. Los datos salen de los mismos modelos que usa el menú
// de Plasma: nombres traducidos, categorías, favoritas y búsqueda de KRunner.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

Panel {
    id: launcher

    required property Item applet
    property int columns: 6
    // En ventanas angostas el icono nunca es más ancho que su columna.
    readonly property int iconSize: Math.max(16, Math.min(Plasmoid.configuration.launcherIconSize, grid.cellWidth - Kirigami.Units.largeSpacing * 2))
    property alias searchField: search
    readonly property bool searching: search.text.trim() !== ""

    // -1 son las favoritas; de 0 en adelante, las filas de rootModel
    property int section: -1
    signal done()

    function closeMenu(): bool {
        const wasOpen = contextMenu.opened;
        contextMenu.close();
        return wasOpen;
    }
    function clearSearch(): void { search.clear(); }
    function reset(): void {
        search.clear();
        section = rootModel.favoritesModel.count > 0 && !Plasmoid.configuration.startWithAll ? -1 : 0;
        grid.currentIndex = -1;
        grid.positionViewAtBeginning();
        search.forceActiveFocus();
    }
    function launch(index: int): void {
        if (index >= 0 && index < grid.count && grid.model.trigger(index, "", null)) {
            done();
        }
    }

    Kicker.RootModel {
        id: rootModel
        autoPopulate: false
        appletInterface: launcher.applet
        appNameFormat: 0
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: false
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false

        Component.onCompleted: {
            favoritesModel.initForClient("org.kde.plasma.systempanel.favorites.instance-" + Plasmoid.id);
            if (!Plasmoid.configuration.favoritesSeeded) {
                if (favoritesModel.count < 1) {
                    favoritesModel.portOldFavorites(["preferred://browser", "org.kde.dolphin.desktop", "org.kde.konsole.desktop", "org.kde.kate.desktop", "systemsettings.desktop", "org.kde.discover.desktop"]);
                }
                Plasmoid.configuration.favoritesSeeded = true;
            }
            refresh();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.gridUnit
        spacing: Kirigami.Units.gridUnit * 0.75

        PC3.TextField {
            id: search
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 2.4
            leftPadding: Kirigami.Units.gridUnit * 2.4
            focus: true
            placeholderText: i18n("Search applications, files and settings")
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1
            clearButtonShown: true
            onTextChanged: grid.currentIndex = -1
            onAccepted: launcher.searching ? results.launchCurrent() : launcher.launch(Math.max(0, grid.currentIndex))
            Keys.onUpPressed: event => {
                event.accepted = launcher.searching;
                results.move(0, -1);
            }
            // Mientras no se elija otro resultado, las flechas mueven el cursor del texto.
            Keys.onLeftPressed: event => {
                event.accepted = launcher.searching && results.picked !== null;
                if (event.accepted) {
                    results.move(-1, 0);
                }
            }
            Keys.onRightPressed: event => {
                event.accepted = launcher.searching && results.picked !== null;
                if (event.accepted) {
                    results.move(1, 0);
                }
            }
            Keys.onDownPressed: {
                if (launcher.searching) {
                    results.move(0, 1);
                    return;
                }
                grid.currentIndex = Math.max(0, grid.currentIndex);
                grid.forceActiveFocus();
            }

            Kirigami.Icon {
                anchors.left: parent.left
                anchors.leftMargin: Kirigami.Units.gridUnit * 0.7
                anchors.verticalCenter: parent.verticalCenter
                width: Kirigami.Units.iconSizes.smallMedium
                height: width
                source: "search"
                opacity: 0.7
            }
        }

        // Categorías
        ListView {
            id: sections
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 1.9
            visible: !launcher.searching
            orientation: ListView.Horizontal
            spacing: Kirigami.Units.smallSpacing
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            model: rootModel
            currentIndex: launcher.section
            onCurrentIndexChanged: if (currentIndex >= 0) positionViewAtIndex(currentIndex, ListView.Contain)

            header: SectionChip {
                text: i18n("Favorites")
                selected: launcher.section === -1
                onClicked: launcher.section = -1
            }
            delegate: SectionChip {
                required property int index
                required property var model
                text: index === 0 ? i18n("All") : model.display ?? ""
                // Los modelos de Plasma incluyen una fila separadora.
                visible: text !== ""
                width: visible ? implicitWidth : 0
                selected: launcher.section === index
                onClicked: launcher.section = index
            }

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                orientation: Qt.Vertical
                onWheel: event => {
                    const max = Math.max(0, sections.contentWidth - sections.width);
                    sections.contentX = sections.originX + Math.max(0, Math.min(max, sections.contentX - sections.originX - event.angleDelta.y));
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            GridView {
                id: grid

                anchors.fill: parent
                anchors.rightMargin: scrollBar.visible ? scrollBar.width : 0
                visible: !launcher.searching
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                cellWidth: Math.floor(width / launcher.columns)
                cellHeight: launcher.iconSize + Kirigami.Units.gridUnit * 3.6
                keyNavigationEnabled: true
                currentIndex: -1
                highlightMoveDuration: 0

                model: {
                    if (launcher.section < 0) {
                        return rootModel.favoritesModel;
                    }
                    return launcher.section < rootModel.count ? rootModel.modelForRow(launcher.section) : null;
                }
                onModelChanged: currentIndex = -1

                Keys.onReturnPressed: launcher.launch(currentIndex)
                Keys.onEnterPressed: launcher.launch(currentIndex)
                Keys.onUpPressed: event => {
                    if (currentIndex < launcher.columns) {
                        search.forceActiveFocus();
                    } else {
                        event.accepted = false;
                    }
                }
                Keys.onMenuPressed: if (currentItem) currentItem.openMenu()

                QQC2.ScrollBar.vertical: scrollBar

                delegate: AppTile {
                    width: grid.cellWidth
                    height: grid.cellHeight
                    iconSize: launcher.iconSize
                    current: GridView.isCurrentItem && grid.activeFocus
                    onLaunched: launcher.launch(index)
                    onMenuRequested: contextMenu.openFor(this, grid.model)
                }
            }

            PC3.ScrollBar {
                id: scrollBar
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
                visible: size < 1 && !launcher.searching
            }

            SearchResults {
                id: results
                anchors.fill: parent
                visible: launcher.searching
                applet: launcher.applet
                favoritesModel: rootModel.favoritesModel
                query: launcher.searching ? search.text : ""
                columns: launcher.columns
                iconSize: launcher.iconSize
                onDone: launcher.done()
                onMenuRequested: (tile, source) => contextMenu.openFor(tile, source)
            }

            Kirigami.PlaceholderMessage {
                anchors.centerIn: parent
                width: parent.width * 0.6
                visible: launcher.searching ? results.empty && !results.querying : grid.count === 0
                icon.name: launcher.searching ? "edit-none" : "bookmarks"
                text: launcher.searching ? i18n("No results for “%1”", search.text.trim()) : i18n("No favorites yet")
                explanation: launcher.searching ? "" : i18n("Right-click any application to add it here.")
            }
        }
    }

    PC3.Menu {
        id: contextMenu
        popupType: QQC2.Popup.Item

        property string favoriteId
        property int row: -1
        property var source: null
        property var actions: []
        readonly property var favorites: rootModel.favoritesModel
        property bool isFavorite: false

        function openFor(tile: Item, model: var): void {
            source = model;
            row = tile.index;
            favoriteId = tile.favoriteId;
            isFavorite = favoriteId !== "" && favorites.isFavorite(favoriteId);
            actions = tile.actions.filter(a => a.text && a.actionId && !a.subActions);
            if (favoriteId !== "" || actions.length > 0) {
                popup();
            }
        }

        PC3.MenuItem {
            visible: contextMenu.favoriteId !== ""
            height: visible ? implicitHeight : 0
            icon.name: contextMenu.isFavorite ? "bookmark-remove" : "bookmark-new"
            text: contextMenu.isFavorite ? i18n("Remove from Favorites") : i18n("Add to Favorites")
            onTriggered: contextMenu.isFavorite ? contextMenu.favorites.removeFavorite(contextMenu.favoriteId) : contextMenu.favorites.addFavorite(contextMenu.favoriteId)
        }
        Instantiator {
            model: contextMenu.actions
            delegate: PC3.MenuItem {
                required property var modelData
                text: modelData.text
                icon.name: modelData.icon || ""
                onTriggered: {
                    if (contextMenu.source.trigger(contextMenu.row, modelData.actionId, modelData.actionArgument)) {
                        launcher.done();
                    }
                }
            }
            onObjectAdded: (index, object) => contextMenu.insertItem(index + 1, object)
            onObjectRemoved: (index, object) => contextMenu.removeItem(object)
        }
    }
}
