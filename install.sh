#!/bin/sh
# Install Lumora Welcome into the build VM so it ships in the ISO.
# Run from the folder containing these files: sudo ./install.sh
set -e
if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo." >&2
  exit 1
fi
here=$(dirname "$0")

apt-get install -y python3-pyside6.qtwidgets flatpak policykit-1 2>/dev/null \
  || apt-get install -y python3-pyside6.qtwidgets flatpak polkitd pkexec

install -Dm755 "$here/lumora-welcome" /usr/bin/lumora-welcome
install -Dm755 "$here/lumora-layout" /usr/bin/lumora-layout
install -Dm644 "$here/software.json" /usr/share/lumora-welcome/software.json
install -Dm644 "$here/config.json" /etc/lumora-welcome/config.json
# Lumora leaf mark used in the Welcome main menu.
if [ -f "$here/logo.png" ]; then
  install -Dm644 "$here/logo.png" /usr/share/lumora-welcome/logo.png
fi
if [ -f "$here/lumora-icon.png" ]; then
  install -Dm644 "$here/lumora-icon.png" /usr/share/lumora-welcome/lumora-icon.png
fi
if [ -f "$here/app-icon.png" ]; then
  install -Dm644 "$here/app-icon.png" /usr/share/icons/hicolor/256x256/apps/org.lumora.Welcome.png
  gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true
fi
install -Dm644 "$here/org.lumora.Welcome.desktop" /usr/share/applications/org.lumora.Welcome.desktop
# System-wide autostart: runs for every user once; the app writes a "done" file.
install -Dm644 "$here/lumora-welcome-autostart.desktop" /etc/xdg/autostart/lumora-welcome.desktop

# Flathub as a system remote, so first run does not need to add it.
flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true

echo "Installed. Test with: lumora-welcome"
# Install the user's supplied desktop-layout preview screenshots.
for preview in "$here"/layouts/*.png; do
  [ -f "$preview" ] || continue
  install -Dm644 "$preview" "/usr/share/lumora-welcome/layouts/$(basename "$preview")"
done
# System extensions must be readable/traversable by the logged-in GNOME user.
if [ -d /usr/share/gnome-shell/extensions ]; then
  chmod -R a+rX /usr/share/gnome-shell/extensions
fi
