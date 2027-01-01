// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import org.kde.plasma.private.volume

Item {
    readonly property var sink: PreferredDevice.sink
    readonly property int normal: 65536 // 100 % en PulseAudio y PipeWire
    readonly property int level: sink ? Math.round(sink.volume / normal * 100) : 0
    readonly property bool muted: Boolean(sink) && sink.muted

    readonly property bool available: Boolean(sink)
    readonly property bool active: available
    readonly property string iconName: !sink || muted || level === 0 ? "audio-volume-muted" : level < 34 ? "audio-volume-low" : level < 67 ? "audio-volume-medium" : "audio-volume-high"
    readonly property string title: i18n("Volume")
    readonly property string status: muted ? i18n("Muted") : i18n("%1%", level)
    readonly property string wheelHint: i18n("Scroll to adjust volume")
    readonly property string middleHint: muted ? i18n("Middle-click to unmute") : i18n("Middle-click to mute")

    function middleClick(): void { GlobalService.globalMuteSinks(); }

    // Las acciones de las teclas de volumen: respetan el paso y el máximo
    // elegidos en Preferencias del sistema y muestran el mismo aviso.
    property real pending: 0
    function wheel(delta: real, small: bool): void {
        if (pending * delta < 0) {
            pending = 0;
        }
        // Un panel táctil manda muchos avances pequeños; 120 es una muesca.
        pending += delta;
        for (; pending >= 120; pending -= 120) {
            small ? GlobalService.volumeUpSmall() : GlobalService.volumeUp();
        }
        for (; pending <= -120; pending += 120) {
            small ? GlobalService.volumeDownSmall() : GlobalService.volumeDown();
        }
    }
}
