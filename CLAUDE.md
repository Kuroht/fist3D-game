# Lanternspire

A single-player PC game in **Godot 4.8** with **typed GDScript**: a turn-based
RPG that turns into a tower management game. This file replaces the global
React/Expo rules for this project. The general habits still apply: comment
the "why", keep files and functions small, use clear full-word names, add no
libraries without asking, and touch only what the task needs.

## Design rules (decide every design question with these)

1. **Each half needs the other.** Management makes the party stronger; combat unlocks things to manage.
2. **The hero always fights.** Party level caps tower rank.
3. **Other towers are places to conquer.** They never raid the player.

## Source of truth

`reference/data.js` (content), `reference/sim.js` (rules) and
`reference/balance.js` (balance bot) are the source of truth. **Port them, don't
redesign them.** If a rule looks wrong, tell the user instead of changing it.
JS names are noted in brackets in comments, e.g. `shatter_turns  # [shat]`.

## Layers (never break these)

| Folder     | What                                                  | May use              |
|------------|-------------------------------------------------------|----------------------|
| `content/` | `Resource` classes (`defs/`) and data files (`data/`) | nothing              |
| `sim/`     | Pure rules: `RefCounted` classes, no nodes, seeded `Rng` | `content/`        |
| `game/`    | Scenes, UI, effects                                   | `sim/`, `content/`   |
| `tests/`   | Headless tests and golden files                       | everything           |
| `tools/`   | Build scripts, balance bot, Node helpers              | everything           |

- `sim/` never references `game/` and never creates nodes.
- The battle returns lists of `BattleEvent`; scenes play them back as animation.
- All randomness in `sim/` goes through `Rng` (mulberry32, same as the JS).
- `sim/js_math.gd` copies JavaScript rounding (`round_half_up`) and stable sorting.
  Use them wherever sim.js uses `Math.round` or `sort`, or parity breaks.
- Static types everywhere (`untyped_declaration` is an error in project settings).
  Type loop variables too: `for unit: Unit in units:`.
- Signals for UI updates. No giant autoload that holds everything.
- Saves: `SaveCodec`, versioned JSON in `user://`. When the format changes, bump
  `CURRENT_VERSION` and add a migration step; old saves must keep loading.
- Full play with keyboard, mouse and gamepad (use input actions, not raw keys).

## Look (from milestone 2)

HD-2D: pixel-art `Sprite3D` characters in lit 3D dioramas. Forward+, camera FOV
25-30 and ~20 degree pitch, 16 pixels per world unit everywhere, nearest filtering,
Y-billboard, alpha cut, shaded. Depth of field via `CameraAttributesPractical`.
`WorldEnvironment` with glow, volumetric fog, SSAO. One shadowed key light per
room, a few warm small lights, one palette and signature light per floor.

## Art, names, credits

Placeholder sprites are generated at the right size and density so they can be
swapped by replacing files. Ask before adding any asset pack (prefer CC0) and
record it in `CREDITS.md`. Don't copy characters, names, art, UI or music from
any existing game, manga or anime.

## Commands

Godot lives at `F:\Godot_v4.8\Godot_v4.8-stable_win64_console.exe` (the console
build prints to the terminal). Set the `GODOT` environment variable to use
another one. All commands run from the project folder:

| Command                          | Does                                                        |
|----------------------------------|-------------------------------------------------------------|
| `npm test`                       | Imports the project, runs all headless tests               |
| `npm run content`                | Rebuilds `content/data/*.tres` from `reference/data.js`    |
| `npm run golden`                 | Re-records `tests/golden/*.json` from the JS reference     |
| `npm run balance`                | Runs the balance bot in Node and Godot, compares win rates |
| `npm run game`                   | Starts the game                                             |
| `npm run screenshot -- name.png` | Starts the game, saves `screenshots/name.png`, quits       |

Headless runs need the class cache, so the scripts run `--import` first.
New test files must be added to `TEST_FILES` in `tests/run_tests.gd`.

## Workflow

One milestone at a time. At the end of each: `npm test`, take a screenshot and
look at it, commit, tell the user what to try, then stop and wait.

1. Rules (done)  2. One good-looking room  3. One full battle  4. The climb
5. The tower  6. The expedition  7. Polish
