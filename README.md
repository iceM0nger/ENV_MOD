# ENV_MOD

Per-game environment variables for Linux gaming (Steam, Faugus Launcher, native programs), with a
GTK4 / libadwaita window.

![ENV_MOD window with its variables and categories](screenshots/main.png)

- **`env_mod-run`** (→ `env_mod-run-profiles`), the launcher wrapper. It recognises the game (Steam app id,
  Faugus id, or executable path), gives it a profile in `~/.config/ENV_MOD/profiles/` made from your default switches,
  and starts it with that profile's variables. It never stops a game from starting. `--dry-run` shows what
  it would do. See `WRAPPER-RECOVERY.md` for hooking it into Steam and Faugus.
- **`envmod-gui-gtk.py`**, the window:
  - the variables and their categories;
  - each game's profile;
  - a tray icon and start at login;
  - background opacity, and a header banner in your accent colour.
- **DLSS5-NR-VKLayer connection.** When `VKLayer_DLSS5=1` is ON for a game, `env_mod-run` starts the
  DLSS5 helper beside it through `systemd-run --user`, then applies the game's DLSS5 profile and frame
  generation (`dlssnr-helper apply`). It also sets `ENVMOD_GAME` / `ENVMOD_ON`, which the layer shows as
  ENV_MOD's small badge in the game.
  - **Every DLSS5 setting per game.** A game's profile page has *This game's own settings → Edit…*: every
    DLSS5-NR-VKLayer setting, in-game keys and per-pass overrides included, laid out like the DLSS5 window and
    searchable. *Take the current DLSS5 settings* copies what you tuned in the game; *Reset* goes back to the
    defaults. They are saved in the game's own profile and applied as it starts (also under the DLSS5 window's
    auto-inject).
    - **Automatic:** a game started through env_mod-run, new or with a profile already made, gets the current
      DLSS5 settings into its profile at its first launch; later launches only add settings a newer
      DLSS5-NR-VKLayer brought. When the game exits, what you changed in it is saved back into its profile
      (*Keep the changes made in the game*, on by default, per game). The games list shows a short summary, e.g. `DLSS5 own settings: Cinematic, 2 passes, FG 2x`.
    The list of settings comes from the DLSS5 window (`~/.config/dlssnr/settings-schema.json`), so open it once
    after installing or updating DLSS5-NR-VKLayer. Needs DLSS5-NR-VKLayer Enhanced 0.5.7 or later.

- **Dolphin: right-click a Linux program → Run with ENV_MOD** (`envmod-open`). It works for ELF programs, AppImages,
  `.sh` and `.x86_64`. The program starts from its own folder with its profile, which is the same one
  `env_mod-run ./program` uses in a terminal. Its DLSS5 settings come with it when `VKLayer_DLSS5=1` is ON
  there. If a downloaded program is not executable, it asks to make it so. Output goes to
  `~/.local/state/ENV_MOD/last-open.log`.

Install the menu entry, icon and Dolphin action: `./install-envmod-launcher.sh`.
Dependencies (Arch / CachyOS): `pala -S --needed python-gobject gtk4 libadwaita`.

## Backup and restore

`./backup.sh` copies everything below into `backup/` in this folder:

- your settings: `~/.config/ENV_MOD`, `~/.config/dlssnr` and `~/.config/dlss5-picture-viewer`;
- the DLSS5 Picture Viewer's script and menu entry.

`backup/` is ignored by git, so your profiles and paths never end up in this public repository. Keep a copy
of it somewhere safe (another disk, your NAS, or a private repository of your own). Run `./backup.sh` again
whenever you change something you want to keep.

## After reinstalling Linux

1. Install the dependencies: `pala -S --needed python-gobject gtk4 libadwaita mpv`.
2. Clone this repository (for example to `~/.DEV/.scripts/ENV_MOD`) and put your saved `backup/` folder in it.
3. Run `./restore.sh` there. It puts every file from `backup/` back. A file that already exists is kept beside the
   restored one as `NAME.~1~`. If your home folder has a different name now, the paths inside the files are changed
   to match. Then it installs the menu entry, the icon and the Dolphin action.
4. Install DLSS5-NR-VKLayer Enhanced (the release package or `meson install`). Check that `runner_path` in
   `~/.config/dlssnr/config.ini` points at a Proton you have installed again.
5. Redo the launcher hooks from `WRAPPER-RECOVERY.md` (Steam launch options, the Faugus global wrapper).

## License

GPL-3.0. See [LICENSE](LICENSE).

## New builds

With DLSS5-NR-VKLayer Enhanced installed, its `dlssnr-update` checks both programs on a timer (the DLSS5
window's Settings -> Updates). While a new build is out, a yellow **NEW BUILD** mark shows in the header,
here and in the DLSS5 window: click it to see what changed and **Update now** (a terminal updates both,
builds, installs and restarts both windows).
After an update the mark shows what is new for its first three starts: ENV_MOD's own build (the commit's
date and short hash) and the DLSS5-NR-VKLayer build installed with it (version, from
`~/.config/dlssnr/installed.ini`), each counted on its own, so an update of either one is marked here.

## When the game exits

env_mod-run watches each game it starts. The game counts as gone when no real game process is left in the
launch (Wine's own processes do not count). Then:
- the DLSS5-NR-VKLayer settings changed in the game are saved into its profile ("Keep the changes made in the
  game"), except the in-game switches: neural rendering on/off, compare and the OSD. Every
  game starts with NR on, compare off and the OSD shown, whatever they were when it last closed;
- what `PROTON_REMOTE_DEBUG_CMD` opened is closed (Wine's Explorer window on a folder, or the program), so
  Wine and the launcher end too instead of staying open; if Wine still does not end, `wineserver -k` ends that
  prefix only. Every step is written to `~/.local/state/ENV_MOD/wrapper.log`.

