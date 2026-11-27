# CLAUDE.md: Simple Android FPS (Godot 4)

## Project

- Goal: a small mobile FPS with one arena, one hitscan weapon, one enemy type, waves, score, and game over/restart.
- Target: Android, including low-end phones. Desktop is only for fast testing.
- Engine: Godot 4, standard build, GDScript only (no C#/.NET).
- Renderer: **Compatibility**, for the widest Android device support.
- Dev machine: Fedora Linux.
- Owner: Ambrose. He is learning Godot, so explain new concepts plainly as you introduce them.

## Working rules

- Work in small steps: one feature per step, then stop so Ambrose can test and give feedback.
- After each step, give 2 to 5 lines covering what changed, why, and exactly how to test it.
- Don't start the next milestone without Ambrose's OK.
- Don't add features outside the milestones. Suggest them under "Ideas" at the bottom instead.
- Ask before you:
  - use `sudo` or install system packages
  - delete files
  - change project-wide settings
  - add addons
  - upgrade Godot
- Use GDScript with static types everywhere (`var speed: float = 5.0`) and snake_case names, with one script per scene root.
- Never edit anything inside `.godot/`. Keep hand edits to `.tscn` files minimal, and run the import check afterwards.
- Assets must be CC0 or made by Ambrose (for example, Kenney.nl). Record each asset's source and license in `assets/CREDITS.md`.
- Commit after every working step with a clear message.

## Setup (run once; check first, install only if missing)

### 1. Godot editor

Check with `godot --version`. If it's missing:

```bash
TAG=$(curl -s https://api.github.com/repos/godotengine/godot/releases/latest | grep -Po '"tag_name": "\K[^"]+')  # e.g. 4.x-stable
cd /tmp
curl -LO "https://github.com/godotengine/godot/releases/download/$TAG/Godot_v${TAG}_linux.x86_64.zip"
unzip -o "Godot_v${TAG}_linux.x86_64.zip"
mkdir -p ~/.local/bin
mv "Godot_v${TAG}_linux.x86_64" ~/.local/bin/godot && chmod +x ~/.local/bin/godot
```

Make sure `~/.local/bin` is on PATH, then record the version under "Pinned version" below.

### 2. Export templates (must match the editor version exactly)

```bash
curl -LO "https://github.com/godotengine/godot/releases/download/$TAG/Godot_v${TAG}_export_templates.tpz"
unzip -o "Godot_v${TAG}_export_templates.tpz"   # creates templates/
DIR=~/.local/share/godot/export_templates/${TAG/-/.}   # e.g. 4.x.stable
mkdir -p "$DIR" && cp templates/* "$DIR"/
```

### 3. Android toolchain

- **JDK:** check with `java -version`. Use the JDK version that Godot's "Exporting for Android" docs list for the pinned Godot version (17 for most of Godot 4). On Fedora: `sudo dnf install java-17-openjdk-devel` (ask first). If dnf doesn't have it, use Eclipse Temurin 17.
- **Android SDK** goes in `~/Android/Sdk`. Check for `~/Android/Sdk/platform-tools/adb`. If it's missing:
  1. Get the "command line tools only" zip from developer.android.com/studio.
  2. Unzip it to `~/Android/Sdk/cmdline-tools/latest/`.
  3. Run:
     ```bash
     SDK=$HOME/Android/Sdk
     $SDK/cmdline-tools/latest/bin/sdkmanager --sdk_root=$SDK "platform-tools" "build-tools;<ver>" "platforms;android-<api>"
     yes | $SDK/cmdline-tools/latest/bin/sdkmanager --sdk_root=$SDK --licenses
     ```
     Take `<ver>` and `<api>` from Godot's Android export docs for the pinned version.
- **Debug keystore** (skip if `~/.android/debug.keystore` already exists):
  ```bash
  mkdir -p ~/.android
  keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android \
    -keystore ~/.android/debug.keystore -storepass android \
    -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
  ```
- **Point Godot at the tools:** in Editor Settings > Export > Android, set:
  - Android SDK path
  - Java SDK path
  - debug keystore, with user `androiddebugkey` and password `android`

  These settings live in `~/.config/godot/editor_settings-4*.tres`.

- **Phone:** turn on Developer options and USB debugging. `adb devices` should then list the phone.

### 4. Project

- If there's no `project.godot`, create the project with the Compatibility renderer.
- Ask Ambrose to add an Android export preset named exactly `Android` (Project > Export). This writes `export_presets.cfg`.
- `.gitignore` should contain `.godot/`, `build/` and `*.keystore`. Do commit the `*.import` and `*.uid` files.
- Testing addon: GUT (Godot Unit Test), placed in `addons/gut/`. Use the release that matches the pinned Godot version, and ask before installing.

## Structure

```
project.godot
scenes/    main.tscn, player.tscn, enemy.tscn, ui/
scripts/   one .gd per scene, same name
assets/    models/ audio/ textures/ CREDITS.md
tests/     test_*.gd (GUT)
build/     exported APKs (git-ignored)
```

- Collision layers: 1 = world, 2 = player, 3 = enemies.
- Input actions:
  - movement: `move_forward`, `move_back`, `move_left`, `move_right`
  - actions: `jump`, `fire`
  - Desktop keys and touch controls both feed these same actions.

## Milestones (in order, one at a time)

1. **Player:** a CharacterBody3D with WASD movement, mouse look, gravity and jump.
2. **Shooting:** a hitscan ray from screen center (RayCast3D), with fire rate, muzzle flash and hit effect.
3. **Enemy:** chases the player using NavigationAgent3D, has health, takes damage and dies.
4. **Game loop:** wave spawner, player health, score, game over and restart.
5. **Touch controls:**
   - left virtual stick to move
   - drag on the right side of the screen to aim
   - fire button
   - aim sensitivity setting
   - light aim assist
6. **Android:** export to a low-end phone and do a performance pass (target 60 fps, accept a stable 30).

## Dev loop (every change)

1. Make the smallest change that moves the current milestone forward.
2. **Import and parse check.** The output must contain no `SCRIPT ERROR`, `Parse Error` or `ERROR` lines:
   `godot --headless --path . --import`
3. **Unit tests.** Test logic (damage, waves, score, state changes), not feel:
   `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
4. **Smoke run.** This catches runtime errors in the first few seconds:
   `godot --headless --path . --quit-after 300`
5. **Hand off to Ambrose.** He runs `godot --path .` (or F5 in the editor) and judges how it feels. You can't judge feel or fun, so ask concrete questions: is movement too fast? Is aim too sensitive? Do hits feel clear?
6. **On device** (milestones 5 and 6, or whenever asked):
   ```bash
   mkdir -p build
   godot --headless --path . --export-debug "Android" build/fps-debug.apk
   adb install -r build/fps-debug.apk
   adb logcat -s godot
   ```
7. Commit.

## When something breaks

- Read the full error output before touching code. Fix the root cause rather than stacking workarounds.
- If two attempts fail, stop and explain the problem and the options to Ambrose.
- Many answers online are for Godot 3. Use only Godot 4 APIs for the pinned version:
  - `CharacterBody3D`, not `KinematicBody`
  - `await`, not `yield`
  - `@export`, not `export`

## Mobile performance rules

- Low-poly models, few dynamic lights, and no real-time shadows to start with.
- Pool bullets' hit effects and enemies instead of creating new ones every time.
- Keep textures small and the APK small, since players may be on slow, costly data.

## Pinned version

- Godot: 4.7.2.stable (Fedora dnf package `godot-4.7.2-1.fc43`, at /usr/bin/godot). Export templates: official 4.7.2-stable.
- JDK: Temurin 17.0.20 (sdkman). GUT: 9.7.1.

## Ideas (not in scope yet)

-
