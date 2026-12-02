# SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
# SPDX-License-Identifier: GPL-3.0-only

# The suite as a NixOS module: the Home Manager module's programs.birdland
# options, with each app installed as its wrapper (nix/wrappers.nix, settings
# baked in) and run by systemd user units for every user. Part of
# nixosModules.default, next to programs.birdland.gate.
{ self, inputs, ... }:
{
  flake.nixosModules.suite =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.programs.birdland;
      b = import ./_apps.nix {
        inherit lib pkgs cfg;
        base24 = inputs.base24-themes.lib.base24;
        birdlandPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
      };
      inherit (b) enabledApps tarpLock;

      # Every app gets the same settings, as the wrappers expect.
      settings = removeAttrs cfg [ "gate" ];
      wrapped = lib.mapAttrs (name: _: self.wrappers.${name}.wrap { inherit pkgs settings; }) enabledApps;

      session = {
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        # Wayland apps; skip them outside a Wayland session.
        unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";
        # Keep the session's PATH (imported by the compositor), as the Home
        # Manager units do: NixOS's default path would replace it with
        # coreutils and friends, and the commands the apps run (bullpen's
        # feeds command, tarp's helpers) would not be found.
        enableDefaultPath = false;
      };

      inherit (cfg) tarp;
      swayidleArgs = [
        "-w"
      ]
      ++ lib.optionals (tarp.lockAfter != null) [
        "timeout"
        (toString (tarp.lockAfter * 60))
        "${tarpLock}"
      ]
      ++ lib.optionals (tarp.screenOffAfter != null) [
        "timeout"
        (toString (tarp.screenOffAfter * 60))
        "${lib.getExe wrapped.tarp} ipc call tarp screenOff"
      ]
      ++ [
        "before-sleep"
        "${tarpLock}"
        "lock"
        "${tarpLock}"
      ];
    in
    {
      options.programs.birdland = b.options;

      config = lib.mkIf cfg.enable {
        warnings = lib.optional (tarp.enable && !cfg.systemd.enable) ''
          programs.birdland.tarp locks the screen only while it is running. Enable
          programs.birdland.systemd.enable, or start birdland-tarp with your session.
        '';

        environment.systemPackages =
          lib.attrValues wrapped
          # The feeds indicator's default click opens the default terminal.
          ++ lib.optional (
            cfg.bullpen.enable
            && lib.elem "feeds" (lib.flatten (with cfg.bullpen.layout; left ++ center ++ right))
            && lib.hasPrefix "xdg-terminal-exec " cfg.bullpen.feeds.command
          ) pkgs.xdg-terminal-exec;

        # Icon glyphs: bullpen's indicators, and tarp's and the shared
        # controls' buttons.
        fonts.packages = [
          pkgs.nerd-fonts.symbols-only
        ]
        ++ lib.optional (cfg.font.package != null) cfg.font.package;

        # A dedicated PAM service for tarp, if one is named. "login" exists.
        security.pam.services = lib.mkIf (tarp.enable && tarp.pamService != "login") {
          ${tarp.pamService} = { };
        };

        systemd.user.services = lib.mkMerge [
          (lib.mkIf cfg.systemd.enable (
            lib.mapAttrs (
              name: app:
              lib.recursiveUpdate session {
                inherit (app) description;
                unitConfig = app.unit or { };
                serviceConfig = {
                  ExecStart = lib.getExe wrapped.${name};
                  Restart = "always";
                  # systemd gives up after 5 starts in 10 s. Waiting 3 s between
                  # tries stays under that, so an app that starts before the
                  # compositor is ready keeps retrying instead of staying down.
                  RestartSec = 3;
                }
                // app.service or { };
              }
            ) enabledApps
          ))

          # Lock after inactivity, before sleep and on `loginctl lock-session`.
          (lib.mkIf (tarp.enable && tarp.swayidle) {
            birdland-swayidle = lib.recursiveUpdate session {
              description = "Idle manager for Birdland's tarp";
              serviceConfig = {
                ExecStart = "${lib.getExe pkgs.swayidle} ${lib.escapeShellArgs swayidleArgs}";
                Restart = "always";
                RestartSec = 3;
              };
            };
          })
        ];
      };
    };
}
