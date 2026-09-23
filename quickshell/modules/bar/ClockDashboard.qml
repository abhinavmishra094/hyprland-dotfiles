import "../../theme"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Item {
    id: root

    required property var anchorItem
    required property var panelWindow
    property bool open: false
    property date monthDate: new Date(new Date().getFullYear(), new Date().getMonth(), 1)
    property string networkType: "disconnected"
    property string networkName: "Disconnected"
    property string activeInterface: ""
    property int signalStrength: 0
    property string downloadRate: "--"
    property string uploadRate: "--"
    property double lastRxBytes: -1
    property double lastTxBytes: -1
    property double lastSampleMs: 0
    property var wifiRows: []
    property string page: "summary"
    property string mediaTitle: "Nothing playing"
    property string mediaArtist: ""
    property string mediaStatus: "Stopped"
    property string cpuUsage: "--"
    property string memoryUsage: "--"
    property string batteryLevel: "--"
    property string batteryState: "Unavailable"
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinkAudio: sink ? sink.audio : null
    readonly property int islandWidth: Math.min(720, Math.max(560, panelWindow.width - Theme.outerMargin * 4))
    readonly property int islandHeight: 440

    function monthTitle() {
        return Qt.formatDateTime(monthDate, "MMMM yyyy");
    }

    function weekdayLabel(index) {
        const labels = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        return labels[index];
    }

    function monthCell(index) {
        const year = monthDate.getFullYear();
        const month = monthDate.getMonth();
        const firstDay = new Date(year, month, 1);
        const startOffset = firstDay.getDay();
        const daysInMonth = new Date(year, month + 1, 0).getDate();
        const dayNumber = index - startOffset + 1;
        if (dayNumber < 1 || dayNumber > daysInMonth)
            return ({
            "day": "",
            "today": false
        });

        const today = new Date();
        return ({
            "day": `${dayNumber}`,
            "today": today.getFullYear() === year && today.getMonth() === month && today.getDate() === dayNumber
        });
    }

    function shiftMonth(delta) {
        monthDate = new Date(monthDate.getFullYear(), monthDate.getMonth() + delta, 1);
    }

    function refreshNetwork() {
        activeConnectionProcess.running = false;
        signalProcess.running = false;
        wifiListProcess.running = false;
        trafficProcess.running = false;
        activeConnectionProcess.running = true;
        signalProcess.running = true;
        wifiListProcess.running = true;
        trafficProcess.running = true;
    }

    function formatRate(bytesPerSecond) {
        if (bytesPerSecond >= 1024 * 1024)
            return `${(bytesPerSecond / (1024 * 1024)).toFixed(1)} MB/s`;

        if (bytesPerSecond >= 1024)
            return `${(bytesPerSecond / 1024).toFixed(1)} KB/s`;

        return `${Math.round(bytesPerSecond)} B/s`;
    }

    function networkIcon() {
        if (networkType === "wifi") {
            if (signalStrength >= 80)
                return "󰤨";

            if (signalStrength >= 60)
                return "󰤥";

            if (signalStrength >= 40)
                return "󰤢";

            if (signalStrength >= 20)
                return "󰤟";

            return "󰤯";
        }
        if (networkType === "ethernet")
            return "󰈀";

        return "󰌙";
    }

    function networkLabel() {
        return networkType === "wifi" ? "Wi-Fi" : networkType === "ethernet" ? "Ethernet" : "Disconnected";
    }

    function anchorCenterX() {
        const target = root.panelWindow.contentItem || root.panelWindow;
        const point = root.anchorItem.mapToItem(target, root.anchorItem.width / 2, 0);
        return point.x;
    }

    function refreshSummary() {
        mediaProcess.running = false;
        statsProcess.running = false;
        batteryProcess.running = false;
        mediaProcess.running = true;
        statsProcess.running = true;
        batteryProcess.running = true;
    }

    width: 0
    height: 0
    onOpenChanged: {
        overlay.visible = open;
        if (open) {
            page = "summary";
            lastRxBytes = -1;
            lastTxBytes = -1;
            lastSampleMs = 0;
            refreshNetwork();
            refreshSummary();
        }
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

        margins {
            top: root.panelWindow.height + 6
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.open = false
        }

    }

    PopupWindow {
        id: popup

        visible: root.open
        color: "transparent"
        implicitWidth: root.islandWidth
        implicitHeight: root.islandHeight

        anchor {
            window: root.panelWindow
            rect.x: Math.max(Theme.outerMargin, (root.panelWindow.width - popup.implicitWidth) / 2)
            rect.y: root.panelWindow.height + Theme.innerSpacing
            adjustment: PopupAdjustment.All
        }

        Process {
            id: activeConnectionProcess

            command: ["sh", "-c", "nmcli -t -f TYPE,STATE,DEVICE,NAME connection show --active 2>/dev/null | head -1 || true"]

            stdout: StdioCollector {
                onStreamFinished: {
                    const line = text.trim();
                    if (!line) {
                        root.networkType = "disconnected";
                        root.networkName = "Disconnected";
                        root.activeInterface = "";
                        return ;
                    }
                    const parts = line.split(":");
                    const rawType = parts[0] || "";
                    root.networkType = rawType.includes("wireless") || rawType.includes("wifi") ? "wifi" : "ethernet";
                    root.activeInterface = parts[2] || "";
                    root.networkName = parts[3] || "Connected";
                }
            }

        }

        Process {
            id: mediaProcess

            command: ["sh", "-c", "playerctl metadata --format '{{status}}\\t{{title}}\\t{{artist}}' 2>/dev/null || true"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const fields = text.trim().split("\t");
                    root.mediaStatus = fields[0] || "Stopped";
                    root.mediaTitle = fields[1] || "Nothing playing";
                    root.mediaArtist = fields[2] || "";
                }
            }
        }

        Process {
            id: statsProcess

            command: ["sh", "-c", "read cpu u n s i w q sq st g gn < /proc/stat; idle1=$i; total1=$((u+n+s+i+w+q+sq+st)); sleep .15; read cpu u n s i w q sq st g gn < /proc/stat; idle2=$i; total2=$((u+n+s+i+w+q+sq+st)); cpu=$((100*(total2-total1-idle2+idle1)/(total2-total1))); mem=$(free | awk '/Mem:/ {printf \\\"%.0f\\\", $3/$2*100}'); printf '%s %s\\n' \\\"$cpu\\\" \\\"$mem\\\""]
            stdout: StdioCollector {
                onStreamFinished: {
                    const fields = text.trim().split(" ");
                    root.cpuUsage = fields[0] ? `${fields[0]}%` : "--";
                    root.memoryUsage = fields[1] ? `${fields[1]}%` : "--";
                }
            }
        }

        Process {
            id: batteryProcess

            command: ["sh", "-c", "b=$(find /sys/class/power_supply -maxdepth 1 -name 'BAT*' | head -1); if [ -n \\\"$b\\\" ]; then printf '%s\\t%s\\n' \\\"$(cat \\\"$b/capacity\\\")\\\" \\\"$(cat \\\"$b/status\\\")\\\"; fi"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const fields = text.trim().split("\t");
                    root.batteryLevel = fields[0] ? `${fields[0]}%` : "AC";
                    root.batteryState = fields[1] || "Connected";
                }
            }
        }

        Timer {
            interval: 3000
            repeat: true
            running: root.open && root.page === "summary"
            onTriggered: root.refreshSummary()
        }

        Process {
            id: signalProcess

            command: ["sh", "-c", "nmcli -t -f IN-USE,SIGNAL dev wifi 2>/dev/null | grep '^\\*' | cut -d':' -f2 || true"]

            stdout: StdioCollector {
                onStreamFinished: root.signalStrength = parseInt(text.trim()) || 0
            }

        }

        Process {
            id: wifiListProcess

            command: ["sh", "-c", "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan no 2>/dev/null | head -n 6 || true"]

            stdout: StdioCollector {
                onStreamFinished: {
                    const lines = text.trim() ? text.trim().split("\n") : [];
                    root.wifiRows = lines.map((line) => {
                        const parts = line.split(":");
                        return {
                            "active": parts[0] === "*",
                            "ssid": parts[1] || "",
                            "signal": parts[2] || "--",
                            "security": parts.slice(3).join(":") || "Open"
                        };
                    }).filter((row) => {
                        return row.active || row.ssid !== "";
                    }).slice(0, 5);
                }
            }

        }

        Process {
            id: trafficProcess

            command: ["sh", "-c", `iface="${root.activeInterface}"; if [ -z "$iface" ]; then iface=$(ip route | awk '/default/ {print $5; exit}'); fi; if [ -n "$iface" ]; then rx=$(cat /sys/class/net/$iface/statistics/rx_bytes 2>/dev/null || echo 0); tx=$(cat /sys/class/net/$iface/statistics/tx_bytes 2>/dev/null || echo 0); echo "$rx $tx"; fi`]

            stdout: StdioCollector {
                onStreamFinished: {
                    const parts = text.trim().split(" ");
                    if (parts.length < 2)
                        return ;

                    const rx = parseFloat(parts[0]) || 0;
                    const tx = parseFloat(parts[1]) || 0;
                    const now = Date.now();
                    if (root.lastSampleMs > 0 && root.lastRxBytes >= 0 && root.lastTxBytes >= 0) {
                        const elapsedSeconds = Math.max((now - root.lastSampleMs) / 1000, 0.1);
                        root.downloadRate = root.formatRate(Math.max(0, rx - root.lastRxBytes) / elapsedSeconds);
                        root.uploadRate = root.formatRate(Math.max(0, tx - root.lastTxBytes) / elapsedSeconds);
                    }
                    root.lastRxBytes = rx;
                    root.lastTxBytes = tx;
                    root.lastSampleMs = now;
                }
            }

        }

        Timer {
            interval: 15000
            repeat: true
            running: root.open
            onTriggered: root.refreshNetwork()
        }

        Timer {
            interval: 2000
            repeat: true
            running: root.open
            onTriggered: {
                trafficProcess.running = false;
                trafficProcess.running = true;
            }
        }

        Rectangle {
            id: islandSurface

            anchors.fill: parent
            opacity: root.open ? 1 : 0
            radius: 26
            color: Theme.barSurface
            border.width: 1
            border.color: Theme.barBorder

            transform: Scale {
                origin.x: islandSurface.width / 2
                origin.y: 0
                xScale: root.open ? 1 : 0.88
                yScale: root.open ? 1 : 0.88

                Behavior on xScale {
                    NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
                }

                Behavior on yScale {
                    NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
                }
            }

            Behavior on opacity {
                NumberAnimation { duration: 140 }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14
                visible: root.page === "summary"

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34

                    Column {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: Qt.formatDateTime(new Date(), "dddd, d MMMM")
                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 17
                            font.weight: Theme.fontWeight
                        }

                        Text {
                            text: "Control island"
                            color: Theme.mutedForeground
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                    }

                    Rectangle {
                        implicitWidth: 92
                        implicitHeight: 30
                        radius: 15
                        color: detailMouse.containsMouse ? Theme.barSurfaceHover : "transparent"
                        border.width: 1
                        border.color: Theme.barBorder

                        Text { anchors.centerIn: parent; text: "Details  ›"; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 13 }
                        MouseArea { id: detailMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.page = "details" }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 2
                    columnSpacing: 12
                    rowSpacing: 12

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 18
                        color: Theme.barSurfaceHover
                        border.width: 1
                        border.color: Theme.barBorder

                        Column {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 8
                            Text { text: "󰎇  Now playing"; color: Theme.clock; font.family: Theme.fontFamily; font.pixelSize: 14; font.weight: Theme.fontWeight }
                            Text { width: parent.width; text: root.mediaTitle; elide: Text.ElideRight; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 18; font.weight: Theme.fontWeight }
                            Text { width: parent.width; text: root.mediaArtist || root.mediaStatus; elide: Text.ElideRight; color: Theme.mutedForeground; font.family: Theme.fontFamily; font.pixelSize: 13 }
                            Item { width: 1; height: 4 }
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: 24
                                Repeater {
                                    model: [{ icon: "󰒮", action: "previous" }, { icon: root.mediaStatus === "Playing" ? "󰏤" : "󰐊", action: "play-pause" }, { icon: "󰒭", action: "next" }]
                                    delegate: Text {
                                        required property var modelData
                                        text: modelData.icon
                                        color: Theme.foreground
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 22
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Quickshell.execDetached(["playerctl", parent.modelData.action]); summaryRefresh.restart(); } }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 18
                        color: Theme.barSurfaceHover
                        border.width: 1
                        border.color: Theme.barBorder

                        Column {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12
                            Text { text: "󰍛  System"; color: Theme.volume; font.family: Theme.fontFamily; font.pixelSize: 14; font.weight: Theme.fontWeight }
                            Row { width: parent.width; Text { width: parent.width / 2; text: `CPU\n${root.cpuUsage}`; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 17 } Text { text: `Memory\n${root.memoryUsage}`; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 17 } }
                            Rectangle { width: parent.width; height: 1; color: Theme.barBorder }
                            Text { text: `󰁹  ${root.batteryLevel}  ${root.batteryState}`; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 15 }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 18
                        color: Theme.barSurfaceHover
                        border.width: 1
                        border.color: Theme.barBorder

                        Column {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12
                            Text { text: "󰕾  Sound"; color: Theme.microphone; font.family: Theme.fontFamily; font.pixelSize: 14; font.weight: Theme.fontWeight }
                            Text { text: root.sinkAudio ? `${Math.round(root.sinkAudio.volume * 100)}%` : "Unavailable"; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 28; font.weight: Theme.fontWeight }
                            Rectangle { width: parent.width; height: 6; radius: 3; color: Theme.barBorder; Rectangle { width: parent.width * Math.min(1, root.sinkAudio ? root.sinkAudio.volume : 0); height: parent.height; radius: parent.radius; color: Theme.volume } }
                            Row { spacing: 10; Text { text: root.sinkAudio && root.sinkAudio.muted ? "Unmute" : "Mute"; color: Theme.foreground; font.family: Theme.fontFamily; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (root.sinkAudio) root.sinkAudio.muted = !root.sinkAudio.muted } } Text { text: "Mixer"; color: Theme.foreground; font.family: Theme.fontFamily; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["pavucontrol"]) } } }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 18
                        color: Theme.barSurfaceHover
                        border.width: 1
                        border.color: Theme.barBorder

                        GridLayout {
                            anchors.centerIn: parent
                            columns: 2
                            columnSpacing: 22
                            rowSpacing: 18
                            Repeater {
                                model: [{ icon: "󰤨", label: "Network", action: "details" }, { icon: "󰃭", label: "Calendar", action: "details" }, { icon: "󰌾", label: "Lock", command: ["hyprlock"] }, { icon: "󰐥", label: "Power", command: ["systemctl", "poweroff"] }]
                                delegate: Column {
                                    required property var modelData
                                    spacing: 4
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: parent.modelData.icon; color: Theme.clock; font.family: Theme.fontFamily; font.pixelSize: 24 }
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: parent.modelData.label; color: Theme.foreground; font.family: Theme.fontFamily; font.pixelSize: 12 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (parent.modelData.action === "details") root.page = "details"; else Quickshell.execDetached(parent.modelData.command); } }
                                }
                            }
                        }
                    }
                }
            }

            Timer { id: summaryRefresh; interval: 250; onTriggered: root.refreshSummary() }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14
                visible: root.page === "details"

                Rectangle {
                    Layout.preferredWidth: 32
                    Layout.fillHeight: true
                    color: "transparent"

                    Text { anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter; text: "‹"; color: Theme.foreground; font.pixelSize: 28 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.page = "summary" }
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 270
                    radius: 19
                    color: Theme.barSurfaceHover
                    border.width: 1
                    border.color: Theme.barBorder

                    Column {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 8

                        Row {
                            width: parent.width
                            height: 40

                            Rectangle {
                                width: 32
                                height: 32
                                radius: 6
                                color: prevMouseArea.containsMouse ? Theme.buttonHover : "transparent"

                                MouseArea {
                                    id: prevMouseArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.shiftMonth(-1)
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "◀"
                                    font.pixelSize: 14
                                    color: Theme.foreground
                                }

                            }

                            Text {
                                width: parent.width - 64
                                height: parent.height
                                text: root.monthTitle()
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.family: Theme.fontFamily
                                font.pixelSize: 18
                                font.weight: Theme.fontWeight
                                color: Theme.foreground
                            }

                            Rectangle {
                                width: 32
                                height: 32
                                radius: 6
                                color: nextMouseArea.containsMouse ? Theme.buttonHover : "transparent"

                                MouseArea {
                                    id: nextMouseArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.shiftMonth(1)
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "▶"
                                    font.pixelSize: 14
                                    color: Theme.foreground
                                }

                            }

                        }

                        Grid {
                            width: parent.width
                            columns: 7
                            columnSpacing: 4
                            rowSpacing: 4

                            Repeater {
                                model: 7

                                delegate: Text {
                                    required property int modelData

                                    text: root.weekdayLabel(modelData)
                                    width: (parent.width - 24) / 7
                                    height: 20
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: Theme.fontWeight
                                    color: Theme.clock
                                }

                            }

                            Repeater {
                                model: 42

                                delegate: Rectangle {
                                    id: dayCell

                                    required property int modelData
                                    readonly property var cellData: root.monthCell(modelData)

                                    width: (parent.width - 24) / 7
                                    height: 35
                                    radius: 8
                                    color: cellMouse.containsMouse && cellData.day !== "" ? Theme.dayHover : (cellData.today ? Theme.todayFill : "transparent")
                                    border.width: cellData.today ? 1 : 0
                                    border.color: Theme.todayBorder

                                    MouseArea {
                                        id: cellMouse

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: dayCell.cellData.day !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: dayCell.cellData.day
                                        color: Theme.foreground
                                        opacity: dayCell.cellData.day === "" ? 0 : 1
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: dayCell.cellData.today ? Theme.fontWeight : Font.Normal
                                    }

                                }

                            }

                        }

                    }

                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 19
                    color: Theme.barSurfaceHover
                    border.width: 1
                    border.color: Theme.barBorder

                    Column {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        Row {
                            width: parent.width
                            spacing: 12

                            Text {
                                text: root.networkIcon()
                                font.pixelSize: 28
                                color: Theme.volume
                                font.family: "Symbols Nerd Font"
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Column {
                                spacing: 4
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    text: root.networkLabel()
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 16
                                    font.weight: Theme.fontWeight
                                    color: Theme.foreground
                                }

                                Text {
                                    text: root.networkName
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    color: Theme.clock
                                }

                            }

                        }

                        Column {
                            spacing: 4

                            Text {
                                text: root.networkType === "wifi" ? `${root.signalStrength}% signal` : (root.networkType === "ethernet" ? "Wired connection active" : "No active connection")
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                color: Theme.foreground
                            }

                            Text {
                                text: `↓ ${root.downloadRate}   ↑ ${root.uploadRate}`
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                color: Theme.clock
                            }

                        }

                        Text {
                            text: "Available Wi-Fi"
                            font.family: Theme.fontFamily
                            font.pixelSize: 15
                            font.weight: Theme.fontWeight
                            color: Theme.foreground
                        }

                        ColumnLayout {
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: root.wifiRows

                                delegate: Rectangle {
                                    required property var modelData

                                    Layout.fillWidth: true
                                    implicitHeight: 36
                                    radius: 10
                                    color: modelData.active ? Theme.panel : "transparent"
                                    border.width: 1
                                    border.color: Theme.border

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 8

                                        Text {
                                            text: modelData.active ? "●" : "○"
                                            color: modelData.active ? Theme.volume : Theme.mutedForeground
                                            font.pixelSize: 12
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.ssid
                                            elide: Text.ElideRight
                                            color: Theme.foreground
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 13
                                            font.weight: Theme.fontWeight
                                        }

                                        Text {
                                            text: `${modelData.signal}%`
                                            color: Theme.clock
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12
                                        }

                                    }

                                }

                            }

                        }

                    }

                }

            }

        }

    }

}
