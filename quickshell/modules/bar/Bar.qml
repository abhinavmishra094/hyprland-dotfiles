import "../../theme"
import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: barWindow

    required property var shellScreen

    screen: shellScreen
    color: "transparent"
    aboveWindows: true
    focusable: false
    exclusiveZone: Theme.chipHeight + Theme.outerMargin * 2
    implicitHeight: Theme.chipHeight + Theme.outerMargin * 2

    anchors {
        top: true
        left: true
        right: true
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"

        RowLayout {
            id: barContent

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Theme.outerMargin
            spacing: Theme.innerSpacing

            WorkspaceList {
                Layout.alignment: Qt.AlignVCenter
            }

            LauncherGroup {
                id: launcherGroup
                panelWindow: barWindow
                Layout.alignment: Qt.AlignVCenter
            }

            ActiveWindow {
                Layout.alignment: Qt.AlignVCenter
                maxWidth: Math.max(180, Math.min(420, barWindow.width * 0.25))
            }

            ClockAudioGroup {
                panelWindow: barWindow
                Layout.alignment: Qt.AlignVCenter
            }

            Tray {
                panelWindow: barWindow
                Layout.alignment: Qt.AlignVCenter
            }
        }

    }

}
