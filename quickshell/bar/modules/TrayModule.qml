// StatusNotifier system tray for the Impasto bar.

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

import "../../theme"

Item {
    id: root

    implicitWidth: icons.implicitWidth
    implicitHeight: Theme.capsuleHeight

    Row {
        id: icons

        anchors.fill: parent
        spacing: 2

        Repeater {
            model: SystemTray.items

            Item {
                id: entry

                required property var modelData

                width: Theme.capsuleHeight - 6
                height: Theme.capsuleHeight

                Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: parent.width
                radius: width / 2
                color: Theme.islandSurfaceHover
                opacity: mouse.containsMouse ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durationFast }
                }
            }

                Image {
                id: icon

                anchors.centerIn: parent
                width: Math.round(Theme.capsuleHeight * 0.5)
                height: width
                source: entry.modelData.icon
            }

                QsMenuAnchor {
                id: menuAnchor
                menu: entry.modelData.menu
                anchor.item: entry
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }

                MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                onClicked: event => {
                    if (event.button === Qt.RightButton
                            || (event.button === Qt.LeftButton && entry.modelData.onlyMenu)) {
                        if (entry.modelData.hasMenu)
                            menuAnchor.open()
                    } else if (event.button === Qt.MiddleButton) {
                        entry.modelData.secondaryActivate()
                    } else {
                        entry.modelData.activate()
                    }
                }

                onWheel: wheel => entry.modelData.scroll(
                    wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x,
                    wheel.angleDelta.y === 0)
                }
            }
        }
    }
}
