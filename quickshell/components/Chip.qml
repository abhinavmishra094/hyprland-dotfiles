import "../theme"
import QtQuick

Rectangle {
    id: chip

    property color chipColor: Theme.barSurface
    property color borderColor: Theme.barBorder
    property color textColor: Theme.foreground
    property bool hovered: false
    property bool flatLeft: false
    property bool flatRight: false

    implicitHeight: Theme.chipHeight
    radius: Theme.radius
    color: hovered ? Theme.barSurfaceHover : chipColor
    border.width: Theme.borderWidth
    border.color: borderColor
    topLeftRadius: flatLeft ? 0 : radius
    bottomLeftRadius: flatLeft ? 0 : radius
    topRightRadius: flatRight ? 0 : radius
    bottomRightRadius: flatRight ? 0 : radius

    Behavior on color {
        ColorAnimation { duration: 140 }
    }

    Behavior on implicitWidth {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }
}
