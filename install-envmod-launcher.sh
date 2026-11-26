#!/bin/sh
# Installs the ENV_MOD icon and application-menu entry for the current user (no sudo needed).
# Usage: ./install-envmod-launcher.sh [/path/to/envmod-gui-gtk.py]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
gui=${1:-"$HOME/.DEV/.scripts/ENV_MOD/envmod-gui-gtk.py"}

if [ ! -f "$gui" ]; then
    echo "Cannot find the GUI script: $gui" >&2
    echo "Pass its real location as the first argument." >&2
    exit 1
fi
gui=$(readlink -f "$gui")

icons="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/scalable/apps"
apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$icons" "$apps"

install -m 644 "$here/org.envmod.gui.svg" "$icons/org.envmod.gui.svg"
# Quote the path the way the Desktop Entry spec requires (spaces, quotes, $, backticks, backslashes, %)
quoted=$(printf '%s' "$gui" | sed -e 's/\\/\\\\\\\\/g' -e 's/"/\\\\"/g' -e 's/`/\\\\`/g' -e 's/\$/\\\\$/g' -e 's/%/%%/g')
# write the launcher with the real path of the GUI script (ENVIRON keeps backslashes intact)
EXEC_LINE="Exec=/usr/bin/python3 \"$quoted\"" awk '/^Exec=/ { print ENVIRON["EXEC_LINE"]; next } { print }' \
    "$here/org.envmod.gui.desktop" > "$apps/org.envmod.gui.desktop"
chmod 644 "$apps/org.envmod.gui.desktop"

# Dolphin's right-click "Run with ENV_MOD" for Linux programs. Plasma 6 only loads a local service
# menu that is executable.
menus="${XDG_DATA_HOME:-$HOME/.local/share}/kio/servicemenus"
mkdir -p "$menus"
chmod 755 "$here/envmod-open" "$here/env_mod-run-profiles"
opener=$(printf '%s' "$here/envmod-open" | sed -e 's/\\/\\\\\\\\/g' -e 's/"/\\\\"/g' -e 's/`/\\\\`/g' -e 's/\$/\\\\$/g' -e 's/%/%%/g')
EXEC_LINE="Exec=\"$opener\" %f" awk '/^Exec=/ { print ENVIRON["EXEC_LINE"]; next } { print }' \
    "$here/envmod-run.servicemenu.desktop" > "$menus/envmod-run.desktop"
chmod 755 "$menus/envmod-run.desktop"

# refresh the caches, quietly, for whichever tools exist
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$apps" || true
command -v gtk-update-icon-cache  >/dev/null 2>&1 && gtk-update-icon-cache -f -t "${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor" >/dev/null 2>&1 || true
command -v kbuildsycoca6          >/dev/null 2>&1 && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true

echo "Installed:"
echo "  icon     $icons/org.envmod.gui.svg"
echo "  launcher $apps/org.envmod.gui.desktop  (runs $gui)"
echo "  dolphin  $menus/envmod-run.desktop  (right-click a program -> Run with ENV_MOD)"
echo "Look for \"ENV_MOD\" in the application menu. If it is not there yet, log out and back in."
