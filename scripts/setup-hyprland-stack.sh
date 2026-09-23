#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_NAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(realpath -m "$SCRIPT_DIR/..")"
SOURCE_CONFIG_ROOT="${SOURCE_CONFIG_ROOT:-$REPO_ROOT}"
TARGET_CONFIG_ROOT="${TARGET_CONFIG_ROOT:-$HOME/.config}"
BACKUP_ROOT="${BACKUP_ROOT:-$HOME/.config-backups/hyprland-setup-$(date +%Y%m%d-%H%M%S)}"
STAGING_ROOT=""
AUR_BUILD_ROOT=""

OFFICIAL_PACKAGES=(
  awww
  adwaita-icon-theme
  base-devel
  bluez
  bluez-utils
  bitwarden
  blueman
  cava
  copyq
  curl
  dunst
  ffmpeg
  fastfetch
  flatpak
  gtk3
  gtk4
  gnome-keyring
  grim
  hyprcursor
  hypridle
  hyprland
  hyprland-qt-support
  hyprlock
  hyprlauncher
  hyprpwcenter
  hyprpicker
  imagemagick
  imv
  jq
  kate
  kitty
  krusader
  libnotify
  mako
  matugen
  networkmanager
  network-manager-applet
  noto-fonts-emoji
  nwg-look
  otf-font-awesome
  openrgb
  papirus-icon-theme
  pavucontrol
  pipewire-audio
  pipewire-pulse
  playerctl
  polkit-kde-agent
  python
  python-pillow
  qt5-wayland
  qt5ct
  qt6-wayland
  qt6ct
  quickshell
  rofi
  satty
  signal-desktop
  slurp
  swaync
  swaylock
  swayosd
  tesseract
  thunar
  ttf-cascadia-code-nerd
  ttf-jetbrains-mono-nerd
  upower
  wayland-protocols
  wayvnc
  wireplumber
  wl-clipboard
  wl-clip-persist
  wlsunset
  wofi
  xdg-desktop-portal
  xdg-desktop-portal-gtk
  xdg-desktop-portal-hyprland
  xdg-user-dirs
  xdg-utils
  xorg-xwayland
)

AUR_PACKAGES=(
  ferdium-bin
  grimblast-git
  sunshine
  waypaper
  wlogout
)

CONFIG_DIRS=(
  alacritty
  environment.d
  ghostty
  gtk-3.0
  gtk-4.0
  hypr
  dunst
  mako
  quickshell
  rofi
  sunshine
  swaylock
  swaync
  swayosd
  walker
  wofi
  kitty
  matugen
  qt5ct
  qt6ct
  nwg-look
  waypaper
  wayvnc
  wlogout
  xdg-desktop-portal
)

CONFIG_FILES=(
  mimeapps.list
  autostart/com.github.hluk.copyq.desktop
  autostart/ferdium.desktop
  autostart/OpenRGB.desktop
  kdeglobals
  systemd/user/hyprland-session.target
  systemd/user/quickshell.service
  systemd/user/sunshine.service
  wayvnc/config.example
)

log() {
  printf '[%s] %s\n' "$SCRIPT_NAME" "$*"
}

warn() {
  printf '[%s] warning: %s\n' "$SCRIPT_NAME" "$*" >&2
}

cleanup() {
  if [[ -n "$STAGING_ROOT" && -d "$STAGING_ROOT" ]]; then
    rm -rf "$STAGING_ROOT"
  fi
  if [[ -n "$AUR_BUILD_ROOT" && -d "$AUR_BUILD_ROOT" ]]; then
    rm -rf "$AUR_BUILD_ROOT"
  fi
}

trap cleanup EXIT

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    printf '[%s] error: missing required command: %s\n' "$SCRIPT_NAME" "$1" >&2
    exit 1
  }
}

detect_aur_helper() {
  local helper
  for helper in yay paru; do
    if command -v "$helper" >/dev/null 2>&1; then
      printf '%s\n' "$helper"
      return 0
    fi
  done
  return 1
}

stage_sources_if_needed() {
  local source_real target_real item source_path staged_parent

  source_real="$(realpath -m "$SOURCE_CONFIG_ROOT")"
  target_real="$(realpath -m "$TARGET_CONFIG_ROOT")"

  if [[ "$source_real" != "$target_real" ]]; then
    return 0
  fi

  STAGING_ROOT="$(mktemp -d)"
  log "Source and target are both $target_real, staging selected config into $STAGING_ROOT"

  for item in "${CONFIG_DIRS[@]}" "${CONFIG_FILES[@]}"; do
    source_path="$SOURCE_CONFIG_ROOT/$item"
    [[ -e "$source_path" ]] || continue
    staged_parent="$STAGING_ROOT/$(dirname "$item")"
    mkdir -p "$staged_parent"
    cp -a "$source_path" "$STAGING_ROOT/$item"
  done

  SOURCE_CONFIG_ROOT="$STAGING_ROOT"
}

backup_existing() {
  local target_path="$1"
  local rel_path="$2"
  local backup_path="$BACKUP_ROOT/$rel_path"

  [[ -e "$target_path" || -L "$target_path" ]] || return 0

  mkdir -p "$(dirname "$backup_path")"
  mv "$target_path" "$backup_path"
  log "Backed up $target_path -> $backup_path"
}

