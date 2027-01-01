#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_DIR="$SCRIPT_DIR/fragsos-archiso"
TARGET_USER="${SUDO_USER:-$USER}"
TARGET_HOME="$(eval echo "~$TARGET_USER")"
if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo: sudo ./install-fragsos.sh"; exit 1; fi
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' >> /etc/pacman.conf; fi
grep -Ev '^(#|$)' "$PROFILE_DIR/packages.x86_64" | pacman -S --needed --noconfirm -
mkdir -p "$TARGET_HOME/.config/labwc" "$TARGET_HOME/.config/waybar" "$TARGET_HOME/.config/fragsos"
cp -f "$PROFILE_DIR/airootfs/etc/xdg/labwc/"* "$TARGET_HOME/.config/labwc/"
cp -f "$PROFILE_DIR/airootfs/etc/xdg/waybar/"* "$TARGET_HOME/.config/waybar/"
cp -f "$PROFILE_DIR/airootfs/etc/xdg/fragsos/"* "$TARGET_HOME/.config/fragsos/"
cp -f "$PROFILE_DIR/airootfs/root/.zprofile" "$TARGET_HOME/.zprofile"
cp -f "$PROFILE_DIR/airootfs/root/.xinitrc" "$TARGET_HOME/.xinitrc"
chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.config/labwc" "$TARGET_HOME/.config/waybar" "$TARGET_HOME/.config/fragsos"
chown "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.zprofile" "$TARGET_HOME/.xinitrc"
chmod 0755 "$TARGET_HOME/.xinitrc"
if [ -d "$PROFILE_DIR/airootfs/usr/share/pixmaps" ]; then mkdir -p /usr/share/pixmaps && cp -f "$PROFILE_DIR/airootfs/usr/share/pixmaps/"* /usr/share/pixmaps/; fi
cp -f "$PROFILE_DIR/airootfs/etc/hostname" /etc/hostname
rm -f /etc/os-release && cp -f "$PROFILE_DIR/airootfs/etc/os-release" /etc/os-release
cp -f "$PROFILE_DIR/airootfs/etc/issue" /etc/issue
cp -f "$PROFILE_DIR/airootfs/etc/vconsole.conf" /etc/vconsole.conf
cp -f "$PROFILE_DIR/airootfs/etc/locale.conf" /etc/locale.conf
sed -i 's/^#en_US\.UTF-8/en_US.UTF-8/' /etc/locale.gen || true
locale-gen || true
ln -sf /usr/share/zoneinfo/America/Chicago /etc/localtime
systemctl enable --now NetworkManager || true
systemctl enable --now power-profiles-daemon || true
echo "Done! Log in as $TARGET_USER and run labwc to start FragsOS."
