#!/bin/sh
# Copies your ENV_MOD, DLSS5 and DLSS5 Picture Viewer settings into backup/ in this folder. git ignores
# backup/, so they stay out of the public repository: keep a copy of it somewhere safe.
#
# restore.sh puts them back on a new install.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out="$here/backup"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
data="${XDG_DATA_HOME:-$HOME/.local/share}"

rm -rf "$out.tmp"
mkdir -p "$out.tmp/config" "$out.tmp/bin" "$out.tmp/applications"

copied=""
take() {  # take SOURCE DEST-IN-BACKUP
    if [ -e "$1" ]; then
        cp -a "$1" "$out.tmp/$2"
        copied="$copied\n  $1"
    fi
}
take "$cfg/ENV_MOD"                                 config/ENV_MOD
take "$cfg/dlssnr"                                  config/dlssnr
take "$cfg/dlss5-picture-viewer"                    config/dlss5-picture-viewer
take "$HOME/.local/bin/dlss5-picture-viewer"        bin/dlss5-picture-viewer
take "$data/applications/dlss5-picture-viewer.desktop" applications/dlss5-picture-viewer.desktop

# Paths inside these files start with this home folder; restore.sh changes them if the new one differs.
printf '%s\n' "$HOME" > "$out.tmp/HOME"
date '+%F %T' > "$out.tmp/TAKEN"

rm -rf "$out"
mv "$out.tmp" "$out"
printf 'Backed up into %s:%b\n' "$out" "$copied"
