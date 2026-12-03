<!--
SPDX-FileCopyrightText: 2026 Chris Palmer <chris@red-oxide.org>
SPDX-License-Identifier: GPL-3.0-only
-->

## Theming

Birdland translates [Base24](https://github.com/tinted-theming/base24) color
schemes into QML properties via `twinight`. The generated palette is written to
`modules/theme/Base24Colors.qml` at build time, so the Home Manager module
rebuilds each app with your `theme.scheme` and `font.family`.

A custom theme is an attribute set of `base00`–`base17`, each six hex digits
without a leading `#`. Base16 themes work too; the Base24 extension colors fall
back to Base16 ones. See
[twinight](https://github.com/red-oxide/twinight/blob/master/docs/usage.md#defining-your-own-theme)
for the format.
