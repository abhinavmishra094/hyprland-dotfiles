import "../../components"
import "../../theme"
import QtQuick
import QtQuick.Layouts
import Quickshell

Chip {
    id: root

    required property var panelWindow
    readonly property bool launcherOpen: launcher.open
    implicitWidth: actions.implicitWidth + Theme.chipPadding * 2

    LauncherPanel {
        id: launcher
        anchorItem: root
        panelWindow: root.panelWindow
    }

    function showMode(prefix) {
        launcher.showMode(prefix);
    }

    function closeLauncher() {
        launcher.open = false;
    }

    RowLayout {
        id: actions

        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: [
                { icon: "󰀻", action: "launcher" },
                { icon: "󰍉", action: "windows" }
            ]

            delegate: Rectangle {
                required property var modelData

                implicitWidth: 30
                implicitHeight: 30
                radius: 15
                color: actionMouse.containsMouse ? Theme.barSurfaceHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: parent.modelData.icon
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 17
                    font.weight: Theme.fontWeight
                }

                MouseArea {
                    id: actionMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (parent.modelData.action === "launcher")
                            launcher.toggle();
                        else
                            launcher.showMode("@");
                    }
                }
            }
        }
    }
}
