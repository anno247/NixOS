# Screen-share picker on Hyprland (Discord / OBS)

> A "if I forget about this" runbook. This documents why Discord's
> **Share screen → Make selection** pops up a picker (or doesn't), how it's
> wired, and exactly how to fix it if it ever breaks.

## Symptom that means something is wrong
In a Discord voice channel: **Share screen → "share entire screen" → Make
selection → nothing pops up** (no picker window). OBS screen-capture sources
coming up empty is the same root cause.

## How it's wired (3 pieces)
The screen picker is launched by **`xdg-desktop-portal-hyprland`** when an
app (Discord/OBS) asks to share. For it to appear, the picker binary must be
*findable on the portal service's `PATH`*.

1. **`xdph.conf`** — the portal's picker config. It names the picker by a
   **bare name** (no path):
   ```
   custom_picker_binary = hyprland-preview-share-picker
   ```
   Lives in two places (keep them identical):
   - `~/.config/hypr/xdph.conf`            ← live (the one the portal reads)
   - `/etc/nixos/config/hypr/xdph.conf`     ← git-repo copy (sync target)

2. **NixOS `configuration.nix`** — puts the picker on *every* service's
   `PATH` (incl. the portal) via the `systemd.defaultPath` knob, guarded so a
   missing picker never breaks the build:
   ```nix
   systemd.defaultPath =
     lib.optionals (pkgs ? hyprland-preview-share-picker)
     [ pkgs.hyprland-preview-share-picker ];
   ```

3. **The portal service** restarts on rebuild and picks up both.

### The invariant
The bare name in `xdph.conf` must match a picker binary that is on the
portal's `PATH` (which NixOS `systemd.defaultPath` provides, as long as the
picker package is in the NixOS config).

## Guarantees (what can / can't break)
- **`nixos-rebuild` never breaks** — the `defaultPath` entry is guarded
  (`lib.optionals`), so a dropped picker package just disappears from the
  PATH instead of failing the build.
- **Routine updates (same picker, new version): no work.** Just rebuild.
- **Fresh machine: no work.** ryoku's materialize seeds `xdph.conf` with its
  current picker name automatically.
- **Full picker swap on THIS machine: one-line fix** (below). This is the
  only case that needs a hand.

## Quick health check (read-only)
```sh
# Is the picker on the portal's PATH right now?
PID=$(systemctl --user show -p MainPID xdg-desktop-portal-hyprland | cut -d= -f2)
tr '\0' '\n' < /proc/$PID/environ | grep '^PATH=' | tr ':' '\n' | grep -i picker || echo "NOT on PATH"

# Picker's own log (errors like "missing field id" show up here):
cat /tmp/hyprland-preview-share-picker.log

# Portal log while you trigger a share in Discord:
journalctl --user -u xdg-desktop-portal-hyprland -n 40 --no-pager

# Restart the portal after config changes:
systemctl --user restart xdg-desktop-portal-hyprland
```

## If it breaks — fix procedure
1. **Diagnose:** trigger share in Discord, then check the portal log above.
   - `Could not open the share picker` / no picker process → picker not on PATH.
   - Picker launches but its tabs are empty → picker/Hyprland version mismatch
     (look at `/tmp/hyprland-preview-share-picker.log` for the real error).
2. **If the picker package is missing / swapped** (e.g. after a ryoku update):
   - Find what ryoku now ships: `ls /run/current-system/sw/bin/ | grep -i picker`
   - Update **both** `xdph.conf` copies: `custom_picker_binary = <new-picker-name>`
   - Update `systemd.defaultPath` in `/etc/nixos/configuration.nix` to the
     new package: `[ pkgs.<new-picker-pkg> ]` (keep the `lib.optionals` guard).
   - `sudo nixos-rebuild switch` (your `rebuild` alias). The portal restarts
     with the new PATH.
3. **Verify:** Discord → Share screen → Make selection → picker should pop up.

## Files involved
- `/etc/nixos/configuration.nix`  — the `systemd.defaultPath` picker line
- `~/.config/hypr/xdph.conf`       — live picker config (bare name)
- `/etc/nixos/config/hypr/xdph.conf` — git-repo copy of the above
- `/tmp/hyprland-preview-share-picker.log` — picker runtime log (ephemeral)

## Why this exists (short history)
The original bug: `xdph.conf` used a bare picker name but the portal service
had no share-picker on its `PATH`, so the picker never launched. A first fix
hard-coded an absolute path (`/run/current-system/sw/bin/...`), which survives
rebuilds but goes stale if the picker leaves the system profile. The current
design instead adds the picker to `systemd.defaultPath` (NixOS-managed,
guarded) and keeps `xdph.conf` as the bare name, so the build is always safe
and recovery is a one-line edit.
