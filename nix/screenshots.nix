# SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
# SPDX-License-Identifier: GPL-3.0-only

# The website's screenshots (site/static/screenshots), taken of the real apps
# in a NixOS VM: `just site-screenshots` builds them and copies them in, and
# .github/workflows/screenshots.yml commits them from CI. Each is taken in
# Birdland and Birdland Light, so the site can follow the reader's color scheme.
{ self, inputs, ... }:
{
  perSystem =
    { pkgs, lib, ... }:
    let
      inherit (inputs.twinight.lib) base24;

      user = {
        isNormalUser = true;
        description = "Alice";
        password = "correct horse";
        uid = 1000;
      };

      # As in nix/vm-tests.nix: a GPU that wlroots and Mesa's software
      # renderer can use. The clock starts at game time in every run.
      graphical = {
        hardware.graphics.enable = true;
        environment.variables = {
          LIBGL_ALWAYS_SOFTWARE = "1";
          WLR_RENDERER = "pixman";
        };
        virtualisation = {
          cores = 2;
          memorySize = 3072;
          qemu.options = [
            "-vga none -device virtio-gpu-pci"
            "-rtc base=2026-06-12T19:04:00"
            # A sound card, for the volume indicator and Jumbotron.
            "-audiodev none,id=snd -device intel-hda -device hda-duplex,audiodev=snd"
          ];
        };
      };

      # A ballpark from above.
      wallpaper =
        colors:
        pkgs.runCommand "birdland-demo-wallpaper.png" { nativeBuildInputs = [ pkgs.librsvg ]; } ''
          rsvg-convert --width 2560 --output $out ${pkgs.writeText "wallpaper.svg" ''
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 800">
              <clipPath id="fair"><path d="M640 720L1340 20V-400H-60V20Z"/></clipPath>
              <rect width="1280" height="800" fill="${colors.foul}"/>
              <g clip-path="url(#fair)">
                <circle cx="640" cy="720" r="660" fill="${colors.dirt}"/>
                ${lib.concatMapStrings (i: ''
                  <circle cx="640" cy="720" r="${toString (630 - i * 60)}" fill="${
                    if lib.mod i 2 == 0 then colors.grass else colors.mown
                  }"/>
                '') (lib.range 0 6)}
                <circle cx="640" cy="590" r="180" fill="${colors.dirt}"/>
              </g>
              <path d="M640 700L750 590L640 480L530 590Z" fill="${colors.grass}"/>
              <circle cx="640" cy="720" r="30" fill="${colors.dirt}"/>
              <circle cx="640" cy="592" r="18" fill="${colors.dirt}"/>
              <path d="M1107 253L640 720L173 253" fill="none" stroke="${colors.line}" stroke-width="3"/>
              <path d="M767 586l7 7l-7 7l-7-7ZM640 459l7 7l-7 7l-7-7ZM513 586l7 7l-7 7l-7-7ZM633 712h14v7l-7 7l-7-7Z" fill="${colors.line}"/>
            </svg>
          ''}
        '';

      variants = {
        dark = {
          scheme = "birdland";
          wallpaper = wallpaper {
            foul = "#101512";
            grass = "#1b2e23";
            mown = "#203629";
            dirt = "#3b2619";
            line = "#b8b0a3";
          };
        };
        light = {
          scheme = "birdland-light";
          wallpaper = wallpaper {
            foul = "#d5dcc8";
            grass = "#a9c3a3";
            mown = "#b6cdaf";
            dirt = "#d3ab86";
            line = "#fffdf8";
          };
        };
      };

      shoot =
        variant:
        { scheme, wallpaper }:
        let
          theme = base24.themes.${scheme};

          kittyConfig = pkgs.writeText "kitty.conf" ''
            font_family JetBrains Mono
            font_size 10
            window_padding_width 10
            cursor_blink_interval 0
            shell_integration disabled
            background #${theme.base00}
            foreground #${theme.base05}
            cursor #${theme.base05}
            color0 #${theme.base01}
            color1 #${theme.base08}
            color2 #${theme.base0B}
            color3 #${theme.base0A}
            color4 #${theme.base0D}
            color5 #${theme.base0E}
            color6 #${theme.base0C}
            color7 #${theme.base05}
            color8 #${theme.base03}
            color9 #${theme.base12}
            color10 #${theme.base14}
            color11 #${theme.base13}
            color12 #${theme.base16}
            color13 #${theme.base17}
            color14 #${theme.base15}
            color15 #${theme.base07}
          '';

          niriConfig = pkgs.writeText "niri.kdl" ''
            spawn-at-startup "${startSession}"
            prefer-no-csd
            hotkey-overlay { skip-at-startup; }
            animations { off; }
            cursor { hide-after-inactive-ms 1000; }
            layout {
              gaps 12
              default-column-width { proportion 0.5; }
              focus-ring {
                width 2
                active-color "#${theme.base08}"
                inactive-color "#${theme.base02}"
              }
            }
            window-rule {
              geometry-corner-radius 10
              clip-to-geometry true
            }
            binds { }
          '';

          # What niri-session does, for a Niri inside cage: give the user's
          # systemd the session's environment and start graphical-session.target,
          # which starts Birdland's units.
          startSession = pkgs.writeShellScript "demo-session" ''
            export -p > /tmp/session-env
            systemctl --user import-environment \
              WAYLAND_DISPLAY NIRI_SOCKET XDG_DATA_DIRS PATH LIBGL_ALWAYS_SOFTWARE
            systemctl --user start demo-session.target
          '';

          demoConfig = pkgs.writeText "birdland.nix" ''
            { inputs, pkgs, ... }:
            {
              imports = [
                inputs.birdland.nixosModules.default
              ];

              programs.birdland = {
                enable = true;
                systemd.enable = true;
                theme.scheme = "${scheme}";

                bullpen.enable = true;
                dugout.enable = true;
                announcer.enable = true;
                jumbotron.enable = true;
                tarp.enable = true;

                lineup = {
                  enable = true;
                  favorites = [
                    "kitty"
                    "org.gnome.Nautilus"
                  ];
                };

                outfield = {
                  enable = true;
                  wallpaper = ./ballpark.png;
                };
              };
            }
          '';
        in
        pkgs.testers.runNixOSTest {
          name = "birdland-screenshots-${variant}";

          nodes.desktop =
            { pkgs, ... }:
            {
              imports = [
                self.nixosModules.default
                graphical
              ];
              users.users.alice = user;
              services = {
                getty.autologinUser = "alice";
                pipewire = {
                  enable = true;
                  pulse.enable = true;
                };
              };
              security.rtkit.enable = true;
              # For the network indicator.
              networking.useNetworkd = true;
              # Niri doesn't draw straight to a screen without a GPU, so it runs
              # as cage's only window, as large as the screen.
              environment = {
                loginShellInit = ''
                  [ "$(tty)" = /dev/tty1 ] &&
                    exec cage -d -- niri --config ${niriConfig} > /tmp/niri.log 2>&1
                '';
                systemPackages = with pkgs; [
                  adwaita-icon-theme
                  bat
                  cage
                  fastfetch
                  gnome-calculator
                  gnome-text-editor
                  hicolor-icon-theme
                  kitty
                  libnotify
                  nautilus
                  niri
                  wireplumber
                ];
              };
              fonts.packages = [ pkgs.jetbrains-mono ];
              systemd.user.targets.demo-session = {
                bindsTo = [ "graphical-session.target" ];
                wants = [ "graphical-session-pre.target" ];
                after = [ "graphical-session-pre.target" ];
              };

              programs.birdland = {
                enable = true;
                systemd.enable = true;
                theme = { inherit scheme; };
                bullpen = {
                  enable = true;
                  clock.format = "h:mm AP";
                  date.format = "ddd MMM d";
                  layout.right = [
                    [
                      "cpu"
                      "memory"
                    ]
                    [
                      "network"
                      "volume"
                      "microphone"
                    ]
                    [
                      "idle-inhibitor"
                      "dnd"
                    ]
                    [
                      "clock"
                      "date"
                    ]
                  ];
                };
                dugout.enable = true;
                lineup = {
                  enable = true;
                  favorites = [
                    "kitty"
                    "org.gnome.Nautilus"
                    "org.gnome.TextEditor"
                    "org.gnome.Calculator"
                  ];
                };
                outfield = {
                  enable = true;
                  inherit wallpaper;
                };
                announcer = {
                  enable = true;
                  timeout = 60;
                };
                jumbotron.enable = true;
                tarp.enable = true;
              };
            };

          nodes.gate = {
            imports = [
              self.nixosModules.default
              graphical
            ];
            users.users.alice = user;
            services.displayManager = {
              sessionPackages = [ pkgs.niri ];
              defaultSession = "niri";
            };
            programs.birdland.gate = {
              enable = true;
              theme = { inherit scheme; };
              inherit wallpaper;
            };
          };

          testScript = ''
            import shlex
            from datetime import timedelta

            def script(command):
                return "su alice -c " + shlex.quote(f". /tmp/session-env; {command}")

            def alice(command):
                return desktop.succeed(script(command)).strip()

            def spawn(command):
                alice(f"niri msg action spawn -- {command}")

            def windows(count):
                desktop.wait_until_succeeds(
                    script(f"test $(niri msg --json windows | grep -o app_id | wc -l) -ge {count}"),
                    timeout=timedelta(seconds=120),
                )

            def shot(machine, name):
                machine.screenshot(name + "-${variant}")

            units = ["announcer", "bullpen", "dugout", "jumbotron", "lineup", "outfield", "tarp"]
            kitty = "kitty --config ${kittyConfig}"

            desktop.start()
            try:
                desktop.wait_for_file("/tmp/session-env", timeout=timedelta(seconds=300))
                for unit in units:
                    desktop.wait_until_succeeds(
                        script(f"systemctl --user is-active {unit}"), timeout=timedelta(seconds=120)
                    )
                # The apps draw a while after their units are up.
                desktop.sleep(30)
                alice("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.6")
                # Niri hides the pointer once it has moved and then rested.
                desktop.send_monitor_command("mouse_move 2000 2000")
                desktop.sleep(5)
                shot(desktop, "outfield")

                spawn(f"{kitty} --title birdland.nix sh -c 'bat --plain --color=always --theme=ansi --paging=never ${demoConfig}; printf \"\\033[?25l\"; sleep infinity'")
                windows(1)
                spawn(f"{kitty} --title fastfetch sh -c 'fastfetch --logo nixos_small --structure Title:Separator:OS:Kernel:WM:Terminal:TerminalFont:Memory:Break:Colors; printf \"\\033[?25l\"; sleep infinity'")
                windows(2)
                alice("niri msg action focus-column-left")
                desktop.sleep(15)
                shot(desktop, "desktop")

                alice("birdland-dugout ipc call dugout toggle")
                desktop.sleep(5)
                desktop.send_chars("te")
                desktop.sleep(5)
                shot(desktop, "dugout")
                alice("birdland-dugout ipc call dugout toggle")
                print("SHOW SAYS", alice("birdland-dugout ipc call dugout show"))
                print("SHOW -- SAYS", alice("birdland-dugout ipc call -- dugout show"))
                alice("birdland-dugout ipc call dugout hide")

                alice("notify-send --app-name=Calculator --icon=org.gnome.Calculator 'Batting average' '27 for 81 is .333.'")
                alice("notify-send --app-name=Files --icon=org.gnome.Nautilus 'Copy finished' '162 photos copied to Pictures.'")
                desktop.sleep(5)
                shot(desktop, "announcer")
                alice("birdland-announcer ipc call announcer dismissAll")
                desktop.sleep(3)

                # Keep changing the volume so the pop-up is up for the shot.
                desktop.execute(script("for i in $(seq 40); do wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.6$((i % 2)); sleep 0.5; done") + " >&2 &")
                desktop.sleep(5)
                shot(desktop, "jumbotron")
                desktop.sleep(20)

                alice("birdland-tarp ipc call tarp lock")
                desktop.wait_until_succeeds(
                    script("birdland-tarp ipc call tarp isSecure") + " | grep -x true", timeout=timedelta(seconds=60)
                )
                desktop.sleep(5)
                shot(desktop, "tarp")
            except Exception:
                desktop.screenshot("failed-${variant}")
                print(desktop.execute("tail -n 60 /tmp/niri.log")[1])
                print(desktop.execute("journalctl -b --no-pager _UID=1000 | tail -n 150")[1])
                raise
            desktop.shutdown()

            gate.start()
            gate.wait_for_unit("greetd.service")
            gate.wait_until_succeeds("pgrep -u greeter -f share/birdland/gate", timeout=timedelta(seconds=120))
            gate.sleep(30)
            shot(gate, "gate")
          '';
        };
    in
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        site-screenshots =
          pkgs.runCommand "birdland-site-screenshots"
            {
              nativeBuildInputs = [
                pkgs.imagemagick
                pkgs.oxipng
              ];
            }
            ''
              mkdir $out
              cp ${
                lib.concatMapStringsSep " " (test: "${test}/*.png") (lib.attrValues (lib.mapAttrs shoot variants))
              } $out/
              chmod -R u+w $out
              # Close-ups of the bar and the dock.
              for variant in ${toString (lib.attrNames variants)}; do
                magick $out/desktop-$variant.png -crop 1280x42+0+0 +repage $out/bullpen-$variant.png
                magick $out/desktop-$variant.png -crop 640x84+320+712 +repage $out/lineup-$variant.png
              done
              oxipng --opt 4 --strip all $out/*.png
            '';
      };
    };
}
