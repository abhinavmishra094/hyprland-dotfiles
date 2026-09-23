import "../../components"
import "../../theme"
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Chip {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinkAudio: sink ? sink.audio : null
    property int fallbackVolume: -1
    property bool fallbackMuted: false

    function refreshVolume() {
        volumeProcess.running = false;
        volumeProcess.running = true;
    }

    function sinkIcon() {
        if (!root.sinkAudio)
            return "🔈";

        if (root.sinkAudio.muted)
            return "🔇";

        const description = ((root.sink && (root.sink.description || root.sink.nickname || root.sink.name)) || "").toLowerCase();
        if (description.includes("headphone") || description.includes("headset"))
            return "🎧";

        return "🔈";
    }

    function sinkText() {
        if (!root.sinkAudio && root.fallbackVolume < 0)
            return "🔈 --%";

        if ((root.sinkAudio && root.sinkAudio.muted) || (!root.sinkAudio && root.fallbackMuted))
            return "🔇 Muted";

        const volume = root.sinkAudio ? Math.round(root.sinkAudio.volume * 100) : root.fallbackVolume;
        return `${root.sinkIcon()} ${volume}%`;
    }

    flatLeft: true
    flatRight: true
    implicitWidth: label.implicitWidth + Theme.chipPadding * 2

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    Process {
        id: volumeProcess

        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/Volume:\s+([0-9.]+)/);
                root.fallbackVolume = match ? Math.round(parseFloat(match[1]) * 100) : -1;
                root.fallbackMuted = text.includes("[MUTED]");
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshVolume()
    }

    Text {
        id: label

        anchors.centerIn: parent
        text: root.sinkText()
        color: Theme.volume
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.weight: Theme.fontWeight
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: function(mouse) {
            if (mouse.button === Qt.LeftButton)
                Quickshell.execDetached(["pavucontrol"]);
            else if (mouse.button === Qt.RightButton && root.sinkAudio)
                root.sinkAudio.muted = !root.sinkAudio.muted;
            else if (mouse.button === Qt.RightButton) {
                Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
                refreshTimer.restart();
            }
        }
        onWheel: function(wheel) {
            const change = wheel.angleDelta.y > 0 ? "5%+" : "5%-";
            Quickshell.execDetached(["wpctl", "set-volume", "-l", "2.0", "@DEFAULT_AUDIO_SINK@", change]);
            refreshTimer.restart();
        }
    }

    Timer {
        id: refreshTimer

        interval: 100
        onTriggered: root.refreshVolume()
    }

}
