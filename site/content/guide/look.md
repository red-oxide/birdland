+++
title = "Theme, font and wallpaper"
description = "Choose the colors every app shares, and set wallpapers with Outfield."
weight = 2
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

## Theme

One setting colors every app. Name a scheme bundled with twinight:

```nix
{
  programs.birdland.theme.scheme = "birdland-light";
}
```

They come in dark and light pairs: `birdland`, `blue-crab`, `eastern-shore`,
`harbor`, `red-oxide` and `spangled`, each with a `-light` version.
[twinight's gallery](https://github.com/red-oxide/twinight/blob/master/docs/gallery.md)
shows them all.

For your own colors, give `theme.scheme` an attribute set of Base16 or Base24
colors instead of a name. See [theming](@/reference/theming.md).

## Font

```nix
{ pkgs, ... }:
{
  programs.birdland.font = {
    family = "IBM Plex Sans";
    package = pkgs.ibm-plex;
  };
}
```

The default is Inter. Icons come from a Nerd Font that the module installs for
you.

## Wallpaper

Outfield draws the wallpaper on every monitor. Give it an image, or a folder to
rotate through:

```nix
{
  programs.birdland.outfield = {
    enable = true;
    wallpaper = "~/Pictures/Wallpapers";
    interval = 30; # minutes between images
    outputs."DP-1" = ./ultrawide.jpg; # optional, for one monitor
  };
}
```

{{ <screenshot name="outfield" alt="A drawing of a ballpark from above as the wallpaper, behind the bar and dock" caption="Outfield on an empty workspace." /> }}

A path like `./ultrawide.jpg` is copied into the Nix store. A string is used where
it is, so files you add to the folder show up without a rebuild.

`niri msg outputs` lists your monitors' names. To skip to the next image:

```sh
birdland-outfield ipc call outfield next
```

Outfield can also show the wallpaper behind Niri's overview; see the
[Outfield reference](@/reference/outfield.md).
