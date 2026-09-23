import "../../components"
import "../../theme"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Chip {
    id: root

    required property var panelWindow

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinkAudio: sink ? sink.audio : null
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sourceAudio: source ? source.audio : null
    property int fallbackSinkVolume: -1
    property bool fallbackSinkMuted: false

    function refreshSinkVolume() {
        sinkVolumeProcess.running = false;
        sinkVolumeProcess.running = true;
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
        if (!root.sinkAudio && root.fallbackSinkVolume < 0)
            return "🔈 --%";

        if ((root.sinkAudio && root.sinkAudio.muted) || (!root.sinkAudio && root.fallbackSinkMuted))
            return "🔇 Muted";

        const volume = root.sinkAudio ? Math.round(root.sinkAudio.volume * 100) : root.fallbackSinkVolume;
        return `${root.sinkIcon()} ${volume}%`;
    }

    function sourceText() {
        if (!root.sourceAudio)
            return " --%";

        if (root.sourceAudio.muted)
            return " Muted";

        return ` ${Math.round(root.sourceAudio.volume * 100)}%`;
    }

    flatLeft: true
    implicitWidth: row.implicitWidth + Theme.chipPadding * 2

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    Process {
        id: sinkVolumeProcess

        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/Volume:\s+([0-9.]+)/);
                root.fallbackSinkVolume = match ? Math.round(parseFloat(match[1]) * 100) : -1;
                root.fallbackSinkMuted = text.includes("[MUTED]");
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshSinkVolume()
    }

    RowLayout {
        id: row

        anchors.fill: parent
        anchors.leftMargin: Theme.chipPadding
        anchors.rightMargin: Theme.chipPadding
        spacing: 0

        Item {
            implicitWidth: sinkLabel.implicitWidth + Theme.chipPadding
            Layout.alignment: Qt.AlignVCenter
            Layout.fillHeight: true

            Text {
                id: sinkLabel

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
                        sinkRefreshTimer.restart();
                    }
                }
                onWheel: function(wheel) {
                    const change = wheel.angleDelta.y > 0 ? "5%+" : "5%-";
                    Quickshell.execDetached(["wpctl", "set-volume", "-l", "2.0", "@DEFAULT_AUDIO_SINK@", change]);
                    sinkRefreshTimer.restart();
                }
            }

        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 1
            height: parent.height - 12
            color: Theme.border
        }

        Item {
            implicitWidth: micLabel.implicitWidth + Theme.chipPadding
            Layout.alignment: Qt.AlignVCenter
            Layout.fillHeight: true

            Text {
                id: micLabel

                anchors.centerIn: parent
                text: root.sourceText()
                color: Theme.microphone
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: Theme.fontWeight
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: function(mouse) {
                    if (mouse.button === Qt.RightButton && root.sourceAudio)
                        root.sourceAudio.muted = !root.sourceAudio.muted;

                }
                onWheel: function(wheel) {
                    if (!root.sourceAudio)
                        return ;

                    const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                    const nextVolume = Math.max(0, Math.min(1.5, root.sourceAudio.volume + delta));
                    root.sourceAudio.volume = nextVolume;
                }
            }

        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 1
            height: parent.height
            color: Theme.border
        }

        PowerMenu {
            panelWindow: root.panelWindow
            Layout.alignment: Qt.AlignVCenter
        }

    }

    Timer {
        id: sinkRefreshTimer

        interval: 100
        onTriggered: root.refreshSinkVolume()
    }

}
