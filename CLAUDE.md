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

**Rules v2** (the redesign, `docs/redesign-plan.md`) adds rules the JS doesn't have.
They live in Godot only and are switched by `GameState.cheats` (on in the game).
With it off, the sim plays the JS rules exactly: the parity tests and
`npm run balance`'s Node comparison turn it off. `sim/cheats.gd` (`Cheats`) holds
Tobin's cheats, each unlocked at a party level; new v2 rules check
`Cheats.has(state, ...)` so the JS rules stay untouched underneath.
Equipment is v2 too: items in `content/data/equipment_list.gd` (`EquipmentList`),
rules in `sim/equipment.gd` (bonuses are zero with cheats off), found in chests
(`Climb.chest_equipment`). `game/party/` holds the stats page (pause menu > Party).
Buildings are v2 too: the list is `content/data/building_list.gd` (`BuildingList`), rules
in `sim/tower/buildings.gd` (plots per floor, building, daily output added to
`Tower.forecast`; a resident who likes the kind of work adds 50%). State is
`GameState.buildings` ("floor:plot" -> id, save version 6).
Sealed areas are v2 too: `content/data/area_list.gd` (`AreaList`, also the ranks v2 adds
above the JS ones), rules in `sim/tower/areas.gd` (`Areas`: rank opens them, `Tower.rank_up`
pays their finds, each adds a plot). Open areas follow from the rank, so the save is unchanged.
The story is v2 too: `content/data/story_list.gd` (`StoryList`) holds the conversations and end
cards for the new premise (Tobin reborn, growing without limit, wanting a quiet life);
`Room._talk` plays them with the cheats on and the JS talks without. v2 adds "awakening"
(after the fight where Tobin learns his second cheat).
Growing the tower is v2 too: `sim/tower/growth.gd` (`Growth`). After the expedition, "Dive
deeper" (phase `"dive"`) fights for a floor on top, generated from its depth (a home theme,
its room, stronger home monsters via `Battle`'s `depth`). Won, it joins the tower
(`GameState.grown_floors`, save version 7). Look floors up with `Growth.floor_at(i)` and
`Growth.floor_count(state)`, not `Content.data().floors`, anywhere the tower is shown.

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
- Signals for UI updates. No giant autoload that holds everything: the one
  game autoload, `game/session.gd` (`Session`), only holds the current
  `GameState` and battle `Rng` between scenes.
- Saves: `SaveCodec`, versioned JSON in `user://`. When the format changes, bump
  `CURRENT_VERSION` and add a migration step; old saves must keep loading.
- Full play with keyboard, mouse and gamepad (use input actions, not raw keys).

## Characters in 3D (milestone 14, `docs/look-and-feel-plan.md`)

