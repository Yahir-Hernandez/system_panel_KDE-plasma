// SPDX-License-Identifier: LGPL-2.0-or-later
// Shows the content of a KDE setting inside the window.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

Item {
    id: page

    required property KdePages pages
    property string current: ""
    property Item applet: null
    // Some settings, such as the input method, are just a button and keep
    // their options in the right-click menu: here they are shown as a list.
    readonly property bool isButton: applet?.fullRepresentationItem instanceof Kirigami.Icon
    // The setting closed itself, for example when opening an application.
    signal dismissed()

    clip: true

    function open(id: string): void {
        close();
        current = id;
        pages.shown = id;
        const item = pages.find(id);
        if (item) {
            attach(item);
        } else {
            pages.create(id);
        }
    }
    function close(): void {
        const old = applet;
        if (current !== "" && pages.shown === current) {
            pages.shown = "";
        }
        applet = null;
        current = "";
        if (old) {
            if (old.fullRepresentationItem) {
                old.fullRepresentationItem.visible = false;
            }
            old.expanded = false;
        }
    }
    function attach(item: Item): void {
        item.expanded = true;
        const content = item.fullRepresentationItem;
        if (!content) {
            return;
        }
        if (content instanceof Kirigami.Icon) {
            content.visible = false;
            applet = item;
            return;
        }
        content.anchors.fill = undefined;
        content.anchors.centerIn = undefined;
        content.parent = holder;
        content.anchors.fill = holder;
        content.visible = true;
        // The setting's header blends into the section, without its own background.
        for (const bar of [content.header, content.footer]) {
            if (bar instanceof PlasmaExtras.PlasmoidHeading && bar.background) {
                bar.background.visible = false;
            }
        }
        applet = item;
        content.forceActiveFocus();
    }

    Connections {
        target: page.pages
        function onAdded(id: string): void {
            if (id === page.current && !page.applet) {
                const item = page.pages.find(id);
                if (item) {
                    page.attach(item);
                }
            }
        }
    }
    Connections {
        target: page.applet
        function onExpandedChanged(): void {
            if (page.applet && !page.applet.expanded) {
                page.dismissed();
            }
        }
    }

    Item { id: holder; anchors.fill: parent }
    ColumnLayout {
        anchors { left: parent.left; right: parent.right; top: parent.top }
        visible: page.isButton
        spacing: Kirigami.Units.smallSpacing

        PC3.Label {
            Layout.fillWidth: true
            Layout.bottomMargin: Kirigami.Units.smallSpacing
            visible: text !== ""
            text: page.isButton ? page.applet.toolTipSubText.split("\n")[0] : ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            opacity: 0.75
        }
        Repeater {
            model: page.isButton ? Array.from(page.applet.Plasmoid.contextualActions).filter(action => action && !action.isSeparator && action.visible) : []
            PC3.ItemDelegate {
                id: option
                required property var modelData
                Layout.fillWidth: true
                text: modelData.text
                icon.name: modelData.icon.name
                enabled: modelData.enabled
                onClicked: modelData.trigger()
                Accessible.checkable: modelData.checkable
                Accessible.checked: modelData.checked
                contentItem: RowLayout {
                    spacing: Kirigami.Units.largeSpacing
                    Kirigami.Icon {
                        implicitWidth: Kirigami.Units.iconSizes.smallMedium
                        implicitHeight: implicitWidth
                        source: option.icon.name
                    }
                    PC3.Label {
                        Layout.fillWidth: true
                        text: option.text
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }
                    Kirigami.Icon {
                        implicitWidth: Kirigami.Units.iconSizes.small
                        implicitHeight: implicitWidth
                        visible: option.modelData.checkable && option.modelData.checked
                        source: "checkmark"
                    }
                }
            }
        }
    }
    PC3.BusyIndicator {
        anchors.centerIn: parent
        running: visible
        visible: page.current !== "" && !page.applet
    }
}
