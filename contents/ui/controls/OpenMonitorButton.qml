// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as Plasma5Support

PC3.ToolButton {
    signal done()
    icon.name: "window-new"
    text: i18n("Open System Monitor")
    display: PC3.AbstractButton.IconOnly
    onClicked: {
        // Without the redirection, the monitor would inherit a pipe that closes right away
        // and would die when writing its first message.
        shell.connectSource("kstart --application org.kde.plasma-systemmonitor >/dev/null 2>&1");
        done();
    }
    PC3.ToolTip { text: parent.text }

    Plasma5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }
}
