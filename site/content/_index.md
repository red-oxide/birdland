+++
title = "Birdland"
description = "A desktop shell for the Niri compositor, built with Quickshell and set up from NixOS or Home Manager."
+++

<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

A desktop shell for the [Niri](https://github.com/YaLTeR/niri) compositor, built
with [Quickshell](https://github.com/outfoxxed/quickshell) and set up entirely
from your NixOS or Home Manager configuration. Use all of it, or only the parts
you want.

{{ <screenshot name="desktop" alt="A Niri desktop with Birdland: a bar along the top, two terminals and a dock" caption="Bullpen along the top, Lineup along the bottom, and Outfield's wallpaper behind." /> }}

> [!NOTE]
> Birdland is in its early days. Expect rough edges, and options and behavior
> that may change between versions.

## The lineup card

Eight apps, each with one job and its own switch:

| App | What it does |
| ------------------------------------- | --------------------------------------------------------- |
| [Bullpen](@/guide/bar.md) | Status bar, on any edge of every monitor |
| [Dugout](@/guide/launcher.md) | App launcher |
| [Lineup](@/guide/launcher.md#lineup) | Dock of favorite and running apps |
| [Outfield](@/guide/look.md#wallpaper) | Wallpapers: an image, or a folder that rotates |
| [Announcer](@/guide/pop-ups.md) | Notifications |
| [Jumbotron](@/guide/pop-ups.md#volume-and-brightness) | Pop-ups for volume, microphone and brightness |
| [Tarp](@/guide/lock-screen.md) | Lock screen, on idle, before sleep or from a key |
| [Gate](@/guide/login-screen.md) | Login screen for greetd |

They share one theme and font. The colors come from
[twinight](https://github.com/red-oxide/twinight): pick a bundled scheme or
bring your own Base16 or Base24 one.

## Get started

The [guide](@/guide/_index.md) goes from adding the flake to a full desktop,
starting with [installing Birdland](@/guide/install.md). The
[reference](@/reference/_index.md) has every option and the commands each app
answers.

The source is at
[github.com/red-oxide/birdland](https://github.com/red-oxide/birdland).
