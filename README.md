# nosleep

Keep a Mac fully awake — system, display, screensaver, and screen lock — for as long as `nosleep` is running. Restore safe defaults automatically when you stop it.

macOS treats four pause/lock mechanisms as **independent** systems. `caffeinate` and bare `pmset` only touch the first two:

| # | Mechanism | Controlled by |
|---|-----------|----------------|
| 1 | System sleep | `pmset disablesleep` |
| 2 | Display sleep | `pmset displaysleep` |
| 3 | Screensaver idle timer | `com.apple.screensaver idleTime` (per-host) |
| 4 | Lock on screensaver | `com.apple.screensaver askForPassword` |
| 5 | Lock on lid close (Ventura+) | `sysadminctl -screenLock` *(separate; see below)* |

`nosleep` toggles 1–4 for the lifetime of the process and restores them on exit. 5 is a persistent system setting and is handled as a one-time, opt-in step by `install.sh`.

## Install

```bash
git clone https://github.com/RichieHakim/nosleep.git
cd nosleep
./install.sh
```

Or one-shot:

```bash
curl -fsSL https://raw.githubusercontent.com/RichieHakim/nosleep/main/install.sh | bash
```

The installer copies `nosleep` to `/usr/local/bin/nosleep` (sudo) and offers to disable the lid-close lock via `sysadminctl`.

## Usage

```bash
nosleep        # start; runs until Ctrl-C, then restores defaults
nosleep off    # restore defaults without finding the running instance
nosleep reset  # alias for `off`
```

## Why this exists

Closing the lid with `caffeinate` running still ends with a locked screen, because the screensaver and the lock-screen system kick in independently of sleep. `nosleep` covers all of them so you can close the lid, walk away, and resume hours later without unlocking.

## Caveats

- **macOS only.** Relies on `pmset`, `defaults`, and `sysadminctl`.
- **Asks for sudo** to call `pmset -a`.
- **Trade-off:** while running, your unattended Mac is unlocked. Don't run this on a machine in a public space.
- **Lid-close lock** is persistent across reboots once disabled. Re-enable with `sysadminctl -screenLock <seconds|immediately> -password -`.

## License

MIT
