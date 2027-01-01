#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="/tmp/fragsos-profile"
WORKDIR="./work"
OUTDIR="./out"
rm -rf "$PROFILE" "$WORKDIR"
mkdir -p "$OUTDIR"

if [ ! -d /usr/share/archiso/configs/releng ]; then
  echo "Arch ISO tools are missing. Install archiso, then run this script as root." >&2
  exit 1
fi

cp -a /usr/share/archiso/configs/releng/. "$PROFILE/"
rm -f "$PROFILE/airootfs/etc/os-release"
cp -a "$SCRIPT_DIR/airootfs/." "$PROFILE/airootfs/"
cp -f "$SCRIPT_DIR/pacman.conf" "$PROFILE/pacman.conf"
{
  cat "$PROFILE/packages.x86_64"
  cat "$SCRIPT_DIR/packages.x86_64"
} | grep -Ev '^(#|$)' | sort -u > "$PROFILE/packages.x86_64.tmp"
mv "$PROFILE/packages.x86_64.tmp" "$PROFILE/packages.x86_64"
sed -i 's/^iso_name=.*/iso_name="fragsos"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_label=.*/iso_label="FRAGSOS_$(date +%Y%m)"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_publisher=.*/iso_publisher="FragsOS"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_application=.*/iso_application="FragsOS Live\\/Install Media"/' "$PROFILE/profiledef.sh"

# Keep boots from waiting on clock synchronization or watchdog stalls.
find "$PROFILE" -type f \( -name '*.cfg' -o -name '*.conf' -o -name 'grub.cfg' \) -exec sed -i \
  -e 's/archisolabel=%ARCHISO_LABEL%/archisolabel=%ARCHISO_LABEL% nowatchdog systemd.mask=systemd-time-wait-sync.service/' \
  -e 's/archisolabel=$label/archisolabel=$label nowatchdog systemd.mask=systemd-time-wait-sync.service/' {} +

cat > "$PROFILE/customize_airootfs.sh" <<'EOF'
#!/usr/bin/env bash
set -e
systemctl mask systemd-time-wait-sync.service
EOF
chmod 0755 "$PROFILE/customize_airootfs.sh"

if [ "$(id -u)" -eq 0 ]; then
  mkarchiso -v -w "$WORKDIR" -o "$OUTDIR" "$PROFILE"
else
  sudo mkarchiso -v -w "$WORKDIR" -o "$OUTDIR" "$PROFILE"
fi
echo "ISO written to $OUTDIR"
