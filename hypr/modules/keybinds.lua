local function sh(cmd)
    return hl.dsp.exec_cmd(cmd)
end

local function dispatch(command)
    return sh("hyprctl dispatch " .. command)
end

local function bind(keys, dispatcher, opts)
    hl.bind(keys, dispatcher, opts)
end

bind("SUPER + B", sh("firefox"), { description = "Applications · Open Firefox" })
bind("SUPER + N", sh("vivaldi"), { description = "Applications · Open Vivaldi" })
bind("SUPER + SHIFT + N", sh("flatpak run net.imput.helium"), { description = "Applications · Open Helium" })
bind("SUPER + SHIFT + B", sh("flatpak run com.brave.Browser"), { description = "Applications · Open Brave" })

bind("SUPER + Z", sh("/home/abhinav/.local/bin/zed"), { description = "Applications · Open Zed" })
bind("SUPER + C", sh("google-chrome-stable"), { description = "Applications · Open Chrome" })
bind("SUPER + V", sh("code"), { description = "Applications · Open Visual Studio Code" })
bind("SUPER + L", sh("wlogout"), { description = "Session · Session menu" })
bind("SUPER + P", sh("/usr/bin/postman"), { description = "Applications · Open Postman" })
bind("SUPER + H", sh("ghb"), { description = "Applications · Open HandBrake" })
bind("SUPER + T", sh("kate"), { description = "Applications · Open Kate" })
bind("SUPER + ALT + T", sh("t3code"), { description = "Applications · Open T3 Code" })
bind("SUPER + M", sh("flatpak run io.missioncenter.MissionCenter"), { description = "Applications · Open Mission Center" })
bind("SUPER + K", sh("~/.config/hypr/keybind"), { description = "Utilities · Show key bindings" })
bind("SUPER + F12", sh("pactl set-sink-volume @DEFAULT_AUDIO_SINK@ +5%"), { description = "Media · Raise volume" })
bind("SUPER + F11", sh("pactl set-sink-volume @DEFAULT_AUDIO_SINK@ -5%"), { description = "Media · Lower volume" })
bind("ALT + H", sh("~/.config/hypr/toggle-scale.sh"), { description = "Utilities · Toggle display scale" })
bind("SUPER + SPACE", hl.dsp.global("quickshell:launcher"), { description = "Shell · Open the launcher" })
-- bind("F9", sh("/home/abhinav/.local/bin/parakeet-ptt toggle"), {
--     description = "Parakeet toggle recording",
-- })
bind("F10", sh("/home/abhinav/.local/bin/qwen-ptt toggle"), {
    description = "Qwen toggle recording",
})
-- bind("F12", sh("env QWEN_PTT_ID=qwen17 QWEN_MODEL_NAME=Qwen/Qwen3-ASR-1.7B QWEN_API_URL=http://127.0.0.1:5094/v1/audio/transcriptions /home/abhinav/.local/bin/qwen-ptt toggle"), {
--     description = "Qwen 1.7B toggle recording",
-- })
bind("SUPER + I", sh("hyprsettings"), { description = "Utilities · Open Hyprland settings" })
bind("SUPER + U", sh("~/.config/hypr/scripts/hyprpwcenter-launch.sh"), { description = "Utilities · Open audio controls" })

bind("SUPER + SHIFT + T", hl.dsp.global("quickshell:palette"), { description = "Shell · Choose theme" })
bind("SUPER + SHIFT + W", hl.dsp.global("quickshell:appearance"), { description = "Shell · Choose wallpaper" })

local screenshot_area = "~/.config/hypr/scripts/screenshot-area.sh"
bind("SUPER + SHIFT + S", sh(screenshot_area), { description = "Utilities · Capture a region" })
bind("Print", sh("grimblast --notify --cursor copysave output"), { description = "Utilities · Capture the output" })
bind("ALT + Print", sh("grimblast --notify --cursor copysave screen"), { description = "Utilities · Capture all screens" })

bind("SUPER + SHIFT + X", sh("hyprpicker -a -n"), { description = "Utilities · Pick a colour" })
bind("CTRL + ALT + L", sh("hyprlock"), { description = "Session · Lock the screen" })
bind("SUPER + Return", sh("kitty"), { description = "Applications · Open terminal" })
bind("SUPER + X", sh("kitty"), { description = "Applications · Open alternate terminal" })
bind("SUPER + E", sh("krusader"), { description = "Applications · Open file manager" })
bind("SUPER + d", sh("kate ~/.config/hypr/hyprland.lua"), { description = "Utilities · Edit Hyprland configuration" })
bind("SUPER + R", sh("wofi --show drun"), { description = "Applications · Open Wofi" })
bind("ALT + R", sh("hyprlauncher"), { description = "Applications · Open Hyprlauncher" })
bind("SUPER + period",
    sh('killall rofi || rofi -show emoji -emoji-format "{emoji}" -modi emoji -theme ~/.config/rofi/global/emoji'), { description = "Utilities · Choose emoji" })
bind("SUPER + escape", sh("wlogout --protocol layer-shell -b 5 -T 400 -B 400"), { description = "Session · Open the alternate session menu" })

bind("SUPER + Q", hl.dsp.window.close(), { description = "Windows · Close window" })
bind("SUPER + SHIFT + Q", hl.dsp.exit(), { description = "Session · Exit Hyprland" })
bind("SUPER + F", hl.dsp.window.fullscreen(), { description = "Windows · Toggle fullscreen" })
bind("SUPER + P", hl.dsp.window.pseudo(), { description = "Windows · Toggle pseudo tiling" })
bind("SUPER + S", hl.dsp.layout("togglesplit"), { description = "Windows · Toggle split orientation" })

