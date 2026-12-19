+++
title = "Launcher and dock"
description = "Open Dugout with a key, and pin your favorites to Lineup."
weight = 4
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

## Dugout

Dugout is the app launcher. It waits in the background until you toggle it, so
give it a key in `~/.config/niri/config.kdl`, inside `binds`:

```kdl
Mod+D { spawn "birdland-dugout" "ipc" "call" "dugout" "toggle"; }
```

Type part of a name, pick with the arrow keys and press Enter. Letters in order
are enough, so "ffx" finds Firefox. Escape closes it.

{{ <screenshot name="dugout" alt="Dugout open over the desktop with a search typed and the matching apps listed" caption="Dugout, searching for an app." /> }}

Its other keys are in the [Dugout reference](@/reference/dugout.md).

## Lineup

Lineup is the dock: your favorites first, then a divider and whatever else is
running.

```nix
{
  programs.birdland.lineup = {
    enable = true;
    position = "bottom"; # or top, left, right
    iconSize = 32;
    favorites = [
      "firefox"
      "org.gnome.Nautilus"
    ];
  };
}
```

A favorite is the name of the app's `.desktop` file without the extension. To
find them:

```sh
ls /run/current-system/sw/share/applications
```

{{ <screenshot name="lineup" alt="Lineup with four app icons and lines under the running ones" caption="Lineup. A line marks an app with a window open." /> }}

Left click starts an app or goes to its window, and clicking again moves through
its windows. Middle click always starts a new one. With nothing pinned or
running, the dock hides.
