+++
title = "Install Birdland"
description = "Add the flake, import the module and start the apps with your session."
weight = 1
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

## Add the flake

Add Birdland to your flake's inputs:

```nix
{
  inputs.birdland.url = "github:red-oxide/birdland";
}
```

Birdland pins its own inputs with [tack](https://github.com/manic-systems/tack),
so there is nothing to `follows`. To download builds instead of compiling
Quickshell yourself, add the red-oxide cache to your system:

```nix
{
  nix.settings = {
    extra-substituters = [ "https://red-oxide.cachix.org" ];
    extra-trusted-public-keys = [
      "red-oxide.cachix.org-1:kX7CnXH4XIGlSiCojVBNK3zcka8p2po2PnfNToDYauI="
    ];
  };
}
```

Rebuild once with only the cache added, so it is in use before Birdland is
built.

## Enable it

Import the module and turn on the apps you want. `systemd.enable` starts them
with your graphical session:

```nix
{ inputs, ... }:
{
  imports = [ inputs.birdland.nixosModules.default ];

  programs.niri.enable = true;

  programs.birdland = {
    enable = true;
    systemd.enable = true;

    bullpen.enable = true;
    dugout.enable = true;
    lineup.enable = true;
    outfield.enable = true;
    announcer.enable = true;
    jumbotron.enable = true;
    tarp.enable = true;
  };
}
```

`inputs` has to reach your modules: pass `specialArgs = { inherit inputs; };` to
`nixosSystem` if it doesn't already.

### With Home Manager

Import the Home Manager module instead. The options are the same, for your user
only:

```nix
{ inputs, ... }:
{
  imports = [ inputs.birdland.homeModules.default ];

  programs.birdland = {
    enable = true;
    systemd.enable = true;
    bullpen.enable = true;
    # ...the rest as above
  };
}
```

Pass `inputs` with `extraSpecialArgs`. To use neither module, each app is also a
[wrapped package](@/reference/wrappers.md).

## Make room in Niri

Niri's default config starts Waybar and gives two keys to other programs. If
yours began as a copy of it, remove these lines from
`~/.config/niri/config.kdl`, so there aren't two bars and the keys are free for
the next steps:

```kdl
spawn-at-startup "waybar"
Mod+D hotkey-overlay-title="Run an Application: fuzzel" { spawn "fuzzel"; }
Super+Alt+L hotkey-overlay-title="Lock the Screen: swaylock" { spawn "swaylock"; }
```

Turn off any other notification daemon too (mako, dunst or swaync), since only
one can run.

## Start it

Rebuild, then log out and back in to Niri. Each app is a user service named after
it:

```sh
systemctl --user status bullpen
journalctl --user -u bullpen    # if something looks wrong
```

Start Niri from a login screen or with `niri-session`. Running plain `niri`
doesn't start the session the services belong to.
