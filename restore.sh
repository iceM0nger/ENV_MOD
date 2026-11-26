#!/bin/sh
# Puts the settings from backup/ back after a reinstall, then installs ENV_MOD's menu entry, icon and
# Dolphin action. Files that already exist are kept beside the restored ones as NAME.~1~ (nothing is
# lost). If your home folder has a different path now, the paths inside the files are changed to it.
#
#   ./restore.sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src="$here/backup"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
data="${XDG_DATA_HOME:-$HOME/.local/share}"

[ -d "$src" ] || { echo "No backup/ folder here. Run ./backup.sh on the old system first." >&2; exit 1; }
echo "Restoring the backup taken $(cat "$src/TAKEN" 2>/dev/null || echo '(unknown date)')"

put() {  # put FROM-IN-BACKUP DEST
    [ -e "$src/$1" ] || return 0
    mkdir -p "$(dirname "$2")"
    if [ -d "$src/$1" ]; then
        mkdir -p "$2"
        cp -a --backup=numbered "$src/$1/." "$2/"
    else
        cp -a --backup=numbered "$src/$1" "$2"
    fi
    echo "  $2"
}
put config/ENV_MOD                             "$cfg/ENV_MOD"
put config/dlssnr                              "$cfg/dlssnr"
put config/dlss5-picture-viewer                "$cfg/dlss5-picture-viewer"
put bin/dlss5-picture-viewer                   "$HOME/.local/bin/dlss5-picture-viewer"
put applications/dlss5-picture-viewer.desktop  "$data/applications/dlss5-picture-viewer.desktop"
chmod +x "$HOME/.local/bin/dlss5-picture-viewer" 2>/dev/null || true

old=$(cat "$src/HOME" 2>/dev/null || true)
if [ -n "$old" ] && [ "$old" != "$HOME" ]; then
    echo "Your home folder moved from $old to $HOME; changing the paths in the restored files."
    grep -rlFZ "$old" "$cfg/ENV_MOD" "$cfg/dlssnr" "$cfg/dlss5-picture-viewer" \
         "$HOME/.local/bin/dlss5-picture-viewer" "$data/applications/dlss5-picture-viewer.desktop" 2>/dev/null |
        OLD="$old" NEW="$HOME" xargs -0 -r perl -pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g'
fi

"$here/install-envmod-launcher.sh" "$here/envmod-gui-gtk.py"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$data/applications" || true

echo
echo "Still to do by hand:"
echo "  - install DLSS5-NR-VKLayer Enhanced, and check runner_path in $cfg/dlssnr/config.ini"
echo "    points at a Proton you have installed again"
echo "  - the Steam launch options and Faugus wrapper from WRAPPER-RECOVERY.md"
