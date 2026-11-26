# ENV_MOD launcher wrapper recovery

The ENV_MOD wrapper is independent from Faugus Launcher and Steam. Keep this
folder intact when updating either launcher. Below, `/path/to/ENV_MOD` stands for
the folder you cloned this repository into:

`/path/to/ENV_MOD/env_mod-run`

## Steam

For each game that should use ENV_MOD, open **Properties → Launch Options** and
paste:

```text
/path/to/ENV_MOD/env_mod-run %command%
```

`%command%` is required because it passes Steam's normal game command to the
wrapper.

## Faugus Launcher

Open **Faugus Launcher config → Global Environment Variables** and add:

```text
FAUGUS_GLOBAL_LAUNCH_WRAPPER=/path/to/ENV_MOD/env_mod-run
```

## After a launcher update

1. Confirm that `env_mod-run` still exists and is executable.
2. Start ENV_MOD and verify the variables you want are enabled.
3. Confirm the Steam Launch Options or Faugus Global Environment Variables
   setting is still present.
4. Test with one game first.

If Faugus changes or removes its global-wrapper setting, do not guess at a
replacement. Save a screenshot of its new launcher settings and update the
wrapper integration to match its supported method.
