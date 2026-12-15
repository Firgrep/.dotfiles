# Slow image paste / notification spam on copy (wl-clipboard + Forge)

First seen: 2026-12-14. Fixed: 2026-12-15. Machine: AFC-MLC-19, GNOME Shell 46 (Wayland), Forge v89.

## Symptoms

- Pasting an image into Claude Code takes ages (`wl-paste --list-types` hangs).
- `wl-copy` / copying text spams notifications.
- A GNOME relogin fixes it for a while, then it comes back.
- `journalctl --user -b | grep stack_position` shows many lines like
  `meta_window_set_stack_position_no_sync: assertion 'window->stack_position >= 0' failed`.

## Cause

GNOME (mutter) doesn't implement the data-control protocol, so `wl-copy` and `wl-paste`
open a tiny helper window (title/class `wl-clipboard`) to get clipboard access.
The Forge tiling extension tried to tile that window, which stalled the clipboard call
and triggered the assertions and notifications.

## Fix

Add float rules for the helper window to `~/.config/forge/config/windows.json`
(append to the `overrides` array):

```json
{ "wmClass": "wl-clipboard", "mode": "float" },
{ "wmTitle": "wl-clipboard", "mode": "float" }
```

Then reload Forge:

```sh
gnome-extensions disable forge@jmmaranan.com && gnome-extensions enable forge@jmmaranan.com
```

## Verify

```sh
time wl-paste --list-types                      # should return in milliseconds
journalctl --user -b | grep -c stack_position   # should stop growing
```

## Second cause: lid close / suspend (2026-12-15)

The float rule alone wasn't enough. After resume from suspend, Forge's window tree has
null rects, and `trackWindow` (auto-split) throws `TypeError: rect is null` *before* the
float overrides are checked. The wl-clipboard helper window then gets mishandled again.

Check: `journalctl --user -b | grep 'rect is null'` (timestamps line up with resume / DING restarts).

Fix: a user service that reloads Forge after every resume.

- `scripts/forge-reload-on-resume.sh` listens for logind `PrepareForSleep(false)` and runs
  `gnome-extensions disable/enable forge@jmmaranan.com`.
- `.config/systemd/user/forge-reload-on-resume.service` runs it (symlinked into
  `~/.config/systemd/user/` by stow; enable with
  `systemctl --user enable --now forge-reload-on-resume.service`).

Manual workaround: `gnome-extensions disable forge@jmmaranan.com && gnome-extensions enable forge@jmmaranan.com`

Alternative not used: `gsettings set org.gnome.shell.extensions.forge auto-split-enabled false`
(avoids the crashing path but changes tiling behaviour).

## If it comes back

A rising `stack_position` count means Forge is handling the helper window again,
e.g. after a Forge update or reset that overwrote `windows.json`. Re-apply the fix above.

## Note

`~/.config/forge` is not managed by this repo, so the fix lives only on the machine.
Add it to `.config/forge/` here and stow it if you want it to survive a reinstall.
