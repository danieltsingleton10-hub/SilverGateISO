#!/bin/bash
# Builds the Glasswater OS live/installer ISO. Run as root on Debian 13 (trixie).
set -euo pipefail
apt-get update
apt-get install -y live-build wget ca-certificates
mkdir -p work && cd work

lb config \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --binary-images iso-hybrid \
  --debian-installer none \
  --iso-volume GLASSWATER

mkdir -p config/package-lists config/hooks/normal \
  config/includes.chroot/etc/dconf/profile \
  config/includes.chroot/etc/dconf/db/local.d \
  config/includes.chroot/etc/flatpak/remotes.d \
  config/includes.chroot/usr/share/backgrounds

cat > config/package-lists/glasswater.list.chroot <<'PKG'
gnome-core
gnome-shell-extension-dashtodock
gnome-shell-extension-blur-my-shell
dconf-cli
gnome-software-plugin-flatpak
flatpak
firefox-esr
wine
calamares
calamares-settings-debian
network-manager-gnome
firmware-linux
firmware-iwlwifi
firmware-realtek
firmware-atheros
firmware-brcm80211
firmware-mediatek
firmware-sof-signed
PKG

# App store source
wget -O config/includes.chroot/etc/flatpak/remotes.d/flathub.flatpakrepo \
  https://dl.flathub.org/repo/flathub.flatpakrepo

# Original wallpaper
cat > config/includes.chroot/usr/share/backgrounds/glasswater.svg <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">
  <defs><linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#10243f"/><stop offset="0.55" stop-color="#1f6f8b"/><stop offset="1" stop-color="#9fe3d0"/>
  </linearGradient></defs>
  <rect width="1920" height="1080" fill="url(#bg)"/>
  <path d="M0 720C420 560 760 900 1220 740S1720 520 1920 600V1080H0Z" fill="#fff" opacity=".12"/>
  <path d="M0 860C500 720 900 1020 1400 860S1800 760 1920 790V1080H0Z" fill="#fff" opacity=".16"/>
</svg>
SVG

printf 'user-db:user\nsystem-db:local\n' > config/includes.chroot/etc/dconf/profile/user

cat > config/includes.chroot/etc/dconf/db/local.d/00-glasswater <<'DCONF'
[org/gnome/shell]
enabled-extensions=['dash-to-dock@micxgx.gmail.com', 'blur-my-shell@aunetx']
favorite-apps=['org.gnome.Nautilus.desktop', 'firefox-esr.desktop', 'org.gnome.Software.desktop', 'org.gnome.Settings.desktop', 'calamares.desktop']

[org/gnome/shell/extensions/dash-to-dock]
dock-position='BOTTOM'
extend-height=false
dock-fixed=true
dash-max-icon-size=52
transparency-mode='FIXED'
background-opacity=0.25
click-action='minimize'

[org/gnome/desktop/wm/preferences]
button-layout='close,minimize,maximize:'

[org/gnome/desktop/interface]
clock-format='24h'
enable-hot-corners=false

[org/gnome/desktop/background]
picture-uri='file:///usr/share/backgrounds/glasswater.svg'
picture-uri-dark='file:///usr/share/backgrounds/glasswater.svg'

[org/gnome/desktop/peripherals/touchpad]
tap-to-click=true
natural-scroll=true
DCONF

printf '#!/bin/sh\nset -e\ndconf update\n' > config/hooks/normal/0100-dconf.hook.chroot
chmod +x config/hooks/normal/0100-dconf.hook.chroot

lb build
mv ./*.iso ../glasswater.iso
