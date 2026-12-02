hl.on("hyprland.start", function()
  hl.exec_cmd("rm -f ~/.config/hypr/hyprland.conf")
  -- Chained so session services never start before the environment (notably
  -- HYPRLAND_INSTANCE_SIGNATURE) is imported. exec_cmd does not wait.
  hl.exec_cmd("dbus-update-activation-environment --systemd --all;"
    .. " systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP HYPRLAND_INSTANCE_SIGNATURE SSH_AUTH_SOCK;"
    .. " systemctl --user start gnome-keyring-daemon.service;"
    .. " systemctl --user start hyprland-session.target")
  hl.exec_cmd("~/.config/hypr/xdg-portal-hyprland")
  hl.exec_cmd("wlsunset -S 9:00 -s 19:30")
  hl.exec_cmd("systemctl --user start awww-wallpaper.service")
  -- The wallpaper is restored by Quickshell (WallpaperService), which also
  -- keeps the theme in step; waypaper --restore would paint over it.
  hl.exec_cmd("hyprlock")
  hl.exec_cmd("wayvnc 0.0.0.0 5900")
  hl.exec_cmd("steam -silent")
  hl.exec_cmd("openrgb -c 000000")
  hl.exec_cmd("signal-desktop --start-in-tray")
  hl.exec_cmd("~/.local/bin/start-proton-pass-tray")
end)
