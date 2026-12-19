+++
title = "Notifications and pop-ups"
description = "Announcer shows notifications; Jumbotron shows volume and brightness changes."
weight = 5
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

## Notifications

Announcer needs no setup beyond being enabled. Where notifications appear and how
long they stay are up to you:

```nix
{
  programs.birdland.announcer = {
    enable = true;
    position = "top-right"; # or top-left, bottom-right, bottom-left
    timeout = 5; # seconds
  };
}
```

{{ <screenshot name="announcer" alt="Two notifications stacked in the top right corner, below the bar" caption="Announcer, newest on top." /> }}

Click one for its default action, or the cross to dismiss it. One stays up while
the pointer is over it, and critical ones stay until you dismiss them. There is
no history, so a closed notification is gone.

Try it:

```sh
notify-send "Batter up" "Announcer is working"
```

### Do not disturb

Add `"dnd"` to [the bar's layout](@/guide/bar.md) for a bell to click, or bind a
key:

```kdl
Mod+Shift+N { spawn "birdland-announcer" "ipc" "call" "announcer" "toggleDnd"; }
```

While it is on, only critical notifications show. The others are dropped, not
saved for later.

## Volume and brightness

Jumbotron shows the new level when the volume, the microphone's mute or the
screen's brightness changes.

{{ <screenshot name="jumbotron" alt="A pop-up near the bottom of the screen with a speaker icon and a volume level" caption="Jumbotron after a volume change." /> }}

It only displays changes, so your keys still need commands. Niri's default
config has them. If yours doesn't:

```kdl
XF86AudioRaiseVolume allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.05+" "-l" "1.0"; }
XF86AudioLowerVolume allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.05-"; }
XF86AudioMute allow-when-locked=true { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }
XF86MonBrightnessUp allow-when-locked=true { spawn "brightnessctl" "set" "5%+"; }
XF86MonBrightnessDown allow-when-locked=true { spawn "brightnessctl" "set" "5%-"; }
```

The brightness keys need `pkgs.brightnessctl` installed. Brightness shows on
laptop screens, not external monitors.