The look is moving from pixel sprites to 3D toon characters (cel shading,
bold outlines; the user named Persona as the feel). `game/characters/`:
The user chose the "HD toon" style (smooth cel-shaded chibi models, a
manga/JRPG feel; the cast includes other races: beast-folk, elves... while
monsters are only foes). `CharacterLooks` lists each look (model, KayKit
`palette` swatch recolours, `slim`, `legs`, `face`, `held` items, race
`ears`/`tail`, height, action -> animation; KayKit heroes share a skeleton, so
a look can put one model's head on another's outfit). `ToonCharacter` builds
one: `KayKitPalette` recolours, `BodySlim` thins chunky bodies around their
bones, `LongLegs` lengthens legs, `FaceShape` gives bigger eyes and thin brows
and takes off human ears, `CharacterExtras` fixes items, race parts, eye
shine and blush to bones,
`ToonMaterials` toon shading plus an inverted-hull outline.
It plays actions ("idle", "walk", "ready", "attack", "cast", "hit", "fall").
Tobin (human), Maren (wolf-folk) and Sefa (elf) are KayKit heroes, each with
the weapon their basic move names (Tobin's lantern staff hangs a `HangingPart`).
Foes are Quaternius Ultimate Monsters (`ultimate/<big|blob|flying>/`, with shared
action sets per body type); the Hollow Warden is a KayKit skeleton holding the
Dungeon pack's key. Portraits in the battle HUD are still sprites. A look's `body_shows` keeps the bare parts of the base
body (head, forearms, hands) and `hidden` leaves outfit pieces off. `BattleUnitView` and `Encounter` use a model whenever
`CharacterLooks.has_look(id)`. Models are CC0 KayKit and Quaternius packs, copied by
`npm run models` from the zips in `F:/Assets` (`ASSETS` to change). Godot's
importer drops the `_Loop` suffix from animation names. Blender scripts in
`tools/blender/` run with `node tools/blender.js <script>` (ears and tails:
`character_parts.py`: ears and tails; the style options sheet: `concept_sheet.py`).

## Look: HD-2D (the cellar is the template; being replaced, see above)

Pixel-art sprites in lit 3D dioramas. Every floor's room inherits
`game/world/rooms/room_shell.tscn` (walls, doorway, stairs, fence, player, camera,
fight/chest/arrival markers) and sets its three materials on `Geometry`
(`RoomGeometry`: floor, wall, trim). The room adds its own environment, key light,
warm lights and props under `Props`. Rooms live at
`game/world/rooms/<theme>/<theme>_room.tscn` (the floor's `theme` in the content).
`cellar_room.tscn` is the reference: copy it for new rooms. What every room must have
(`tests/game/test_rooms.gd` checks the starred ones; add new rooms to its `ROOMS`):

- * The `Player` and `DioramaCamera` scenes (FOV 27, 20 degree pitch, depth of
  field that follows the player via `CameraAttributesPractical`).
- * One `WorldEnvironment` with its own `environments/<room>_environment.tres`
  (glow, volumetric fog, SSAO, the room's palette in ambient and fog colours).
- * Exactly one shadowed light: the room's key light and signature light source
  (cellar: daylight through a grate, a `SpotLight3D` with a projector texture).
- A few small warm lights (`wall_lantern.tscn`, `FlickeringLight`), no shadows.
  Tobin carries a warm lantern light of his own.
- * 16 pixels per world unit: sprites are `PixelSprite3D` (pixel_size 1/16);
  environment materials are world-triplanar with `uv1_scale = 16 / texture size`
  (see `game/world/materials/README.md`).
- Sprites use `game/world/sprites/pixel_sprite.gdshader`: Y-billboard, shaded with an
  upward-tilted normal (so overhead lights reach standing sprites), alpha cut, shadows.
- Open front like a diorama, a band of floor in front of an invisible `FrontFence`
  with blurred foreground props, and the camera's `follow_min/max` set so the frame
  never shows past the room.
- Characters are on render layer 2; floor decals use cull mask 1 so they don't
  paint onto sprites.

**Floor maps** (milestone 9): at run time `FloorMap` makes each room a row of
chambers, left to right: the room's own scene is chamber 0 (arrival), then one
chamber per fight, then the chest and stairs. `MapGate` arches join them; rubble
blocks the way out of a fight's chamber until it is won. `ChamberDressing`
furnishes the added chambers per theme, mostly with Kenney models (CC0) through
`KenneyProp`, which scales them (2.5x) and re-skins them with
`kenney_pixel.gdshader` (muted colours, a 16 px/unit grain). The tower screen
still shows chamber 0.

## The climb

`sim/climb.gd` holds the climb's rules, taken from the loop in `reference/balance.js`
(the balance bot now climbs through it, and still matches the JS exactly):
a full rest on arriving at each floor, Sefa joins on floor 2, fights in order,
a loss means a full rest and a retry, the chest pays out after the fights,
beating the Warden claims the tower. `Room` (`game/world/rooms/room.gd`) shows the
next fight as an `Encounter`, the `Chest` and the stairs, and plays the floor's
conversations (`arrival_talk`, `last_fight_talk`, `cleared_talk`) in a `DialogueBox`.
`Session` autosaves to `user://save.json`; the title screen is the main scene.
The save also keeps where the explorer stood (`explore_spot`, save version 3), so
Continue puts them back there; a new floor starts at its `Arrival` marker.

## The tower (`game/tower/`)

Beating the Warden runs `Tower.claim` and the "Run the tower" card; from then on
(`phase == "manage"`) `Session` opens `tower_screen.tscn` instead of a room.
`TowerScreen` shows one floor's room with `Room.tower_mode = true`: no explorer,
a wide camera, and `FloorLife` (the use prop, residents and adventurers as
`Wanderer`s; residents with no floor wait in the core). `hud/` is one script per
part (`ResourceBar`, `FloorPanel`, `ForecastPanel`, and the `TowerCard` pop-ups
`UsePicker`, `BuildPanel`, `ResidentPanel`, `DayPopUps`). Plot `i` stands in chamber `i+1`
(`FloorMap.plot_position`), drawn by `BuildingLook`; the build card pans the camera there.
Sealed areas are chambers past the stairs: dark, behind rubble, with a sign until their
rank. A/D (move_left/right) pan along the map; `RankUpCard` lists what a rank opened. Panels call `Tower` directly, then
the screen saves and redraws. `TowerBot` (`sim/bot/`) is the balance bot's way of
running the tower, shared by `tools/balance.gd` and `--tower --days=N`.

## The expedition

`Set out` on the tower screen calls `Climb.set_out`: phase `"expedition"`, and
`floor_index`/`fight_index` now count the expedition's floors. The same `Climb`
functions run it (`Climb.floors(state)` picks the tower), with three differences
taken from balance.js: the bell tolls (`Climb.bell_tolls` -> `Battle`), a loss
ends the attempt and sends the party home (`lose_fight` returns false), and
winning sets `won` instead of claiming. Expedition chests are kept in
`expedition_chests` (save version 2). All three floors share
`rooms/drowned/drowned_room.tscn` (`expedition_room = true`; nodes in the group
`only_on_floor_N` show on floor N only). Room talks: `last_fight_talk` and
`cleared_talk` play around the tower's final fight (`Climb.is_final_fight`).

## Battles (`game/battle/`)

Fights are staged inside the room, no separate battle map. Walking into an
`Encounter` (`game/world/rooms/encounter.gd`) makes the `Room` hide the explorer,
add a `BattleStage` at its `BattleSpot` marker and point the camera at it.

- `battle_stage.gd` runs the loop: `Battle.advance()`, then `foe_act()` or the
  player's choice from `BattleHud.choose_action()`, then `act()`.
- `battle_event_player.gd` turns each `BattleEvent` into animation; the HUD guesses
  bars during the animation, then `sync()` shows the sim's real numbers.
- `hud/` is one small script per part (turn order, foe tags, menu, target
  prompt, flames, party, result). `TargetRules` decides what the menu offers;
  the sim still has the final say.
- Losing rests the party fully and the fight starts again (the climb's rule).

## Polish (`game/audio/`, `game/settings/`, `game/ui/`)

- `Audio` (autoload) plays music by place (crossfading) and sound effects by name;
  every button blips on its own. Music and Sound buses. Headless runs stay silent.
  Sounds are WAVs in `game/audio/` made by `npm run sounds`; swap by replacing a file.
- `Settings` (volumes, fullscreen, text speed) live in `user://settings.cfg`, apart
  from the save. `SettingsPanel` is used by the title and the `PauseMenu` (Esc / Start),
  which rooms and the tower screen add as their first child (pop-ups see Esc first).
- The look follows the browser prototype: `game/ui/game_theme.tres` (plum panels,
  rose accents, warm ink text, Alegreya Sans) is the project theme; titles use
  Grenze Gotisch via `BattleIcons.make_title`; panels are framed with Kenney's Fantasy UI
  Borders (CC0, tinted by `tools/art/ui_frames.gd`), pop-ups use the `CardPanel` variation; rooms are warm and bright.
  Heroes and adventurers are drawn by `tools/art/hero_art.gd` (24x36 frames, shaded,
  each hero with their own gear). In battle, `HeroTag`
  names each hero overhead and the party panel shows their faces.
- `InputDevice` (autoload) knows whether the keyboard or a gamepad was used last;
  `InputPrompts` names an action's key or button from the Input Map; `PromptBar`
  shows hints. Use these instead of writing key names into text.

## Art, names, credits

Placeholder art is drawn by `tools/make_placeholder_art.gd` into `game/art/` at the
right size and density; swap it by replacing a PNG with one of the same size.
Textures import lossless with mipmaps (`importer_defaults` in `project.godot`). Ask before adding any asset pack (prefer CC0) and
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
| `npm run art`                    | Draws missing placeholder art (`-- --force` redraws all)  |
| `npm run sounds`                 | Makes missing placeholder sounds and music (`-- --force` remakes all) |
| `npm run golden`                 | Re-records `tests/golden/*.json` from the JS reference     |
| `npm run balance`                | Runs the balance bot in Node and Godot, compares win rates; then rules v2 next to them |
| `npm run game`                   | Starts the game                                             |
| `npm run models`                 | Copies the Quaternius character models from the pack zips |
| `npm run export`                 | Builds `builds/windows/Lanternspire.exe` (needs Godot's export templates) |
| `npm run screenshot -- name.png` | Starts the game, saves `screenshots/name.png`, quits       |
|   `... --hold=move_left --frames=90` | Holds input actions first (to check walking)          |
|   `... --start-battle --autoplay`  | Starts the room's first fight; the bot plays the party   |
|   `... --seed=3 --party-hp=0.05 --tonics=0` | Repeatable fights; a weak party (to see defeat) |
|   `... --floor=3 --skip-talk`     | Starts on a floor (the bot plays the floors before it); no conversations |
|   `... --chamber=2`              | Starts in that chamber of the floor map (with `--tower`: looks at it) |
|   `... --tower --days=4 --floor=2` | Skips to running the tower (the bot runs it 4 days); shows floor 2 |
|   `... --open=uses`              | With `--tower`: opens a pop-up (`uses`, `build`, `build-plot`, `rank-up`, `dive`, `residents`, `end-day`, `event`, `set-out`) |
|   `... --open=pause` / `--open=settings` / `--open=party` / `--gamepad` | Opens the pause menu, settings or the stats page; shows gamepad prompts |
|   `... --dive --days=12` / `--tower --grown=2` | Dives for the next new floor / shows a tower with 2 grown floors (expedition won) |
|   `... --expedition --floor=3 --days=18` | Starts on an expedition floor (the bot runs the tower N days, default 10) |

Headless runs need the class cache, so the scripts run `--import` first.
New test files must be added to `TEST_FILES` in `tests/run_tests.gd`.

## Workflow

One milestone at a time. At the end of each: `npm test`, take a screenshot and
look at it, commit, tell the user what to try, then stop and wait.

1. Rules (done)  2. One good-looking room (done)  3. One full battle (done)  4. The climb (done)  5. The tower (done)  6. The expedition (done)
7. Polish (done)

The redesign (`docs/redesign-plan.md`): 8. Rules v2 (done)  9. Floor maps (done)  10. Building (done)
11. Rank opens floors (done)  12. The story (done)  13. Growing the tower (done)

The look (`docs/look-and-feel-plan.md`): 14. Toon characters (done)  15. Toon party (done)
16. Visual slice  17. Everyone  18. Every room  19. Dungeons
