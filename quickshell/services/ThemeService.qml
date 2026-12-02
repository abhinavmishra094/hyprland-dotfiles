// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   T H E M E   S E R V I C E                                              │
// │   active palette · persistence and adaptive colours                      │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "../theme"

// Owns which palette is active and keeps that choice across restarts.
QtObject {
    id: root

    readonly property string script: Quickshell.shellPath("scripts/theme_manager.py")

    property string activeId: "adaptive"
    property var dynamicColors: null

    // The adaptive entry has no static colours: they come from the wallpaper.
    readonly property var adaptiveTheme: ({
        id: "adaptive",
        name: "Adaptive (Wallpaper)",
        badge: "From Wallpaper",
        adaptive: true,
        colors: null
    })

    // Built from Palettes so a palette is described exactly once.
    readonly property var availableThemes: [root.adaptiveTheme].concat(Palettes.list)

    // The wallpaper colours once extracted, the current theme until then.
    readonly property var adaptiveSwatches: root.dynamicColors
        ? [root.dynamicColors.background, root.dynamicColors.surface,
           root.dynamicColors.accent, root.dynamicColors.text]
        : [Theme.background, Theme.surface, Theme.accent, Theme.text]

    // Restores the persisted choice on startup.
    readonly property Process stateProcess: Process {
        command: [root.script, "get-state"]
        running: true
        stdout: StdioCollector {
            // streamFinished, not textChanged: the collector fires per chunk
            // and JSON.parse on half a document throws.
            onStreamFinished: {
                const state = root.parseJson(text, "shell state")
                if (state && state.activeTheme)
                    root.setTheme(state.activeTheme, false)
            }
        }
    }

    readonly property Process extractProcess: Process {
        command: [root.script, "extract-colors"]
        onExited: {
            if (root.extractPending) {
                root.extractPending = false
                Qt.callLater(root.reloadAdaptiveColors)
            }
        }
        stdout: StdioCollector {
            onStreamFinished: {
                const colors = root.parseJson(text, "wallpaper colours")
                if (root.extractPending)
                    return
                if (!colors) {
                    if (root.activeId === "adaptive")
                        root.applyError = "Choose a wallpaper to generate an adaptive theme."
                    return
                }
                root.dynamicColors = colors
                if (root.activeId === "adaptive") {
                    Theme.apply(colors, root.adaptiveTheme.name)
                    root.pushTerminal(colors)
                }
            }
        }
    }

    property var pendingPalette: null
    property string pendingTheme: ""
    property string applyError: ""
    readonly property bool applying: terminalProcess.running || persistProcess.running

    readonly property Process persistProcess: Process {
        onExited: code => {
            if (code !== 0)
                root.applyError = "Could not save the selected theme."
            if (root.pendingTheme !== "")
                Qt.callLater(root.persistTheme)
        }
    }

    function persistTheme(): void {
        if (root.persistProcess.running || root.pendingTheme === "")
            return
        root.persistProcess.command = [root.script, "set-theme", root.pendingTheme]
        root.pendingTheme = ""
        root.persistProcess.running = true
    }

    readonly property Process terminalProcess: Process {
        onExited: code => {
            root.applyError = code === 0 ? "" : "Some applications could not be updated."
            if (root.pendingPalette)
                Qt.callLater(root.flushPalette)
        }
    }

    // ── FONT ────────────────────────────────────────────────────────────────
    //
    // The monospace family is pushed to kitty so the terminal follows the
    // setting.
    readonly property string terminalFont: SettingsService.fontMono

    onTerminalFontChanged: root.pushTerminalFont()

    function pushTerminalFont(): void {
        root.fontProcess.command = [root.script, "push-terminal-font",
                                    SettingsService.fontMono]
        root.fontProcess.running = true
    }

    readonly property Process fontProcess: Process {}

    // Also pushed at startup: if the setting never changes, the fragment
    // kitty.conf includes would never be written.
    Component.onCompleted: {
        root.pushTerminalFont()
        root.pushGreeting()
    }

    // ── GREETING ────────────────────────────────────────────────────────────
    //
    // Which scene `fa` shows. The palette push redraws all of them
    // (`greeting.py`); this only records the choice. `random` is resolved
    // by `fa`.
    readonly property var greetings: [
        { id: "lava", label: "Lava lamp" },
        { id: "critters", label: "Critters" },
        { id: "koi", label: "Koi" },
        { id: "invaders", label: "Invaders" },
        { id: "random", label: "Random" }
    ]

    readonly property string greetingScript: Quickshell.shellPath("scripts/greeting.py")
    readonly property string greeting: SettingsService.greeting

    onGreetingChanged: root.pushGreeting()

    // A running Process ignores being started again, so queue the latest
    // pick.
    property bool greetingPending: false

    function pushGreeting(): void {
        if (root.greetingProcess.running) {
            root.greetingPending = true
            return
        }
        root.greetingProcess.command = [root.greetingScript, "choose", SettingsService.greeting]
        root.greetingProcess.running = true
    }

    readonly property Process greetingProcess: Process {
        onExited: {
            if (root.greetingPending) {
                root.greetingPending = false
                root.pushGreeting()
            }
        }
    }

    // Written by `greeting.py` once every scene is redrawn. The settings
    // tiles reload on this rather than on the palette change, when the new
    // scenes are still being drawn.
    property string greetingStamp: ""

    readonly property FileView greetingStampView: FileView {
        path: `${SettingsService.stateDirectory}/greeting.stamp`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.greetingStamp = text().trim()
    }

    // The backend writes the colour fragment kitty.conf includes and repaints
    // open kitty windows.
    function pushTerminal(colors: var): void {
        if (!colors)
            return
        root.pendingPalette = colors
        root.flushPalette()
    }

    function flushPalette(): void {
        if (root.terminalProcess.running || !root.pendingPalette)
            return
        root.applyError = ""
        root.terminalProcess.command = [root.script, "push-terminal-palette",
                                        JSON.stringify(root.pendingPalette)]
        root.pendingPalette = null
        root.terminalProcess.running = true
    }

    function parseJson(text: string, what: string): var {
        if (!text || text.trim() === "")
            return null
        try {
            return JSON.parse(text)
        } catch (error) {
            console.warn(`Cannot parse ${what}:`, error)
            return null
        }
    }

    property bool extractPending: false

    function reloadAdaptiveColors(): void {
        if (root.extractProcess.running)
            root.extractPending = true
        else
            root.extractProcess.running = true
    }

    function setTheme(themeId: string, persist = true): void {
        if (!root.availableThemes.some(entry => entry.id === themeId))
            return
        root.activeId = themeId
        Theme.activeId = themeId

        if (themeId === "adaptive") {
            if (root.dynamicColors) {
                Theme.apply(root.dynamicColors, root.adaptiveTheme.name)
                root.pushTerminal(root.dynamicColors)
            } else {
                root.reloadAdaptiveColors()
            }
        } else {
            const palette = Palettes.byId(themeId)
            if (palette) {
                Theme.apply(palette.colors, palette.name)
                root.pushTerminal(palette.colors)
            } else {
                console.warn("Unknown palette:", themeId)
            }
        }

        if (persist) {
            root.pendingTheme = themeId
            root.persistTheme()
        }
    }
}