bind("SUPER + SHIFT + D", sh("~/.config/hypr/scripts/set-layout.sh dwindle"), { description = "Windows · Use dwindle layout" })
bind("SUPER + SHIFT + M", sh("~/.config/hypr/scripts/set-layout.sh master"), { description = "Windows · Use master layout" })
bind("SUPER + SHIFT + C", sh("~/.config/hypr/scripts/set-layout.sh scrolling"), { description = "Windows · Use scrolling layout" })
bind("SUPER + CTRL + S", sh("~/.config/hypr/scripts/toggle-dwindle-split.sh"), { description = "Windows · Toggle dwindle split" })

bind("ALT + bracketleft", hl.dsp.layout("prev"), { description = "Windows · Previous layout position" })
bind("ALT + bracketright", hl.dsp.layout("next"), { description = "Windows · Next layout position" })
bind("ALT + SHIFT + f", hl.dsp.layout("focusincol"), { description = "Windows · Focus window in column" })
bind("ALT + SHIFT + right", hl.dsp.layout("movecoltoendright"), { description = "Windows · Move column to right edge" })
bind("ALT + SHIFT + left", hl.dsp.layout("movecoltoendleft"), { description = "Windows · Move column to left edge" })
bind("ALT + SHIFT + up", hl.dsp.layout("movecoltoendtop"), { description = "Windows · Move column to top edge" })
bind("ALT + SHIFT + down", hl.dsp.layout("movecoltoendbottom"), { description = "Windows · Move column to bottom edge" })

bind("ALT + space", hl.dsp.layout("swapwithmaster"), { description = "Windows · Swap with master" })
bind("ALT + m", hl.dsp.layout("focusmaster"), { description = "Windows · Focus master" })
bind("ALT + j", hl.dsp.window.cycle_next(), { description = "Windows · Cycle to next window" })
bind("ALT + k", hl.dsp.window.cycle_next("prev"), { description = "Windows · Cycle to previous window" })
bind("ALT + comma", hl.dsp.layout("addmaster"), { description = "Windows · Add master" })
bind("ALT + period", hl.dsp.layout("removemaster"), { description = "Windows · Remove master" })

bind("ALT + Tab", hl.dsp.window.cycle_next(), { description = "Windows · Next window" })
bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next("prev"), { description = "Windows · Previous window" })

bind("SUPER + left", hl.dsp.focus({ direction = "left" }), { description = "Windows · Focus left" })
bind("SUPER + right", hl.dsp.focus({ direction = "right" }), { description = "Windows · Focus right" })
bind("SUPER + up", hl.dsp.focus({ direction = "up" }), { description = "Windows · Focus up" })
bind("SUPER + down", hl.dsp.focus({ direction = "down" }), { description = "Windows · Focus down" })

bind("SUPER + SHIFT + left", hl.dsp.window.move({ workspace = "e-1" }), { description = "Workspaces · Move window to previous workspace" })
bind("SUPER + SHIFT + right", hl.dsp.window.move({ workspace = "e+1" }), { description = "Workspaces · Move window to next workspace" })
bind("ALT + up", sh("~/.config/hypr/scripts/move-window-guarded.sh up"), { description = "Windows · Move window up" })
bind("ALT + down", sh("~/.config/hypr/scripts/move-window-guarded.sh down"), { description = "Windows · Move window down" })
bind("ALT + left", sh("~/.config/hypr/scripts/move-window-guarded.sh left"), { description = "Windows · Move window left" })
bind("ALT + right", sh("~/.config/hypr/scripts/move-window-guarded.sh right"), { description = "Windows · Move window right" })
bind("SUPER + CTRL + left", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { description = "Windows · Shrink width" })
bind("SUPER + CTRL + right", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), { description = "Windows · Grow width" })
bind("SUPER + CTRL + up", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { description = "Windows · Shrink height" })
bind("SUPER + CTRL + down", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { description = "Windows · Grow height" })

bind("SUPER + g", hl.dsp.group.toggle(), { description = "Windows · Toggle group" })
bind("SUPER + tab", hl.dsp.group.next(), { description = "Windows · Next window in group" })

bind("SUPER + grave", hl.dsp.workspace.toggle_special(), { description = "Workspaces · Toggle special workspace" })
bind("SUPER + SHIFT + grave", hl.dsp.window.move({ workspace = "special" }), { description = "Workspaces · Move window to special workspace" })

for i = 1, 10 do
    local key = i % 10
    bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }), { description = "Workspaces · Focus workspace " .. i })
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), { description = "Workspaces · Move window to workspace " .. i })
end

bind("SUPER + ALT + up", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces · Next workspace up" })
bind("SUPER + ALT + down", hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces · Previous workspace down" })
bind("SUPER + ALT + right", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces · Next workspace right" })
bind("SUPER + ALT + left", hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces · Previous workspace left" })

bind("SUPER + mouse:272", hl.dsp.window.drag(), { description = "Windows · Drag window", mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), { description = "Windows · Resize window", mouse = true })
bind("CTRL + ALT + right", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces · Next workspace" })
bind("CTRL + ALT + left", hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces · Previous workspace" })
bind("SUPER + ALT + M", sh(".local/bin/minimizew"), { description = "Windows · Minimize window" })
