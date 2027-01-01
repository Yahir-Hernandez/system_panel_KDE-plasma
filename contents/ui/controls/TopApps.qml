// SPDX-License-Identifier: LGPL-2.0-or-later
//
// Las aplicaciones que más consumen, con los mismos datos que el Monitor del
// sistema de KDE, y un botón para cerrarlas.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.coreaddons as KCoreAddons
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.process as Process
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid

Item {
    id: topApps

    // "usage", "memory" o "gpu_usage"
    property string by: "usage"
    property bool active: false
    readonly property bool hasGpu: Array.from(model.availableAttributes).includes("gpu_usage")

    // La aplicación por la que se pregunta antes de cerrarla
    property string asking: ""
    property var pids: ({})
    // Cuándo se pidió cerrar cada una
    property var asked: ({})
    property string problem: ""
    // Las primeras lecturas de la CPU aún no dicen nada: hasta entonces se ordena siempre.
    property real settled: 0
    onActiveChanged: settled = Date.now() + 5000

    onByChanged: {
        asking = "";
        settled = Math.max(settled, Date.now() + 500);
        list.positionViewAtBeginning();
        read();
    }
    // Devuelve false si no había nada que cancelar.
    function cancel(): bool {
        const had = asking !== "";
        asking = "";
        return had;
    }

    function closable(key: string): bool {
        return key !== "services" && !/plasmashell|kwin|ksmserver|plasma_session|startplasma/i.test(key);
    }
    function send(key: string, name: string, force: bool): void {
        asking = "";
        const result = controller.sendSignal(pids[key] ?? [], force ? Process.Signal.KillSignal : Process.Signal.TerminateSignal);
        if (result === Process.Result.Success || result === Process.Result.NoSuchProcess) {
            problem = "";
            asked[key] = Date.now();
        } else {
            problem = i18n("%1 could not be closed", name);
        }
        read();
    }

    function read(): void {
        const columns = Array.from(model.enabledAttributes);
        const all = {};
        const found = [];
        for (let row = 0; row < model.rowCount(); ++row) {
            const get = (attribute, role) => model.data(model.index(row, columns.indexOf(attribute)), role ?? Process.ProcessDataModel.Value);
            const ids = Array.from(get("appName", Process.ProcessDataModel.PIDs) ?? []);
            const name = String(get("appName") ?? "");
            if (ids.length === 0 || name === "") {
                continue;
            }
            const key = String(get("menuId") || name);
            const share = attribute => columns.includes(attribute) ? (Number(get(attribute)) || 0) / (get(attribute, Process.ProcessDataModel.Maximum) || 100) : 0;
            all[key] = ids;
            const waiting = key in asked ? Date.now() - asked[key] : Infinity;
            found.push({
                key: key,
                name: name,
                icon: String(get("iconName") || ""),
                usage: share("usage"),
                memory: share("memory"),
                gpu: share("gpu_usage"),
                bytes: (Number(get("memory")) || 0) * 1024,
                video: columns.includes("gpu_memory") ? (Number(get("gpu_memory")) || 0) * 1024 : 0,
                // Pasados unos segundos ya no se está cerrando: no responde.
                phase: waiting < 5000 ? "closing" : waiting < 60000 ? "stuck" : ""
            });
        }
        pids = all;
        for (const key in asked) {
            if (!(key in all)) {
                delete asked[key];
            }
        }
        if (asking !== "" && !(asking in all)) {
            asking = "";
        }
        const field = by === "gpu_usage" ? "gpu" : by;
        found.sort((a, b) => b[field] - a[field] || b.memory - a.memory);

        // Con el cursor encima nadie cambia de lugar, para no cerrar otra por error.
        const still = (hover.hovered && Date.now() > settled) || asking !== "";
        for (let i = rows.count - 1; i >= 0; --i) {
            if (!(rows.get(i).key in all)) {
                rows.remove(i);
            }
        }
        for (let i = 0; i < found.length; ++i) {
            let at = -1;
            for (let j = 0; j < rows.count && at < 0; ++j) {
                if (rows.get(j).key === found[i].key) {
                    at = j;
                }
            }
            if (at < 0) {
                still ? rows.append(found[i]) : rows.insert(i, found[i]);
            } else {
                rows.set(at, found[i]);
                if (!still && at !== i) {
                    rows.move(at, i, 1);
                }
            }
        }
    }

    ListModel { id: rows }
    Process.ProcessController { id: controller }
    Process.ApplicationDataModel {
        id: model
        enabled: topApps.active
        enabledAttributes: ["appName", "iconName", "menuId", "usage", "memory", ...(topApps.hasGpu ? ["gpu_usage", "gpu_memory"] : [])]
        // Lo que no es una aplicación va junto en un solo renglón, como en KDE.
        cgroupMapping: ({
            "session.slice": "services",
            "background.slice": "services",
            "org.a11y.atspi.Registry": "services",
            "org.kde.discover.notifier": "services",
            "geoclue": "services",
            "org.kde.kunifiedpush": "services",
            "dconf.service": "services",
            "flatpak-session-helper.service": "services",
            "gpg-agent.service": "services",
            "org.kde.xwaylandvideobridge": "services",
            "org.kde.kalendarac": "services",
            "xdg-desktop-portal-gtk.service": "services",
            "org.kde.kdeconnect": "services",
            "org.kde.kwalletd6": "services",
            "org.kde.kclockd": "services"
        })
        applicationOverrides: ({
            services: { menuId: "services", appName: i18n("Plasma and services"), iconName: "preferences-system-services" }
        })
    }
    Timer {
        interval: 1000
        running: topApps.active
        repeat: true
        triggeredOnStart: true
        onTriggered: topApps.read()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        PC3.Label {
            Layout.fillWidth: true
            visible: topApps.problem !== ""
            text: topApps.problem
            textFormat: Text.PlainText
            color: Kirigami.Theme.negativeTextColor
            wrapMode: Text.Wrap
        }
        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: rows
            clip: true
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: PC3.ScrollBar { visible: size < 1 }
            move: Transition { enabled: Plasmoid.configuration.showAnimations; NumberAnimation { property: "y"; duration: 200; easing.type: Easing.OutCubic } }
            moveDisplaced: Transition { enabled: Plasmoid.configuration.showAnimations; NumberAnimation { property: "y"; duration: 200; easing.type: Easing.OutCubic } }
            HoverHandler { id: hover }

            delegate: Item {
                id: entry
                required property string key
                required property string name
                required property string icon
                required property real usage
                required property real memory
                required property real gpu
                required property real bytes
                required property real video
                required property string phase
                readonly property bool asking: topApps.asking === key
                readonly property real share: topApps.by === "memory" ? memory : topApps.by === "gpu_usage" ? gpu : usage

                width: list.width - Kirigami.Units.gridUnit * 0.6
                height: Kirigami.Units.gridUnit * 2
                Accessible.role: Accessible.ListItem
                Accessible.name: name

                Rectangle {
                    anchors.fill: parent
                    radius: Kirigami.Units.gridUnit * 0.5 * Plasmoid.configuration.cornerRoundness / 100
                    color: Qt.alpha(Kirigami.Theme.textColor, rowHover.hovered || entry.asking ? 0.1 : 0.04)
                    clip: true
                    Rectangle {
                        visible: !entry.asking
                        width: parent.width * Math.min(1, entry.share)
                        height: parent.height
                        radius: parent.radius
                        color: Qt.alpha(Kirigami.Theme.highlightColor, 0.3)
                        Behavior on width { enabled: Plasmoid.configuration.showAnimations; NumberAnimation { duration: 300 } }
                    }
                }
                HoverHandler { id: rowHover }

                RowLayout {
                    anchors { fill: parent; leftMargin: Kirigami.Units.gridUnit * 0.4; rightMargin: Kirigami.Units.smallSpacing }
                    spacing: Kirigami.Units.gridUnit * 0.4

                    Kirigami.Icon {
                        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                        source: entry.icon || "application-x-executable"
                        fallback: "application-x-executable"
                    }
                    PC3.Label {
                        Layout.fillWidth: true
                        text: entry.asking ? i18n("Close %1? Unsaved changes are lost.", entry.name) : entry.name
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        opacity: entry.phase === "closing" ? 0.5 : 1
                    }

                    // Consumo
                    PC3.Label {
                        visible: !entry.asking && entry.phase === ""
                        text: {
                            const percent = (topApps.by === "gpu_usage" ? entry.gpu : entry.usage) * 100;
                            return i18n("%1%", percent < 10 ? percent.toLocaleString(Qt.locale(), "f", 1) : Math.round(percent));
                        }
                        font.weight: topApps.by === "memory" ? Font.Normal : Font.DemiBold
                        opacity: topApps.by === "memory" ? 0.7 : 1
                    }
                    PC3.Label {
                        visible: !entry.asking && entry.phase === ""
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 4
                        horizontalAlignment: Text.AlignRight
                        text: KCoreAddons.Format.formatByteSize(topApps.by === "gpu_usage" ? entry.video : entry.bytes)
                        font.weight: topApps.by === "memory" ? Font.DemiBold : Font.Normal
                        opacity: topApps.by === "memory" ? 1 : 0.7
                    }
                    PC3.Label {
                        visible: !entry.asking && entry.phase !== ""
                        text: entry.phase === "closing" ? i18n("Closing…") : i18n("Not responding")
                        opacity: 0.7
                    }
                    PC3.ToolButton {
                        id: closeButton
                        visible: !entry.asking && entry.phase === ""
                        // Siempre ocupa su lugar, para que las cifras no se muevan.
                        enabled: topApps.closable(entry.key)
                        opacity: !enabled ? 0 : rowHover.hovered || visualFocus ? 1 : 0.35
                        icon.name: "window-close-symbolic"
                        text: i18n("Close %1", entry.name)
                        display: PC3.AbstractButton.IconOnly
                        onClicked: topApps.asking = entry.key
                        PC3.ToolTip { text: parent.text }
                    }

                    // Confirmación
                    PC3.Button {
                        visible: entry.asking
                        text: i18n("Close")
                        onClicked: topApps.send(entry.key, entry.name, false)
                    }
                    PC3.Button {
                        visible: entry.asking
                        text: i18n("Cancel")
                        onClicked: topApps.asking = ""
                    }
                    PC3.Button {
                        visible: !entry.asking && entry.phase === "stuck"
                        text: i18n("Force to close")
                        onClicked: topApps.send(entry.key, entry.name, true)
                    }
                }
            }

            PC3.Label {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.gridUnit * 2
                visible: list.count === 0
                text: model.available ? i18n("Reading applications…") : i18n("This system does not report usage by application.")
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                opacity: 0.7
            }
        }
    }
}
