+++
title = "Lock screen"
description = "Lock with Tarp on idle, before sleep and from a key."
weight = 6
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

With Tarp on, the screen locks after 10 minutes without input, before the machine
sleeps, and on `loginctl lock-session`. After 15 minutes the monitors turn off.

```nix
{
  programs.birdland.tarp = {
    enable = true;
    lockAfter = 10; # minutes; null never locks on idle
    screenOffAfter = 15; # minutes; null leaves the monitors on
  };
}
```

Your login password unlocks it, or your fingerprint if you use one to log in.

{{ <screenshot name="tarp" alt="The lock screen with a large clock, the date and a password field" caption="Tarp. It uses Outfield's wallpaper unless you set another." /> }}

> [!WARNING]
> Tarp can only lock while it is running. Keep `systemd.enable` on, or start
> `birdland-tarp` with your session yourself.

## Lock from a key

In `~/.config/niri/config.kdl`, inside `binds`:

```kdl
Super+Alt+L { spawn "birdland-tarp" "ipc" "call" "tarp" "lock"; }
```

## Stay awake

To keep the screen on for a film or a long build, add `"idle-inhibitor"` to
[the bar's layout](@/guide/bar.md) and click the coffee cup. The machine still
locks before it sleeps.

## If it doesn't come back

If Tarp crashes while locked, Niri keeps the screen locked and systemd starts Tarp
again, so you can unlock as usual. If it stays blank, press Ctrl+Alt+F2, log in
and run:

```sh
systemctl --user restart tarp
```
