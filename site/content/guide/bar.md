+++
title = "Set up the bar"
description = "Arrange Bullpen's indicators, and set the clock and weather."
weight = 3
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

Bullpen puts a bar on every monitor. It has no background of its own: each group
of indicators is a pill, called an island.

{{ <screenshot name="bullpen" alt="Bullpen: workspace dots, the window title, and islands of indicators ending with the clock and date" caption="Bullpen along the top of the screen." /> }}

## Arrange it

`layout` says what goes on the left, in the center and on the right, in order. A
name is an island of its own, and a list is several sharing one:

```nix
{
  programs.birdland.bullpen = {
    enable = true;
    position = "top"; # or bottom, left, right
    layout = {
      left = [ "workspaces" ];
      center = [ "title" ];
      right = [
        "media"
        [ "cpu" "memory" ]
        [ "network" "volume" "battery" ]
        "tray"
        [ "clock" "date" ]
      ];
    };
  };
}
```

An indicator with nothing to show hides itself, so a layout with `battery` works
on a desktop too. `battery` needs `services.upower.enable = true;`, and `volume`
needs PipeWire with WirePlumber. The [Bullpen reference](@/reference/bullpen.md)
lists all of them, with what each one needs.

## Clock, date and units

```nix
{
  programs.birdland.bullpen = {
    clock.format = "h:mm AP"; # 5:24 PM; the default is 17:24
    date.format = "ddd MMM d"; # Sun Nov 1
    units = "imperial"; # °F
  };
}
```

## Weather

Add `"weather"` to the layout and set where you are:

```nix
{
  programs.birdland.bullpen.weather = {
    latitude = 39.28;
    longitude = -76.62;
  };
}
```

The forecast comes from [Open-Meteo](https://open-meteo.com), which is sent only
those coordinates.

## Clicks

| On | Click | Other |
| ---------------------- | ------------------ | ----------------------------------------- |
| `workspaces` | Switch to it | |
| `volume`, `microphone` | Mute | Scroll to change the level |
| `media` | Play or pause | Right click: next; middle click: previous |
| `tray` | Activate the app | Right click: its menu |
| `dnd` | Do not disturb | |
| `idle-inhibitor` | Keep the screen on | |
| `feeds` | Open the reader | Right click: refresh |

`feeds` is the unread count from
[pressbox](https://pressbox.red-oxide.org), a self-hosted feed reader. It shows
up once the machine is paired with a server.
