import "../../components"
import "../../theme"
import QtQuick
import QtQuick.Layouts
import Quickshell

Chip {
    id: root

    implicitWidth: actions.implicitWidth + Theme.chipPadding * 2

    RowLayout {
        id: actions

        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: [
                { icon: "󰀻", command: ["rofi", "-show", "drun"] },
                { icon: "󰍉", command: ["rofi", "-show", "window"] }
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
                    onClicked: Quickshell.execDetached(parent.modelData.command)
                }
            }
        }
    }
}
