# SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
# SPDX-License-Identifier: GPL-3.0-only

set dotenv-load := false

# tack comes from the dev shell (pinned in .tack/pins.toml), entered unless
# already in it
dev := if env("IN_NIX_SHELL", "") == "" { "nix develop --command " } else { "" }
tack := dev + "tack"

# List available recipes
default:
    @just --list

# Build the Birdland suite package
build:
    nix build .#birdland

# Run the Bullpen status bar
run-bullpen:
    nix run .#bullpen

# Run the Dugout app launcher (starts hidden)
run-dugout:
    nix run .#dugout

# Toggle a running Dugout
toggle-dugout:
    nix run .#dugout -- ipc call dugout toggle

# Run the Lineup favorite apps dock (e.g. LINEUP_FAVORITES=firefox,foot just run-lineup)
run-lineup:
    nix run .#lineup

# Run the Outfield wallpapers (e.g. OUTFIELD_WALLPAPER=~/Pictures/Wallpapers just run-outfield)
run-outfield:
    nix run .#outfield

# Show the next wallpaper in a running Outfield
next-wallpaper:
    nix run .#outfield -- ipc call outfield next

# Run the Announcer notification popups (stop other notification daemons first)
run-announcer:
    nix run .#announcer

# Send a test notification to a running Announcer
test-notification:
    notify-send -a Birdland "Batter up" "Announcer is working"

# Run the Jumbotron volume and brightness pop-ups
run-jumbotron:
    nix run .#jumbotron

# Run the Tarp lock screen in the background (it does not lock by itself)
run-tarp:
    nix run .#tarp

# Lock the screen with a running Tarp
lock:
    nix run .#tarp -- ipc call tarp lock

# Check flake outputs and evaluation
check:
    nix flake check

# Format Nix and other configured files
fmt:
    nix fmt

# Check formatting without modifying files (the flake's treefmt check, run on a copy)
fmt-check:
    nix build --no-link ".#checks.$(nix eval --impure --raw --expr builtins.currentSystem).treefmt"

# Update every tack pin (.tack/pins.toml)
update:
    {{ tack }} update

# Update specific pins, e.g. `just update-input nixpkgs quickshell`
update-input +inputs:
    {{ tack }} update {{ inputs }}

# Enter the development shell
dev:
    nix develop

# Build and check
verify: fmt-check check build

# Remove local Nix build artifacts
clean:
    rm -f result result-*
    rm -rf site/public

# The website (site/, birdland.red-oxide.org) builds with the Zola in the
# `site` dev shell; CI checks it is the version Cloudflare Pages builds with.
zola := "nix develop .#site --command zola --root site"

# Serve the website at http://127.0.0.1:1111, rebuilding on changes
site-serve:
    git submodule update --init site/themes/rivet
    {{ zola }} serve

# Build the website into site/public
site-build:
    git submodule update --init site/themes/rivet
    {{ zola }} build

# Pull the newest rivet into site/themes/rivet (commit the result)
site-update-rivet:
    git submodule update --init --remote site/themes/rivet

# Take the website's screenshots again, in a NixOS VM (needs KVM)
site-screenshots:
    nix build .#site-screenshots
    install -m644 -Dt site/static/screenshots result/*.png
