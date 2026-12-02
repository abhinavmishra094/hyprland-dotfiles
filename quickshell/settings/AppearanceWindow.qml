import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import "../components"
import "../services"
import "../theme"

// The full wallpaper and theme library, opened from the island's
// "Browse" buttons or `qs ipc call wallpaper browse|themes`.
FloatingWindow {
    id: root

    title: "Appearance Library"
    implicitWidth: 1000
    implicitHeight: 720
    color: Theme.island
    visible: false

    property bool themes: false
    property string selection: ""
    readonly property string applied: themes ? ThemeService.activeId : WallpaperService.currentWallpaper
    readonly property var entries: {
        const query = search.text.trim().toLowerCase()
        const source = themes ? ThemeService.availableThemes : WallpaperService.wallpapers
        return query ? source.filter(entry => entry.name.toLowerCase().includes(query)
            || (entry.path ?? "").toLowerCase().includes(query)) : source
    }
    readonly property bool canApply: selection !== "" && selection !== applied
        && (themes || !WallpaperService.applying)
        && entries.some(entry => (entry.id ?? entry.path) === selection)

    function open(showThemes: bool): void {
        themes = showThemes
        search.text = ""
        selection = applied
        if (!showThemes)
            WallpaperService.scan()
        visible = true
        search.forceActiveFocus()
        Qt.callLater(revealSelection)
    }

    function revealSelection(): void {
        const index = entries.findIndex(entry => (entry.id ?? entry.path) === selection)
        if (index >= 0)
            grid.positionViewAtIndex(index, GridView.Center)
    }

    function apply(): void {
        if (!canApply)
            return
        if (themes)
            ThemeService.setTheme(selection)
        else
            WallpaperService.apply(selection)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        // ── HEADER ──────────────────────────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            SegmentedControl {
                Layout.preferredHeight: 32
                implicitHeight: 32
                options: [{ id: "wallpapers", label: "Wallpapers" }, { id: "themes", label: "Themes" }]
                current: root.themes ? "themes" : "wallpapers"
                onSelected: id => root.open(id === "themes")
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 32
                radius: Theme.radiusSmall
                color: Theme.islandSurface
                border.width: 1
                border.color: search.activeFocus ? Theme.accent : Theme.islandBorder

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    visible: search.text === ""
                    text: root.themes ? "Search themes" : `Search ${WallpaperService.wallpapers.length} wallpapers`
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeRegular
                }

                TextInput {
                    id: search
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeRegular
                    clip: true
                    onTextChanged: grid.positionViewAtBeginning()
                    onAccepted: {
                        if (root.entries.length === 1)
                            root.selection = root.entries[0].id ?? root.entries[0].path
                        root.apply()
                    }
                    Keys.onEscapePressed: root.visible = false
                    Keys.onDownPressed: grid.forceActiveFocus()
                }
            }

            PillButton {
                visible: !root.themes
                implicitHeight: 32
                text: "Choose folder…"
                onClicked: WallpaperService.chooseFolder()
            }
            PillButton {
                visible: !root.themes && WallpaperService.folder !== ""
                implicitHeight: 32
                text: "Reset folder"
                onClicked: WallpaperService.setFolder("")
            }
        }

        // ── GRID ────────────────────────────────────────────────────────────
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: root.visible ? root.entries : []
            readonly property int columns: Math.max(1, Math.floor(width / (root.themes ? 230 : 190)))
            cellWidth: Math.floor(width / columns)
            cellHeight: root.themes ? 132 : Math.round(cellWidth * 0.72)
            keyNavigationEnabled: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            Keys.onReturnPressed: root.apply()
            Keys.onEnterPressed: root.apply()
            Keys.onEscapePressed: root.visible = false
            onCurrentIndexChanged: {
                if (activeFocus && currentItem)
                    root.selection = currentItem.entryKey
            }

            Text {
                anchors.centerIn: parent
                visible: grid.count === 0
                text: WallpaperService.scanning ? "Scanning…" : "Nothing matches"
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeMedium
            }

            delegate: Item {
                id: tile
                required property var modelData
                required property int index
                readonly property string entryKey: modelData.id ?? modelData.path
                readonly property bool isApplied: entryKey === root.applied
                readonly property bool isSelected: entryKey === root.selection
                width: grid.cellWidth
                height: grid.cellHeight

                ClippingRectangle {
                    id: card
                    anchors.fill: parent
                    anchors.margins: 6
                    radius: Theme.radiusMedium
                    color: hover.containsMouse ? Theme.islandSurfaceHover : Theme.islandSurface
                    border.width: tile.isSelected ? 2 : 1
                    border.color: tile.isSelected ? Theme.accent
                        : hover.containsMouse ? Theme.islandBorder : Theme.hairline
                    contentUnderBorder: false
                    scale: hover.pressed ? 0.98 : 1
                    Behavior on scale { NumberAnimation { duration: Theme.durationFast } }

                    // Wallpaper: full-bleed thumbnail, name on a scrim.
                    Image {
                        id: thumbnail
                        anchors.fill: parent
                        visible: !root.themes
                        source: !root.themes && tile.modelData.path ? DesktopService.urlOf(tile.modelData.path) : ""
                        sourceSize.width: 360
                        sourceSize.height: 240
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !root.themes && thumbnail.status !== Image.Ready
                        text: thumbnail.status === Image.Error ? "Preview unavailable" : ""
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                    }
                    Rectangle {
                        visible: !root.themes
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 30
                        gradient: Gradient {
                            GradientStop { position: 0; color: "transparent" }
                            GradientStop { position: 1; color: "#cc000000" }
                        }
                        Text {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: Text.AlignVCenter
                            text: tile.modelData.name
                            elide: Text.ElideRight
                            color: Theme.scrimText
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    // Theme: a miniature of the palette.
                    ColumnLayout {
                        visible: root.themes
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        Rectangle {
                            readonly property var c: tile.modelData.colors
                                ?? (ThemeService.dynamicColors ?? null)
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: Theme.radiusSmall
                            color: c ? c.background : Theme.background
                            border.color: Theme.hairline
                            Row {
                                anchors.centerIn: parent
                                spacing: 6
                                Repeater {
                                    model: root.themes
                                        ? (tile.modelData.swatches ?? ThemeService.adaptiveSwatches) : []
                                    Rectangle {
                                        required property color modelData
                                        width: 22
                                        height: 22
                                        radius: 11
                                        color: modelData
                                        border.color: Theme.hairline
                                    }
                                }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                Layout.fillWidth: true
                                text: tile.modelData.name
                                elide: Text.ElideRight
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeRegular
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: tile.modelData.badge ?? ""
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeLabel
                            }
                        }
                    }

                    // "Current" badge.
                    Rectangle {
                        visible: tile.isApplied
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 8
                        radius: Theme.radiusPill
                        color: Theme.accent
                        implicitWidth: badge.implicitWidth + 14
                        implicitHeight: 20
                        Text {
                            id: badge
                            anchors.centerIn: parent
                            text: "✓ Current"
                            color: Theme.accentText
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeLabel
                            font.weight: Font.DemiBold
                        }
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.selection = tile.entryKey
                            grid.currentIndex = tile.index
                            grid.forceActiveFocus()
                        }
                        onDoubleClicked: {
                            root.selection = tile.entryKey
                            root.apply()
                        }
                    }
                }
            }
        }

        // ── FOOTER ──────────────────────────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                readonly property string problem: root.themes ? ThemeService.applyError : WallpaperService.error
                color: problem ? Theme.red : Theme.textMuted
                text: problem
                    || (root.themes
                        ? (ThemeService.applying ? "Updating apps…"
                            : "Applies live to the shell, GTK3, Qt, KDE and terminal apps. GTK4/libadwaita apps update when reopened.")
                        : WallpaperService.applying ? "Applying wallpaper…"
                        : WallpaperService.scanning ? "Scanning…"
                        : `${grid.count} wallpapers · ${WallpaperService.folder || "default folders"}`
                            + (ThemeService.activeId !== "adaptive" ? " · app colours follow the wallpaper only with Adaptive" : ""))
            }
            PillButton {
                implicitHeight: 32
                horizontalPadding: 16
                active: root.canApply
                enabled: root.canApply
                text: root.themes ? "Apply theme" : "Apply wallpaper"
                onClicked: root.apply()
            }
        }
    }
}
