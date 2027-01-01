// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PC3
import org.kde.plasma.private.sessions as Sessions

PC3.ToolButton {
    id: button
    signal done()
    function closeMenu(): bool {
        const wasOpen = menu.opened;
        menu.close();
        return wasOpen;
    }

    icon.name: "system-shutdown"
    text: i18n("Power and session")
    display: PC3.AbstractButton.IconOnly
    down: pressed || menu.opened
    onClicked: menu.opened ? menu.close() : menu.popup(button, width - menu.width, height)
    PC3.ToolTip { text: parent.text; visible: parent.hovered && !menu.opened }

    Sessions.SessionManagement { id: session }

    // "request…" respeta la confirmación que tengas puesta en Preferencias.
    PC3.Menu {
        id: menu
        popupType: QQC2.Popup.Item
        PC3.MenuItem { icon.name: "system-lock-screen"; text: i18n("Lock"); enabled: session.canLock; onTriggered: { button.done(); session.lock(); } }
        PC3.MenuItem { icon.name: "system-suspend"; text: i18n("Sleep"); enabled: session.canSuspend; onTriggered: { button.done(); session.suspend(); } }
        PC3.MenuItem { icon.name: "system-log-out"; text: i18n("Log Out"); enabled: session.canLogout; onTriggered: { button.done(); session.requestLogout(); } }
        PC3.MenuItem { icon.name: "system-reboot"; text: i18n("Restart"); enabled: session.canReboot; onTriggered: { button.done(); session.requestReboot(); } }
        PC3.MenuItem { icon.name: "system-shutdown"; text: i18n("Shut Down"); enabled: session.canShutdown; onTriggered: { button.done(); session.requestShutdown(); } }
    }
}
