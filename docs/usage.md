<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

## NixOS Module Usage

`nixosModules.default` takes the same `programs.birdland` options as the Home
Manager module (next to `programs.birdland.gate`), for every user on the
machine. Each app is installed as its wrapper (`wrapperModules`), with the
settings in its environment rather than in Home Manager's session variables:

```nix
{ inputs, pkgs, ... }: {
  imports = [ inputs.birdland.nixosModules.default ];

  programs.birdland = {
    enable = true;
    systemd.enable = true; # systemd user units, for every user's graphical session
    theme.scheme = "birdland";
    bullpen.enable = true;
    tarp.enable = true;
    # ...the rest as below
  };
}
```

What's different from the Home Manager module:

- Tarp's idle locking runs as the `birdland-swayidle` user unit, since NixOS
  has no swayidle service.
- A `tarp.pamService` other than `login` gets its PAM service created.
- There's no check for another notification daemon; don't run one alongside
  `announcer`.

## Home Manager Module Usage

Import the Home Manager module provided by the flake and enable the suite. It is
`homeModules.default`, also exported as `homeManagerModules.default` for older
configurations:

```nix
{ inputs, pkgs, ... }: {
  imports = [
    inputs.birdland.homeModules.default
  ];

  programs.birdland = {
    enable = true;
    systemd.enable = true; # Manages apps as graphical-session systemd services

    # A theme bundled with base24-themes, or a custom attribute set
    theme.scheme = "birdland";

    font = {
      family = "Inter";
      package = pkgs.inter;
    };

    bullpen = {
      enable = true;
      position = "top";
      units = "imperial";
      clock.format = "h:mm AP";  # 12-hour time
      date.format = "ddd MMM d"; # US-style date
      weather = {
        latitude = 39.28;
        longitude = -76.62;
      };
      # What goes where, in order (these are the defaults)
      layout = {
        left = [ "workspaces" ];
        center = [ "title" ];
        # A list is one island: modules sharing a pill
        right = [ "media" [ "cpu" "memory" "gpu" "temperature" ] "weather" [ "network" "volume" "microphone" "battery" ] "tray" [ "clock" "date" ] ];
      };
    };

    dugout = {
      enable = true;
    };

    lineup = {
      enable = true;
      position = "bottom";
      favorites = [
        "firefox"
        "foot"
        "org.gnome.Nautilus"
      ];
    };

    outfield = {
      enable = true;
      wallpaper = "~/Pictures/Wallpapers"; # an image or a folder
      outputs."DP-1" = ./ultrawide.jpg;    # optional, per monitor
      interval = 30;                       # minutes between images from a folder
    };

    announcer = {
      enable = true;
      position = "top-right";
      timeout = 5; # seconds
    };

    jumbotron = {
      enable = true;
      position = "bottom";
    };

    tarp = {
      enable = true;
      lockAfter = 10;      # minutes without input; null to never lock on idle
      screenOffAfter = 15; # minutes without input; null to leave monitors on
    };
  };
}
```

## Wrapper Modules Usage

