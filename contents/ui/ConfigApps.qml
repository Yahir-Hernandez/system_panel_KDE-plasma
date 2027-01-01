// SPDX-License-Identifier: LGPL-2.0-or-later
// Aplicaciones abiertas ahora mismo, más las ocultas que estén cerradas.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.systemtray as SystemTray

ColumnLayout {
    id: apps

    property var hidden: []
    signal edited(var hidden)

    property list<string> running: []

    function toggle(id: string): void {
        const now = Array.from(hidden);
        edited(now.includes(id) ? now.filter(other => other !== id) : [...now, id]);
    }

    spacing: 0

    component App: QQC2.CheckBox {
        property string app
        checked: !Array.from(apps.hidden).includes(app)
        onToggled: apps.toggle(app)
    }

    Repeater {
        id: open
        model: SystemTray.StatusNotifierModel {}
        RowLayout {
            id: row
            required property var model
            readonly property string app: model.itemId ?? ""
            Component.onCompleted: apps.running = [...apps.running, app]
            Component.onDestruction: apps.running = Array.from(apps.running).filter(other => other !== app)

            App {
                app: row.app
                text: row.model.Title || row.model.ToolTipTitle || row.app
            }
            Kirigami.Icon {
                implicitWidth: Kirigami.Units.iconSizes.smallMedium
                implicitHeight: implicitWidth
                source: row.model.Icon || row.model.IconName || "application-x-executable"
            }
        }
    }
    Repeater {
        model: Array.from(apps.hidden).filter(id => !apps.running.includes(id))
        App {
            required property string modelData
            app: modelData
            text: i18n("%1 (closed)", modelData)
        }
    }
    QQC2.Label {
        visible: open.count === 0 && apps.hidden.length === 0
        text: i18n("No running application has an icon.")
        opacity: 0.7
    }
}
