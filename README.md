# White Drift

A daily puzzle game in the White series. Tiles marked 2, 3 and 4 and a few fixed blocks sit on a board. A swipe tilts
the whole board: every tile slides until it stops against the edge, a block or another tile. A group of equal tiles
vanishes when its size equals its number. Clear the board in as few tilts as possible.

Status: phases 1a and 1b built (rules, solver, generator, 40 practice sets, screen and play version). No daily puzzle yet.

- Play version: https://play.white-drift.steefbeest.nl
- Design: `docs/design.md`, decisions in `docs/adr/`, terms in `docs/glossary.md`, rules for code and data in
  `docs/conventions.md`.

## Development

Godot 4.7.2. The shared base White Kit is a git submodule at `addons/white_kit`; clone with submodules:

```bash
git clone --recurse-submodules https://github.com/dm-utils/white-drift.git
# or, after a plain clone:
git submodule update --init
```

Run the tests headless:

```bash
godot --headless --path . --import
godot --headless --path . res://tests/run_tests.tscn
```

Debug screenshots of the scenarios in `tools/shots.txt` (needs xvfb):

```bash
addons/white_kit/tools/shots.sh run . tools/shots.txt build/shots
```

## iOS

TestFlight builds come from the separate `ios-release` repository (`apps/white-drift`): Godot exports the Xcode project
on Linux, a Mac archives, signs and uploads it. The preset is `iOS` in `export_presets.cfg`; bundle id
`nl.steefbeest.whitedrift`.

Regenerate the app icons after a change to `icon.svg`:

```bash
godot --headless --path . -s res://tools/ios_icons.gd
```

## Android

Play builds come from the same `ios-release` repository (Android route, `apps/white-drift`): Godot exports an
unsigned AAB with the preset `Android`, package `nl.steefbeest.whitedrift`; the release job fills in version name and
code and signs outside this repository. No permissions: the game uses no network.

Android test app: CI builds `nl.steefbeest.whitedrift.debug`, label `White Drift test`, as the artifact `android-debug`;
from `develop` it is downloadable at https://play.white-drift.steefbeest.nl/android.apk. It installs next to the Play
app; its local progress stays its own.

Regenerate the launcher icons after a change to `icon.svg`:

```bash
godot --headless --path . -s res://tools/android_icons.gd
```

All rights reserved.
