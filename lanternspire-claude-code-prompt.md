# Prompt for Claude Code: Lanternspire (Godot)

Before you paste this:

1. Install the latest stable Godot 4 (the standard build, not .NET) and make sure `godot --version` works in your terminal.
2. Make an empty folder with a `reference` folder inside it, and put `data.js`, `sim.js` and `balance.js` in there.
3. Open Claude Code in that folder and paste everything below the line.

---

You are building **Lanternspire**, a single-player PC game in Godot 4 with typed GDScript. I'm a web developer and new to Godot, so explain Godot-specific choices in a sentence when you make them.

## The game

A turn-based RPG that turns into a tower management game. You climb a tower floor by floor, beat its guardian, and become its owner. The floors you fought through become the floors you run. Then you lead expeditions to conquer other towers, and each one you win joins your network.

Three rules decide any design question:

1. **Each half needs the other.** Management makes the party stronger (gear, levels, tonics, recruited monsters). Combat unlocks things to manage (floors, monster species, guardians).
2. **The hero always fights.** The party's level caps the tower's rank, so nobody wins by sitting in menus.
3. **Other towers are places to conquer.** They never raid the player.

## Reference files

`reference/data.js` holds all the content and `reference/sim.js` all the rules, tested and balanced. `reference/balance.js` is the bot that plays full runs. They are the source of truth for numbers and behaviour. Read all three before you write anything. Port them, don't redesign them. If you think a rule is wrong, tell me instead of changing it.

## Look: HD-2D

Pixel-art sprites standing in a small, lit 3D diorama, in the spirit of modern HD-2D JRPGs.

- Forward+ renderer. Camera at a low field of view (25 to 30) and a pitch of about 20 degrees, so scenes look like miniatures.
- Characters are `Sprite3D`: nearest filtering, shaded, billboarded on the Y axis only, alpha cut on so they sort correctly and cast shadows.
- One pixel density everywhere: 16 pixels per world unit, for sprites and for environment textures.
- Depth of field through `CameraAttributesPractical`, focused on the party, with the foreground and background blurred.
- `WorldEnvironment` with glow, volumetric fog and SSAO. One shadowed key light per room, plus a few small warm lights such as lanterns and fires.
- Every floor gets its own palette and one signature light source.

## Combat

- Turn-based, with the turn order always visible. Three heroes plus one recruited monster.
- Enemies have **guard** pips and hidden weaknesses. Each weak hit removes a pip. At zero the enemy **shatters**: it loses its turns and takes extra damage.
- The party shares one pool of **flames** (maximum 6). A hero who spends none adds one. Spending up to three on an action adds hits or power.
- Bosses act twice a round and show their big attack a turn early. Shattering them cancels it.
- Each tower has its own rule. In the second one, a bell tolls every third round and hurts anyone who isn't defending.

## Management

- One turn is one day. Show a forecast of tomorrow's results before the player commits.
- Each floor gets one use: monster den, town, garden, school or forge. There are more uses than floors, and each floor is naturally good at one, so every choice costs something.
- Danger brings adventurers until it passes comfort, then scares them off.
- Monsters are summoned with essence, posted to floors or taken into the party, and evolve with time.

## Code rules

- Keep three layers apart: `content/` (custom `Resource` files), `sim/` (pure logic, `RefCounted` classes, no nodes, seeded random numbers) and `game/` (scenes, UI, effects). `sim/` must never reference `game/`.
- The battle returns a list of events and the scene plays them back as animation. Keep that design from `sim.js`.
- Static types everywhere. Signals for UI updates. No giant autoload that holds everything.
- Save to `user://` as versioned JSON, and keep old saves loading.
- Full play with keyboard, mouse and gamepad.
- Put these rules, the folder layout and the commands to run and test in `CLAUDE.md`.

## Art and names

- Use simple placeholder sprites that you generate, at the right size and pixel density, so I can swap them by replacing files.
- If a free asset pack would help, give me its name, link and licence and wait for my yes. Prefer CC0. Keep a `CREDITS.md`.
- Keep the characters and names in the reference files. Don't copy characters, names, art, UI or music from any existing game, manga or anime.

## How to work

Do one milestone at a time. At the end of each one, run the tests, take a screenshot of the running game and look at it, commit, tell me what to try, then stop and wait for me.

1. **Rules.** Project setup, content resources, the `sim/` port and headless tests. Port the balance bot too, and show me its win rates beside the output of `node reference/balance.js`. They should be within 5 points of each other.
2. **One good-looking room.** The first floor as a diorama, with the hero walking around in it. Get the lighting, depth of field and pixel density right here, because every other room copies it.
3. **One full battle.** The first fight from start to finish: turn order, weaknesses, flames, shatter, hit effects, win and lose.
4. **The climb.** All five floors, chests, dialogue, Sefa joining, the boss.
5. **The tower.** The claim scene, then the same rooms in management mode, with residents and adventurers walking around in them.
6. **The expedition.** The second tower with its bell rule, its boss and the ending.
7. **Polish.** Sound, settings, controller prompts, a title screen and a Windows export.

Start by reading the reference files. Then give me a short plan for milestone 1 and any questions that would change it. Don't write code until I answer.

---

## If you pick Unreal instead

Change the first sentence to "in Unreal Engine 5 with C++ for the rules and Blueprints for scenes and UI". In the look section, use Paper2D or Paper ZD sprites on lit masked materials, and a post-process volume for the depth of field and bloom. Replace `Resource` with Data Assets and `RefCounted` with plain C++ structs, and set up the Unreal MCP connection first so Claude Code can work in the open editor. The rest stays the same.
