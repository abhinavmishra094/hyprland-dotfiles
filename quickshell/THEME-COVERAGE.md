# Appearance and app theme coverage

Open the island’s wallpaper or palette panel. The wallpaper strip offers 10 or 20 entries and puts the current wallpaper first if it is in the scanned folder. **Browse wallpapers** opens the full searchable grid. **Browse themes** opens the palette grid. Select a tile and click **Apply**, or double-click the tile. You can also open either view with `qs ipc call wallpaper browse` or `qs ipc call wallpaper themes`.

**Adaptive (Wallpaper)** generates colors from the current wallpaper. A fixed theme stays selected when you change wallpapers, so app colors follow the wallpaper only with Adaptive. From a terminal: `qs ipc call theme set <id>`, `qs ipc call theme list`, `qs ipc call wallpaper set <path>`.

## What updates live

Tested on December 2, 2026 by switching themes with apps open:

- **Live, no restart:** the shell, Hyprland borders, GTK3 apps (Thunar, nm-connection-editor, Blueman and others), Qt apps through qt6ct and qt5ct (qBittorrent, OpenRGB, VLC and others), KDE apps through kdeglobals, Kitty, Ghostty (SIGUSR2), Alacritty, cava, Zed, and the light/dark preference for Electron and browser apps.
- **On next launch:** GTK4/libadwaita apps (Nautilus, ProtonPlus, Flatseal), mpv, OBS, Vivaldi custom CSS, VS Codium settings. libadwaita reads `~/.config/gtk-4.0/gtk.css` only at startup.

GTK3 colors live in the generated themes `~/.local/share/themes/Impasto-A` and `Impasto-B`. Each push writes the idle one and switches `gtk-theme` to it, which makes running GTK3 apps reload. `~/.config/gtk-3.0/gtk.css` stays a stub, because a user stylesheet loaded at startup would pin an app to its old colors.

## Top 30 from Quickshell launch history

Snapshot from `~/.local/state/quickshell/launcher-history.json` on December 1, 2026. The order uses the launcher’s 30-day decay on recorded launches. Apps opened through external shortcuts, autostart, or other launchers can be underrepresented. The two Insta360 entries are separate launch actions.

| Rank | App | Theme coverage |
| ---: | --- | --- |
| 1 | Insta360 Studio (Bottles) | App-controlled Wine UI |
| 2 | ProtonPlus | GTK 4 colors where the sandbox uses the generated GTK stylesheet |
| 3 | Network Connections | GTK 3 palette |
| 4 | Ghostty | Generated Matugen palette |
| 5 | OBS Studio | Generated Impasto style for Yami. Select it once in Appearance and restart OBS after palette changes |
| 6 | Epic Games Launcher (x86_64) | App-controlled UI |
| 7 | mpv | Generated on-screen display text, outline, and selection colors |
| 8 | Libation | App-controlled Avalonia theme |
| 9 | Thunar | GTK 3 palette |
| 10 | Shelly | App-controlled theme, palette integration unverified |
| 11 | Blueman Manager | GTK 3 palette |
| 12 | Ladybird | Qt palette where the desktop integration is loaded |
| 13 | Steam | App-controlled client UI |
| 14 | qBittorrent | Qt palette in system theme mode |
| 15 | Epic Games Launcher | App-controlled UI |
| 16 | Postman | Desktop light/dark preference if the app follows system appearance |
| 17 | OpenRGB | Qt palette in system theme mode |
| 18 | OpenLogi | Palette integration unverified |
| 19 | CPU-X | GTK palette in the graphical app |
| 20 | Brave | Desktop light/dark preference in system mode |
| 21 | Ferdium | Desktop light/dark preference in system mode. Embedded services own their appearance |
| 22 | Kitty | Generated palette and live repaint through Kitty’s socket |
| 23 | Zed | Generated colors in the Matugen theme. Select that theme in Zed |
| 24 | Vivaldi | Generated browser chrome CSS. Enable custom UI modifications and point them at `~/.config/vivaldi/custom-css` |
| 25 | VLC | Qt palette in its native Qt interface |
| 26 | LibreOffice Writer | GTK palette with the GTK backend and system appearance selected |
| 27 | Solaar | GTK 3 palette |
| 28 | Flatseal | GTK 4 colors where the sandbox uses the generated GTK stylesheet |
| 29 | Nautilus | GTK 4 colors and desktop light/dark preference |
| 30 | Insta360 Open Footage | Opens the same Insta360 Studio UI as rank 1 |

The GTK and Qt entries describe the desktop integration available to those apps. Custom in-app themes, sandbox packaging, and toolkit versions can affect which colors an app uses.
