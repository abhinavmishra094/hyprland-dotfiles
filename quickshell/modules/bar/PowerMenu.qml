import "../../theme"
import QtQuick
import Quickshell

Item {
    id: root

    required property var panelWindow

    implicitWidth: icon.implicitWidth + Theme.chipPadding + 4
    implicitHeight: Theme.chipHeight

    function anchorCenterX() {
        const target = root.panelWindow.contentItem || root.panelWindow;
        const point = root.mapToItem(target, root.width / 2, 0);
        return point.x;
    }

    Text {
        id: icon

        anchors.left: parent.left
        anchors.leftMargin: Theme.chipPadding
        anchors.verticalCenter: parent.verticalCenter
        text: "󰌾"
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.weight: Theme.fontWeight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: menu.open = !menu.open
    }

    Item {
        id: menu

        property bool open: false

        onOpenChanged: {
            overlay.visible = open;
            popup.visible = open;
        }

        PanelWindow {
            id: overlay

            visible: false
            color: "transparent"
            aboveWindows: true
            focusable: true
            screen: root.panelWindow.screen

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            margins.top: root.panelWindow.height + 6

            MouseArea {
                anchors.fill: parent
                onClicked: menu.open = false
            }
        }

        PopupWindow {
            id: popup

            visible: false
            color: "transparent"
            implicitWidth: 154
            implicitHeight: menuContent.implicitHeight

            anchor {
                window: root.panelWindow
                rect.x: Math.max(Theme.outerMargin, Math.min(root.panelWindow.width - Theme.outerMargin - popup.implicitWidth, root.anchorCenterX() - popup.implicitWidth / 2))
                rect.y: root.panelWindow.height + 6
                adjustment: PopupAdjustment.All
            }

            Rectangle {
                anchors.fill: parent
                radius: Theme.radius
                color: Theme.panel
                border.width: Theme.borderWidth
                border.color: Theme.border

                Column {
                    id: menuContent

                    anchors.fill: parent
                    spacing: 0

                    Repeater {
                        model: [
                            { label: "Lock", icon: "󰌾", command: ["hyprlock"] },
                            { label: "Restart", icon: "󰜉", command: ["systemctl", "reboot"] },
                            { label: "Shut down", icon: "󰐥", command: ["systemctl", "poweroff"] }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            required property int index

                            width: menuContent.width
                            height: 35
                            radius: 0
                            color: rowMouse.containsMouse ? Theme.hover : "transparent"

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                spacing: 9

                                Text {
                                    text: parent.parent.modelData.icon
                                    color: Theme.foreground
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 17
                                }

                                Text {
                                    text: parent.parent.modelData.label
                                    color: Theme.foreground
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 15
                                }
                            }

                            MouseArea {
                                id: rowMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    menu.open = false;
                                    Quickshell.execDetached(parent.modelData.command);
                                }
                            }

                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: 1
                                color: Theme.border
                                visible: index < 2
                            }
                        }
                    }
                }
            }
        }
    }
}
