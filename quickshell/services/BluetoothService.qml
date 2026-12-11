// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   B L U E T O O T H   S E R V I C E                                      │
// │   adapter state and what is connected to it                              │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

// The default adapter, flattened for the control centre.
//
// `enabled` on the adapter is writable, so the toggle is a property assignment
// and the state comes back over D-Bus. The one exception is an rfkill block,
// which is lifted with `rfkill` before powering on (see RFKILL below).
Singleton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool available: root.adapter !== null
    readonly property bool enabled: root.available && root.adapter.enabled

    // Everything BlueZ currently knows about, listed or not.
    readonly property var allDevices: {
        if (!root.available || !root.adapter.devices)
            return []
        return root.adapter.devices.values
    }

    readonly property var connectedDevices: root.allDevices.filter(device => device.connected)

    // A single device is named; several are counted.
    readonly property string summary: {
        if (!root.available)
            return "Unavailable"
        if (!root.enabled)
            return "Off"
        const connected = root.connectedDevices
        if (connected.length === 0)
            return "No devices"
        if (connected.length === 1)
            return connected[0].name
        return `${connected.length} devices`
    }

    readonly property string icon: {
        if (!root.available)
            return "󰂲"
        if (!root.enabled)
            return "󰂲"
        return root.connectedDevices.length > 0 ? "󰂱" : "󰂯"
    }

    // `name` is BlueZ's Alias, which falls back to the MAC address when the
    // device never advertised a name; `deviceName` is empty in that case.
    function isNamed(device: var): bool {
        return ((device.deviceName ?? "") + "").length > 0
    }

    // Named, paired, connected or pairing devices. Paired devices stay listed
    // whatever BlueZ has cached for their name.
    readonly property var devices: {
        const listed = root.allDevices.filter(device => root.isNamed(device)
            || device.paired || device.connected || device.pairing)
        const history = root.history
        const seen = device => history[device.address] ?? { last: 0, count: 0 }
        // The device used most recently (not counting what is connected now)
        // leads; the rest follow by how often they have been connected.
        let recent = ""
        let recentAt = 0
        for (const device of listed) {
            const at = seen(device).last
            if (!device.connected && at > recentAt) {
                recent = device.address
                recentAt = at
            }
        }
        // Connected first, then the last used, then by connection count, then
        // paired, then whatever else is in range.
        return listed.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            const ra = a.address === recent, rb = b.address === recent
            if (ra !== rb) return ra ? -1 : 1
            const ha = seen(a), hb = seen(b)
            if (ha.count !== hb.count) return hb.count - ha.count
            if (ha.last !== hb.last) return hb.last - ha.last
            if (a.paired !== b.paired) return a.paired ? -1 : 1
            return (a.name ?? "").localeCompare(b.name ?? "")
        })
    }

    // ── HISTORY ─────────────────────────────────────────────────────────────
    //
    // BlueZ keeps no record of when or how often a device was connected, so
    // the shell remembers it: { address: { last: ms, count: n } }. `last` is
    // refreshed on both connect and disconnect, so it means "last in use".
    property var history: ({})
    property bool historyLoaded: false
    property var previousConnected: []

    onConnectedDevicesChanged: root.recordConnections()

    function recordConnections(): void {
        if (!root.historyLoaded)
            return
        const now = Date.now()
        const startup = root.previousConnected === null
        const previous = root.previousConnected ?? []
        const current = root.connectedDevices.map(device => device.address)
        const next = Object.assign({}, root.history)
        let changed = false
        for (const address of current) {
            if (previous.includes(address))
                continue
            const entry = next[address] ?? { last: 0, count: 0 }
            // A device already connected when the shell starts is only counted
            // if it has never been seen; otherwise every restart would count.
            const fresh = !startup || !next[address]
            next[address] = { last: now, count: entry.count + (fresh ? 1 : 0) }
            changed = true
        }
        for (const address of previous) {
            if (current.includes(address) || !next[address])
                continue
            next[address] = { last: now, count: next[address].count }
            changed = true
        }
        root.previousConnected = current
        if (changed) {
            root.history = next
            root.historySaver.restart()
        }
    }

    readonly property Timer historySaver: Timer {
        interval: 500
        onTriggered: root.historyFile.setText(JSON.stringify(root.history, null, 2) + "\n")
    }

    readonly property FileView historyFile: FileView {
        path: `${SettingsService.stateDirectory}/bluetooth-history.json`

        onLoaded: {
            try {
                const parsed = JSON.parse(text())
                const clean = {}
                for (const address in parsed) {
                    const entry = parsed[address]
                    if (entry && typeof entry === "object")
                        clean[address] = { last: Number(entry.last) || 0, count: Number(entry.count) || 0 }
                }
                root.history = clean
            } catch (error) {
                console.warn("Cannot read the Bluetooth history:", error)
            }
            root.startHistory()
        }
        onLoadFailed: error => root.startHistory()
    }

    function startHistory(): void {
        if (root.historyLoaded)
            return
        root.historyLoaded = true
        // null marks "startup": devices already connected are not new events.
        root.previousConnected = null
        root.recordConnections()
    }

    // Everything else, shown in a collapsed second list.
    readonly property var unnamedDevices: {
        const rest = root.allDevices.filter(device => !(root.isNamed(device)
            || device.paired || device.connected || device.pairing))
        return rest.sort((a, b) => (a.address ?? "").localeCompare(b.address ?? ""))
    }

    readonly property int unnamedCount: root.unnamedDevices.length

    readonly property bool discovering: root.available && root.adapter.discovering

    function deviceIcon(device: var): string {
        switch (device.icon) {
        case "audio-headset":
        case "audio-headphones": return "󰋋"
        case "audio-card": return "󰓃"
        case "input-mouse": return "󰍽"
        case "input-keyboard": return "󰌌"
        case "phone": return "󰄜"
        case "computer": return "󰟀"
        default: return "󰂯"
        }
    }

    // `connected` is writable on the device.
    function connectDevice(device: var): void {
        if (device)
            device.connected = !device.connected
    }

    function setDiscovering(on: bool): void {
        if (root.available)
            root.adapter.discovering = on
    }

    function toggle(): void {
        if (root.available)
            root.setEnabled(!root.adapter.enabled)
    }

    // ── RFKILL ──────────────────────────────────────────────────────────────
    //
    // Quickshell refuses to power an adapter that rfkill has soft-blocked
    // (left over from airplane mode, a previous session or the firmware), so
    // turning it on first lifts the block, then powers the adapter once BlueZ
    // reports it unblocked.
    readonly property bool blocked: root.available
        && root.adapter.state === BluetoothAdapterState.Blocked
    property bool powerOnPending: false

    function setEnabled(on: bool): void {
        if (!root.available)
            return
        if (!on) {
            root.powerOnPending = false
            root.adapter.enabled = false
            return
        }
        if (root.blocked) {
            root.powerOnPending = true
            root.unblocker.running = true
            return
        }
        root.adapter.enabled = true
    }

    onBlockedChanged: {
        if (!root.blocked && root.powerOnPending) {
            root.powerOnPending = false
            root.adapter.enabled = true
        }
    }

    readonly property Process unblocker: Process {
        command: ["rfkill", "unblock", "bluetooth"]
        onExited: (code, status) => {
            if (code !== 0) {
                console.warn("rfkill unblock bluetooth failed with code", code)
                root.powerOnPending = false
            } else if (!root.blocked && root.powerOnPending) {
                root.powerOnPending = false
                root.adapter.enabled = true
            }
        }
    }
}
