# Lanternspire 3: look and feel plan

Milestones 1-13 made the rules, the tower and the story. This plan changes
how the game looks and plays moment to moment. The target is a stylish,
high-contrast JRPG look (the user named Persona as the feel to aim for):
3D characters with toon (cel) shading and bold outlines, dungeons to explore,
flashy turn-based battles and a graphic UI. We follow the genre's habits; we
copy no game's art, UI, names, maps or music.

The rules (`sim/`), the tower management and the story stay as they are.

## What changes

- **Characters are 3D models**, not pixel sprites. They come from the CC0
  Quaternius packs (rigged on one shared skeleton, so one animation library
  drives every human): Universal Base Characters, Modular Character Outfits
  - Fantasy, Universal Animation Library, and LowPoly Animated Monsters.
  `game/characters/` builds them: body, outfit and hair parts, recoloured per
  character, toon shaded with an outline.
- **The pixel rule goes.** The "16 pixels per world unit" look and the
  pixel-art sprites are replaced step by step; rooms are restyled to match
  the toon characters (milestone 19).
- **The UI gets a bolder, graphic style** (milestone 18).

## Milestones

Each one ends as before: tests, screenshots, commit, then wait for you.

| #  | Milestone          | Done when |
|----|--------------------|-----------|
| 14 | Toon characters    | Tobin walks the rooms and fights as an animated 3D toon model, and the Gloop fights as one; the other units keep their sprites for now |
| 15 | Dungeon floors     | Each floor is a branching dungeon: rooms joined north, south, east and west, with dead ends, a chest room, a stairs room and a minimap. Generated from room pieces, so new floors are generated too |
| 16 | Exploring          | Free 3D walking with the camera behind the party; monsters wander the halls and a fight starts on touch; doors, levers and treasure in side rooms |
| 17 | Battle staging     | Battles get their own arena: party and foes facing off, camera cuts per turn, a turn order bar, attack/cast/hurt/KO animations, hit sparks, damage numbers; Tobin's cheats get a full-screen moment |
| 18 | Graphic UI         | Menus, battle commands and the tower screen redrawn in a bold, high-contrast style of our own |
| 19 | Everyone in 3D     | Every hero, monster, resident and adventurer as a toon model; rooms and props restyled to match |

The battle rules don't change: weaknesses, guard breaks and spending
flames for stronger actions are already the genre's core.

## Monsters

The Quaternius monster pack has a slime, a bat, a dragon and a skeleton, each
with idle/walk/attack/death animations. Monsters it doesn't cover will need
another CC0 pack (asked for before adding) or a recoloured stand-in.
