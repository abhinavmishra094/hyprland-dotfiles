import "../../theme"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    required property var anchorItem
    required property var panelWindow
    property bool open: false
    property var applications: []
    property var windows: []
    property var clipboardEntries: []
    property string query: ""
    property int selectedIndex: 0
    property var results: []
    readonly property string modeIcon: query.startsWith("=") ? "󰃬" : query.startsWith("@") ? "󰖯" : query.startsWith("'") ? "󰅍" : query.startsWith(">") ? "󰆍" : "󰀻"

    function filterApplications(value) {
        const needle = value.trim().toLowerCase();
        if (needle.startsWith("=")) {
            const expression = needle.slice(1).trim();
            if (!/^[0-9+\-*/(). %]+$/.test(expression) || expression === "")
                return [];
            try {
                const answer = Function(`"use strict"; return (${expression})`)();
                return Number.isFinite(answer) ? [{ kind: "calculation", name: `${answer}`, subtitle: `${expression} · Enter copies the result`, icon: "󰃬" }] : [];
            } catch (error) {
                return [];
            }
        }
        if (needle.startsWith("@")) {
            const term = needle.slice(1).trim();
            return windows.filter((entry) => term === "" || entry.name.toLowerCase().includes(term) || entry.subtitle.toLowerCase().includes(term)).slice(0, 9);
        }
        if (needle.startsWith("'")) {
            const term = needle.slice(1).trim();
            return clipboardEntries.filter((entry) => term === "" || entry.name.toLowerCase().includes(term)).slice(0, 9);
        }
        if (needle.startsWith(">")) {
            const term = needle.slice(1).trim();
            const actions = [
                { kind: "action", name: "Lock screen", subtitle: "Secure this session", icon: "󰌾", command: ["hyprlock"] },
                { kind: "action", name: "Audio mixer", subtitle: "Open PipeWire controls", icon: "󰕾", command: ["pavucontrol"] },
                { kind: "action", name: "File manager", subtitle: "Browse files", icon: "󰉋", command: ["thunar"] },
                { kind: "action", name: "Power off", subtitle: "Shut down the computer", icon: "󰐥", command: ["systemctl", "poweroff"] }
            ];
            return actions.filter((entry) => term === "" || entry.name.toLowerCase().includes(term));
        }
        const matching = applications.filter((app) => needle === "" || app.name.toLowerCase().includes(needle) || app.keywords.includes(needle));
        return matching.slice(0, 9).map((app) => Object.assign({ kind: "app" }, app));
    }

    function rebuildResults() {
        results = filterApplications(query);
        selectedIndex = 0;
        Qt.callLater(() => resultList.positionViewAtBeginning());
    }

    function show() {
        showMode("");
    }

    function showMode(prefix) {
        open = true;
        query = prefix;
        searchField.text = prefix;
        selectedIndex = 0;
        appIndex.running = true;
        windowIndex.running = true;
        clipboardIndex.running = true;
        rebuildResults();
        Qt.callLater(() => searchField.forceActiveFocus());
    }

    function toggle() {
        if (open)
            open = false;
        else
            show();
    }

    function moveSelection(delta) {
        if (results.length === 0)
            return;
        selectedIndex = (selectedIndex + delta + results.length) % results.length;
        resultList.positionViewAtIndex(selectedIndex, ListView.Contain);
    }

    function launch(entry) {
        if (!entry)
            return;
        if (entry.kind === "app")
            Quickshell.execDetached(["gtk-launch", entry.id]);
        else if (entry.kind === "window")
            Quickshell.execDetached(["hyprctl", "dispatch", "focuswindow", `address:${entry.address}`]);
        else if (entry.kind === "clipboard")
            Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "_", entry.raw]);
        else if (entry.kind === "calculation")
            Quickshell.execDetached(["wl-copy", "--", entry.name]);
        else if (entry.kind === "action")
            Quickshell.execDetached(entry.command);
        open = false;
    }

    width: 0
    height: 0

    IpcHandler {
        target: "islandLauncher"

        function apps(): void {
            root.showMode("");
        }

        function windows(): void {
            root.showMode("@");
        }
    }

    Process {
        id: appIndex
        command: ["python3", Quickshell.shellPath("scripts/applications.py")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.applications = JSON.parse(text || "[]");
                    root.rebuildResults();
                } catch (error) {
                    root.applications = [];
                }
            }
        }
    }

    Process {
        id: windowIndex
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.windows = JSON.parse(text || "[]").map((client) => ({ kind: "window", name: client.title || client.class || "Window", subtitle: `${client.class || "Application"} · workspace ${client.workspace ? client.workspace.id : "?"}`, icon: "󰖯", address: client.address }));
                    root.rebuildResults();
                } catch (error) {
                    root.windows = [];
                }
            }
        }
    }

    Process {
        id: clipboardIndex
        command: ["sh", "-c", "cliphist list 2>/dev/null | head -50 || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.clipboardEntries = (text.trim() ? text.trim().split("\n") : []).map((line) => {
                    const tab = line.indexOf("\t");
                    const label = tab >= 0 ? line.slice(tab + 1) : line;
                    return { kind: "clipboard", name: label, subtitle: "Clipboard history · Enter copies it", icon: "󰅍", raw: line };
                });
                root.rebuildResults();
            }
        }
    }

    PanelWindow {
        id: overlay
        visible: root.open
        color: "transparent"
        aboveWindows: true
        focusable: true
        screen: root.panelWindow.screen
        anchors { top: true; left: true; right: true; bottom: true }
        margins.top: root.panelWindow.height + Theme.innerSpacing
        MouseArea { anchors.fill: parent; onClicked: root.open = false }
    }

    PopupWindow {
        id: popup
        visible: root.open
        color: "transparent"
        implicitWidth: Math.min(580, root.panelWindow.width - Theme.outerMargin * 4)
        implicitHeight: 570

        anchor {
            window: root.panelWindow
            rect.x: Math.max(Theme.outerMargin, (root.panelWindow.width - popup.implicitWidth) / 2)
            rect.y: root.panelWindow.height + Theme.innerSpacing
            adjustment: PopupAdjustment.All
        }

        Rectangle {
            anchors.fill: parent
            radius: 26
            color: Theme.barSurface
            border.width: 1
            border.color: Theme.barBorder

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    spacing: 12

                    Text {
                        text: root.modeIcon
                        color: Theme.clock
                        font.family: Theme.fontFamily
                        font.pixelSize: 17
                    }

                    TextInput {
                        id: searchField
                        Layout.fillWidth: true
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: 17
                        selectByMouse: true
                        clip: true
                        selectionColor: Theme.focusedWorkspace
                        selectedTextColor: Theme.focusedWorkspaceForeground
                        onTextChanged: {
                            root.query = text;
                            root.rebuildResults();
                        }
                        Keys.onEscapePressed: root.open = false
                        Keys.onUpPressed: root.moveSelection(-1)
                        Keys.onDownPressed: root.moveSelection(1)
                        Keys.onReturnPressed: root.launch(root.results[root.selectedIndex])
                        Keys.onEnterPressed: root.launch(root.results[root.selectedIndex])

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: searchField.text === ""
                            text: root.query.startsWith("=") ? "Calculate…" : root.query.startsWith("@") ? "Find a window…" : root.query.startsWith("'") ? "Search clipboard…" : root.query.startsWith(">") ? "Run a desk action…" : "Search applications…"
                            color: Theme.mutedForeground
                            font: searchField.font
                        }
                    }

                    Text {
                        text: "esc"
                        color: Theme.mutedForeground
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.barBorder }

                Text {
                    Layout.fillWidth: true
                    visible: root.results.length === 0
                    text: root.applications.length === 0 ? "Building application index…" : "No application matches"
                    color: Theme.mutedForeground
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                }

                ListView {
                    id: resultList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: ScriptModel {
                        values: root.results
                    }
                    spacing: 3
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        id: resultRow
                        required property var modelData
                        required property int index
                        width: ListView.view.width
                        height: 48
                        radius: 12
                        color: index === root.selectedIndex ? Theme.barSurfaceHover : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 12

                            Item {
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28

                                Image {
                                    id: appIcon
                                    anchors.fill: parent
                                    source: resultRow.modelData.kind === "app" && resultRow.modelData.icon ? Quickshell.iconPath(resultRow.modelData.icon, true) : ""
                                    sourceSize.width: 56
                                    sourceSize.height: 56
                                    asynchronous: true
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: appIcon.status !== Image.Ready
                                    text: resultRow.modelData.icon || "󰀻"
                                    color: Theme.clock
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 16
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text { Layout.fillWidth: true; text: resultRow.modelData.name; elide: Text.ElideRight; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 15; font.weight: Font.DemiBold }
                                Text { Layout.fillWidth: true; text: resultRow.modelData.subtitle; elide: Text.ElideRight; color: Theme.mutedForeground; font.family: Theme.fontFamily; font.pixelSize: 11 }
                            }

                            Text { text: "↵"; color: Theme.mutedForeground; visible: resultRow.index === root.selectedIndex; font.pixelSize: 14 }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: root.selectedIndex = resultRow.index
                            onClicked: root.launch(resultRow.modelData)
                        }
                    }
                }
            }
        }
    }
}
