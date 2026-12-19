+++
title = "Login screen"
description = "Log in through Gate, on NixOS."
weight = 7
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

Gate is a login screen to match, run by
[greetd](https://sr.ht/~kennylevinsen/greetd/). It belongs in your NixOS
configuration even if the rest of Birdland is in Home Manager:

```nix
{ inputs, ... }:
{
  imports = [ inputs.birdland.nixosModules.default ];

  programs.niri.enable = true;

  programs.birdland.gate = {
    enable = true;
    defaultSession = "niri";
    theme.scheme = "birdland";
    wallpaper = ./login.jpg; # optional
  };
}
```

Gate has its own `theme` and `font`, separate from the ones for the rest of the
suite. Turn off any other display manager, such as GDM or SDDM.

{{ <screenshot name="gate" alt="The login screen with a clock, a user, a password field, the Niri session and power buttons" caption="Gate, with Niri selected." /> }}

It lists the machine's normal users and the installed Wayland sessions, and
remembers the last ones used. It also has restart and shut down buttons, which
`gate.power = false;` hides.

Gate shows on one monitor, the last one connected.

Every option, and how to set up greetd without the module or on another
distribution, is in the [Gate reference](@/reference/gate.md).
