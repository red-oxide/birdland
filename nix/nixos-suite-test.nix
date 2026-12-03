# SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
# SPDX-License-Identifier: GPL-3.0-only

# The NixOS module with every app on: its user units start the wrapped apps,
# swayidle locks through tarp, and a named PAM service is created.
{ self, inputs, ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    let
      nixos = inputs.nixpkgs.lib.nixosSystem {
        modules = [
          self.nixosModules.default
          {
            nixpkgs.hostPlatform = system;
            boot.isContainer = true;
            system.stateVersion = "26.05";
            programs.birdland = {
              enable = true;
              systemd.enable = true;
              theme.scheme = "birdland";
              bullpen = {
                enable = true;
                feeds.server = "https://rss.example.org";
              };
              dugout.enable = true;
              lineup = {
                enable = true;
                favorites = [ "foot" ];
              };
              outfield = {
                enable = true;
                wallpaper = ../docs/assets/birdland-mark.svg;
              };
              announcer.enable = true;
              jumbotron.enable = true;
              tarp = {
                enable = true;
                pamService = "birdland-tarp";
              };
            };
          }
        ];
      };
      inherit (nixos) config;
      unit = name: "${config.systemd.user.units."${name}.service".unit}/${name}.service";
    in
    {
      checks = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        nixos-suite =
          assert config.security.pam.services ? birdland-tarp;
          pkgs.runCommand "birdland-nixos-suite-check" { } ''
            ${lib.concatMapStrings
              (app: ''
                grep -q '^ExecStart=/nix/store/.*/bin/' ${unit app}
                grep -q '^ConditionEnvironment=WAYLAND_DISPLAY' ${unit app}
                grep -q '^WantedBy=graphical-session.target' ${unit app}
                # No PATH of its own: the session's is used.
                ! grep -q 'PATH=' ${unit app}
              '')
              [
                "announcer"
                "bullpen"
                "dugout"
                "jumbotron"
                "lineup"
                "outfield"
                "tarp"
              ]
            }
            # The feeds indicator gets the pressbox server.
            grep -q 'rss.example.org' "$(sed -n 's/^ExecStart=//p' ${unit "bullpen"})"
            # The wrapped app carries its settings.
            grep -q OUTFIELD_CONFIG "$(sed -n 's/^ExecStart=//p' ${unit "outfield"})"
            # Tarp's extra unit settings still apply.
            grep -q '^StartLimitIntervalSec=0' ${unit "tarp"}
            grep -q 'before-sleep' ${unit "birdland-swayidle"}
            touch $out
          '';
      };
    };
}