Without Home Manager, each app is also a
[nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules)
wrapper: a package with its settings baked into its environment. The settings
are the same as `programs.birdland` above, under `settings`. Pass the same
settings to every app you use (tarp reads outfield's wallpaper, for example):

```nix
{ inputs, pkgs, lib, ... }:
let
  settings = {
    theme.scheme = "birdland";
    font.family = "Inter";
    bullpen = {
      position = "top";
      units = "imperial";
    };
    outfield.wallpaper = ./wallpapers;
  };
  wrap = name: inputs.birdland.wrappers.${name}.wrap { inherit pkgs settings; };
  apps = lib.genAttrs [ "bullpen" "dugout" "outfield" "tarp" ] wrap;
in
{
  environment.systemPackages = lib.attrValues apps ++ [ pkgs.inter pkgs.nerd-fonts.symbols-only ];

  # What the Home Manager module's systemd.enable sets up, per app:
  systemd.user.services = lib.mapAttrs (name: app: {
    description = "Birdland ${name}";
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";
    serviceConfig = {
      ExecStart = lib.getExe app;
      Restart = "always";
      RestartSec = 3;
    };
  }) apps;
}
```

Wrappers only cover the apps themselves. The Home Manager module also installs
the fonts, starts the apps as user services, and sets up swayidle to lock with
tarp; with wrappers, do those yourself as above. `wrapperModules.<app>` is the
same thing as an importable module, to extend in your own wrapper.

## Configuration Options

| Option | Type | Default | Description |
| :----------------------------------------------- | :--------------------- | :------------------------------ | :--------------------------------------------------------------------------------------------------------------- |
| `programs.birdland.enable` | boolean | `false` | Enable the Birdland Quickshell suite. |
| `programs.birdland.systemd.enable` | boolean | `false` | Run suite components as user systemd services. |
| `programs.birdland.theme.scheme` | theme name / attrs | `"birdland"` | Bundled base24-themes theme name, or a custom theme attribute set. |
| `programs.birdland.font.family` | string | `"Inter"` | Default font family for the apps. |
| `programs.birdland.font.package` | package | `pkgs.inter` | Nix package for the font. |
| `programs.birdland.bullpen.enable` | boolean | `false` | Enable the Bullpen status bar. |
| `programs.birdland.bullpen.position` | enum | `"top"` | Screen edge (`top`, `bottom`, `left`, `right`). |
| `programs.birdland.bullpen.layout.left` | list of islands | `[ "workspaces" ]` | Left part of the bar (top on side bars), in order. An island is a module, or a list of modules sharing one pill. |
| `programs.birdland.bullpen.layout.center` | list of islands | `[ "title" ]` | Center of the bar, in order. |
| `programs.birdland.bullpen.layout.right` | list of islands | `[ "tray" [ "clock" "date" ] ]` | Right part of the bar (bottom on side bars), in order. |
| `programs.birdland.bullpen.clock.format` | string | `"hh:mm"` | Time on top/bottom bars, in [Qt's date format](https://doc.qt.io/qt-6/qml-qtqml-qt.html#formatDateTime-method). |
| `programs.birdland.bullpen.clock.verticalFormat` | string | `"hh\nmm"` | Time on side bars; each `\n` starts a new line. |
| `programs.birdland.bullpen.date.format` | string | `"dd MMM, yyyy"` | Date on top/bottom bars, in Qt's date format. |
| `programs.birdland.bullpen.date.verticalFormat` | string | `"dd\nMMM"` | Date on side bars; each `\n` starts a new line. |
| `programs.birdland.bullpen.units` | enum | `"metric"` | Temperatures in °C (`metric`) or °F (`imperial`). |
| `programs.birdland.bullpen.weather.latitude` | number or null | `null` | Weather location; the weather is hidden until both are set. |
| `programs.birdland.bullpen.weather.longitude` | number or null | `null` | Weather location. |
| `programs.birdland.bullpen.feeds.command` | string | `"xdg-terminal-exec pressbox"` | Shell command run by clicking the `feeds` indicator. |
| `programs.birdland.bullpen.feeds.interval` | integer | `120` | Seconds between unread-count checks. |
| `programs.birdland.bullpen.feeds.notifications` | boolean | `true` | Notify when new feed items arrive. |
| `programs.birdland.bullpen.feeds.server` | null or string | `null` | pressbox server URL; null reads it from pressbox's `client.json`. |
| `programs.birdland.bullpen.feeds.tokenFile` | null or string | `null` | File holding the pressbox token; null uses the one `pressbox pair` saved. |
| `programs.birdland.dugout.enable` | boolean | `false` | Enable the Dugout app launcher. |
| `programs.birdland.lineup.enable` | boolean | `false` | Enable the Lineup favorite apps dock. |
| `programs.birdland.lineup.position` | enum | `"bottom"` | Screen edge (`top`, `bottom`, `left`, `right`). |
| `programs.birdland.lineup.favorites` | list of strings | `[]` | Desktop entry IDs of pinned apps in order. |
| `programs.birdland.lineup.iconSize` | integer | `32` | Icon size: 16, 22, 24, 32, 48, 64, 96 or 128. The dock is the icon plus 12 px thick. |
| `programs.birdland.outfield.enable` | boolean | `false` | Enable the Outfield wallpapers. |
| `programs.birdland.outfield.wallpaper` | path / string or null | `null` | Image or folder for every monitor; `null` shows the theme background. |
| `programs.birdland.outfield.outputs` | attrs of path / string | `{ }` | Per-monitor image or folder, by output name. |
| `programs.birdland.outfield.interval` | integer | `30` | Minutes between images from a folder; `0` keeps the first. |
| `programs.birdland.outfield.shuffle` | boolean | `true` | Random order instead of file-name order. |
| `programs.birdland.outfield.fill` | enum | `"fill"` | `fill` (crop to cover), `fit`, `stretch`, `center` or `tile`. |
| `programs.birdland.announcer.enable` | boolean | `false` | Enable the Announcer notification popups. |
| `programs.birdland.announcer.position` | enum | `"top-right"` | Corner: `top-right`, `top-left`, `bottom-right` or `bottom-left`. |
| `programs.birdland.announcer.timeout` | integer | `5` | Seconds a popup stays when the app doesn't say; critical ones stay. |
| `programs.birdland.jumbotron.enable` | boolean | `false` | Enable the Jumbotron volume and brightness pop-ups. |
| `programs.birdland.jumbotron.position` | enum | `"bottom"` | Screen edge (`top`, `bottom`, `left`, `right`). |
| `programs.birdland.tarp.enable` | boolean | `false` | Enable the Tarp lock screen. Needs `systemd.enable`, or start it yourself. |
| `programs.birdland.tarp.lockAfter` | integer or null | `10` | Minutes without input before locking; `null` never locks on idle. |
| `programs.birdland.tarp.screenOffAfter` | integer or null | `15` | Minutes without input before the monitors turn off; `null` leaves them on. |
| `programs.birdland.tarp.swayidle` | boolean | `true` | Set up swayidle to lock on idle, before sleep and on `loginctl lock-session`. |
| `programs.birdland.tarp.pamService` | string | `"login"` | PAM service that checks the password. |
| `programs.birdland.tarp.wallpaper` | path / string or null | `null` | Image or folder behind the lock; `null` uses Outfield's. |
| `programs.birdland.tarp.fill` | enum | Outfield's | How the wallpaper fits the screen. |