copy_dir() {
  local rel_path="$1"
  local source_path="$SOURCE_CONFIG_ROOT/$rel_path"
  local target_path="$TARGET_CONFIG_ROOT/$rel_path"

  [[ -d "$source_path" ]] || return 0
  backup_existing "$target_path" "$rel_path"
  mkdir -p "$(dirname "$target_path")"
  cp -a "$source_path" "$target_path"
  log "Installed directory $rel_path"
}

copy_file() {
  local rel_path="$1"
  local source_path="$SOURCE_CONFIG_ROOT/$rel_path"
  local target_path="$TARGET_CONFIG_ROOT/$rel_path"

  [[ -e "$source_path" ]] || return 0
  backup_existing "$target_path" "$rel_path"
  mkdir -p "$(dirname "$target_path")"
  cp -a "$source_path" "$target_path"
  log "Installed file $rel_path"
}

install_packages() {
  local aur_helper

  require_cmd pacman
  require_cmd sudo
  require_cmd git
  require_cmd makepkg

  log "Installing/updating official Arch packages"
  sudo pacman -Syu --needed "${OFFICIAL_PACKAGES[@]}"

  if ! aur_helper="$(detect_aur_helper)"; then
    log "No AUR helper found; bootstrapping yay from the official AUR Git repository"
    AUR_BUILD_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/hyprland-setup-yay.XXXXXXXX")"
    git clone --depth=1 https://aur.archlinux.org/yay.git "$AUR_BUILD_ROOT/yay"
    (cd "$AUR_BUILD_ROOT/yay" && makepkg -si)
    aur_helper="$(detect_aur_helper)" || {
      warn "yay was not installed; skipping AUR packages: ${AUR_PACKAGES[*]}"
      return 0
    }
  fi

  log "Installing AUR packages with $aur_helper; review each PKGBUILD prompt"
  "$aur_helper" -S --needed "${AUR_PACKAGES[@]}"
}

confirm() {
  local answer
  read -r -p "$1 [y/N] " answer || return 1
  [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]]
}

require_arch() {
  [[ -r /etc/os-release ]] || {
    printf '[%s] error: cannot identify the operating system\n' "$SCRIPT_NAME" >&2
    exit 1
  }
  # shellcheck disable=SC1091
  . /etc/os-release
  [[ "${ID:-}" == arch || " ${ID_LIKE:-} " == *" arch "* ]] || {
    printf '[%s] error: this installer supports Arch Linux and Arch-based systems only\n' "$SCRIPT_NAME" >&2
    exit 1
  }
  (( EUID != 0 )) || {
    printf '[%s] error: run as your regular user, not with sudo\n' "$SCRIPT_NAME" >&2
    exit 1
  }
}

setup_systemd_user() {
  log "Reloading user systemd units"
  systemctl --user daemon-reload

  log "Enabling Quickshell, keyring and idle services"
  systemctl --user enable gnome-keyring-daemon.socket hypridle.service quickshell.service >/dev/null
}

setup_system_services() {
  if ! confirm "Enable NetworkManager and Bluetooth at boot? Decline if you use other services for these."; then
    warn "Left system network and Bluetooth services unchanged"
    return 0
  fi

  log "Enabling NetworkManager and Bluetooth"
  sudo systemctl enable --now NetworkManager.service bluetooth.service
}

setup_flatpak_theming() {
  local script_path="$REPO_ROOT/scripts/apply-flatpak-theme-overrides.sh"

  [[ -x "$script_path" ]] || return 0
  command -v flatpak >/dev/null 2>&1 || return 0

  log "Applying Flatpak theme overrides"
  "$script_path" || warn "Failed to apply Flatpak theme overrides"
}

apply_initial_theme() {
  local wallpaper

  command -v matugen >/dev/null 2>&1 || return 0

  wallpaper="$HOME/Pictures/674256.png"
  if [[ -f "$wallpaper" ]]; then
    log "Generating initial matugen theme from $wallpaper"
    matugen image "$wallpaper" || warn "matugen failed to generate colors from $wallpaper"
  else
    warn "Wallpaper $wallpaper was not found, skipping initial matugen generation"
  fi
}

main() {
  local dir file

  require_arch
  require_cmd cp
  require_cmd mv
  require_cmd realpath
  require_cmd pacman

  if pacman -Si steam >/dev/null 2>&1; then
    OFFICIAL_PACKAGES+=(steam)
  else
    warn "Steam was skipped because the multilib repository is not enabled"
  fi

  log "Official packages: ${OFFICIAL_PACKAGES[*]}"
  log "AUR packages: ${AUR_PACKAGES[*]}"
  log "Existing selected configs will be moved to: $BACKUP_ROOT"
  confirm "Proceed with a full system update, package installation and config setup?" || {
    log "Cancelled; no changes made"
    exit 0
  }

  stage_sources_if_needed
  install_packages

  log "Copying Hyprland and theming config into $TARGET_CONFIG_ROOT"
  mkdir -p "$TARGET_CONFIG_ROOT"

  for dir in "${CONFIG_DIRS[@]}"; do
    copy_dir "$dir"
  done

  for file in "${CONFIG_FILES[@]}"; do
    copy_file "$file"
  done

  setup_systemd_user
  setup_system_services
  setup_flatpak_theming
  apply_initial_theme

  log "Setup complete"
  log "Backups were written to $BACKUP_ROOT"
  log "Log out and back into Hyprland to pick up the full session stack"
}

main "$@"
