# Hyprland Dotfiles

A comprehensive Hyprland configuration featuring a modular setup with multiple application launchers, a customizable status bar, notification daemon, and various theming options.

## 📸 Preview

![Hyprland Setup](https://via.placeholder.com/800x450.png?text=Add+Your+Screenshot+Here)

## 🚀 Components

### Core
- **Hyprland** - Dynamic tiling Wayland compositor
- **Hyprpaper** - Wallpaper utility
- **Hyprlock** - Screen locker
- **Hypridle** - Idle management daemon

### Application Launchers
- **Rofi** - Highly configurable application launcher with multiple themes:
  - Android-style launchers
  - Applets (volume, brightness, battery, network, etc.)
  - Spotlight-style search
  - Power menus
  - Custom themes (Arc, Nord, Catppuccin, Material, Gruvbox)
- **Wofi** - Wayland-native application launcher

### Status Bar
- **Quickshell** - Custom QML status bar with:
  - Hyprland workspaces
  - Window title
  - StatusNotifier system tray for application icons; network and Bluetooth
    controls are provided by the bar's own capsules to avoid duplicate applets
  - Clock with calendar
  - PulseAudio (volume control)
  - Microphone control
  - Weather script

### Notifications
- **Dunst** - Lightweight notification daemon

### Terminal
- **Kitty** - GPU-based terminal emulator with Nord theme

## 📁 Structure

```
.
├── hypr/
│   ├── hyprland.conf      # Main configuration
│   ├── env.conf           # Environment variables
│   ├── exec.conf          # Autostart applications
│   ├── keybinds.conf      # Key bindings
│   ├── monitor.conf       # Monitor configuration
│   ├── windowrules.conf   # Window rules
│   ├── animations.conf    # Animation settings
│   ├── decoration.conf    # Window decorations
│   └── ...                # Additional modular configs
├── quickshell/
│   ├── shell.qml          # Quickshell entry point
│   ├── components/        # Shared QML components
│   ├── modules/bar/       # Bar modules and dashboard
│   └── theme/             # Static and generated theme values
├── rofi/
│   ├── config.rasi        # Main Rofi config
│   ├── themes/            # Theme collection
│   ├── applets/           # Various applets
│   ├── bin/               # Launcher scripts
│   └── scripts/           # Utility scripts
├── wofi/
│   ├── config             # Wofi configuration
│   └── style.css          # Wofi styling
├── dunst/
│   └── dunstrc            # Dunst configuration
└── kitty/
    ├── kitty.conf         # Kitty terminal config
    └── nord.conf          # Nord color scheme
```

## ⚙️ Installation

On Arch Linux (or an Arch-based distribution), clone this repository and run
the installer as your regular user:

```bash
git clone https://github.com/abhinavmishra094/hyprland-dotfiles.git
cd hyprland-dotfiles
./scripts/setup-hyprland-stack.sh
```

The script lists its official and AUR package sets and asks before proceeding. It updates the
system with `pacman -Syu`, installs the Hyprland/Quickshell stack and its audio,
network, portal, capture, font and theme dependencies, then installs AUR
packages. If neither `yay` nor `paru` is available, it bootstraps `yay` from
the official AUR Git repository. AUR build prompts remain interactive; review
build files before accepting them.

Existing files selected by the installer are moved into a timestamped backup
under `~/.config-backups/`. NetworkManager and Bluetooth are enabled only after
a separate prompt (decline if another service manages either one). The script
does not install a display manager or change your boot target; start Hyprland
from your existing login manager or a TTY after installation. Reboot or log
out and back in to activate the session services. GPU drivers remain
hardware-specific and are not changed by the installer.

## ⌨️ Key Bindings

Default modifier key: `SUPER` (Windows/Super key)

### Window Management
- `SUPER + Q` - Close window
- `SUPER + M` - Exit Hyprland
- `SUPER + V` - Toggle floating
- `SUPER + R` - Toggle split orientation
- `SUPER + P` - Toggle pseudo-tiling

### Navigation
- `SUPER + H/J/K/L` - Move focus
- `SUPER + SHIFT + H/J/K/L` - Move window
- `SUPER + 1-9` - Switch to workspace
- `SUPER + SHIFT + 1-9` - Move window to workspace

### Launchers
- `SUPER + Space` - Application launcher (Rofi)
- `SUPER + Return` - Terminal (Kitty)
- `SUPER + E` - File manager
- `SUPER + B` - Browser

### System
- `SUPER + L` - Lock screen (Hyprlock)
- `SUPER + SHIFT + E` - Power menu
- `Print` - Screenshot
- `SUPER + SHIFT + S` - Screenshot region

### Media Controls
- `XF86AudioRaiseVolume` - Volume up
- `XF86AudioLowerVolume` - Volume down
- `XF86AudioMute` - Mute
- `XF86AudioPlay` - Play/Pause
- `XF86AudioNext` - Next track
- `XF86AudioPrev` - Previous track

## 🎨 Theming

### Rofi Themes
Multiple theme options available in `rofi/themes/` and `rofi/applets/styles/`:
- **Nord** - Arctic-inspired color palette
- **Catppuccin** - Soothing pastel theme
- **Gruvbox** - Retro groove color scheme
- **Material** - Material design colors
- **Arc** - Arc GTK theme colors

To switch themes, modify the `@import` line in `rofi/config.rasi`.

### Quickshell Styling
Edit `quickshell/theme/Theme.qml` to customize the status bar appearance.

### Bar Workspaces
Open **Settings → Bar → Workspaces** to change the number of workspace
indicators, the maximum workspace count, and **Workspace icon size**. The icon
size scales both inactive dots and the active workspace pill together.

### Sunshine
Sunshine's shared configuration is stored in `sunshine/apps.json` and
`sunshine/sunshine.conf`; the supplied user service starts it with the Hyprland
session. Local `sunshine.log.*` files and `portal_token` are runtime data and
are intentionally not committed.

## 🔧 Customization

### Monitor Configuration
Edit `hypr/monitor.conf`:
```conf
monitor = DP-1, 1920x1080@144, 0x0, 1
monitor = HDMI-A-1, 1920x1080@60, 1920x0, 1
```

### Autostart Applications
Edit `hypr/exec.conf` to add/remove startup applications.

### Window Rules
Edit `hypr/windowrules.conf` for application-specific settings:
```conf
windowrule = float, ^(pavucontrol)$
windowrule = size 800 600, ^(pavucontrol)$
windowrule = workspace 2, ^(firefox)$
```

## 📦 Dependencies

### Required
- `hyprland` - Window manager
- `quickshell` - Status bar and dashboard
- `kitty` - Terminal emulator
- `dunst` - Notifications
- `rofi-wayland` or `wofi` - Application launcher

### Optional
- `hyprpaper` / `swww` - Wallpaper
- `hyprlock` - Screen locker
- `hypridle` - Idle daemon
- `wl-clipboard` - Clipboard manager
- `wlsunset` - Blue light filter
- `waypaper` - Wallpaper GUI
- `polkit-kde-agent` - Authentication agent
- `gnome-keyring` - Keyring daemon
- `copyq` - Clipboard manager

## 🤝 Contributing

Feel free to fork this repository and submit pull requests for improvements.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Hyprland](https://hyprland.org/) - The amazing Wayland compositor
- [Rofi](https://github.com/davatorium/rofi) - Application launcher
- [Quickshell](https://quickshell.org/) - QML desktop shell toolkit
- [Catppuccin](https://catppuccin.com/) - Color schemes
- [Nord](https://www.nordtheme.com/) - Arctic color palette

---

**Note**: This is a personal configuration. You may need to adjust paths and settings to match your system setup.
