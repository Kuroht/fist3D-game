# Lanternspire 3: look and feel plan

Milestones 1-13 made the rules, the tower and the story. This plan changes
how the game looks, first. The rules (`sim/`), the tower management and the
story stay as they are.

## The chosen style: HD toon (option D)

The user compared four styles on a concept sheet (pixel chibi, retro pixel,
detailed pixel, HD toon; `tools/blender/concept_sheet.py` renders it) and
chose **HD toon**: smooth, cel-shaded chibi characters (big heads, small
bodies, bright colours, weapons in hand), the JRPG feel without pixels.
We follow the genre's habits; we copy no game's characters, art, UI or names.

- **Characters are 3D models in the game**, toon shaded with an outline
  (`game/characters/`), not pre-rendered sprites: smooth at any size, seen
  from any angle, every animation available.
- **Models:** the free CC0 KayKit packs by Kay Lousberg (Adventurers,
  Skeletons, Character Animations), recoloured and re-equipped per
  character so they read as our cast. Other free packs may be added when
  they help, improved to look more JRPG.
- **Not only humans.** The cast (party, residents, adventurers) mixes in
  other races: beast-folk, elves, dwarves and orc-like folk, from free packs,
  styled to match the chibi toon look. Monsters (skeletons, slimes...) are
  enemies only, never the cast.
- **Manga feel.** Beast-folk show it with animal ears and tails (made in
  Blender, fixed to the head and hip bones so they move with every
  animation); elves get long pointed ears. Faces and hair lean anime:
  big eyes, bold hair shapes, bright colours.
- **Free art only.** Blender (run by scripts) is available for editing
  models and rendering portraits.
- **Scenes and UI** are restyled to match: clean, bright, stylised.

## Milestones

Each one ends as before: tests, screenshots, commit, then wait for you.

| #  | Milestone          | Done when |
|----|--------------------|-----------|
| 15 | Toon party         | Tobin, Maren and Sefa are KayKit chibi models with their own colours and weapons, walking the rooms and fighting with real attack, cast, hit and fall animations |
| 16 | Visual slice       | The cellar and one battle restyled to match: stylised scenery, light, our own clean battle UI, a conversation with a large character portrait |
| 17 | Everyone           | Every monster, resident and adventurer as a toon model |
| 18 | Every room         | The other rooms and the tower screen restyled like the slice |
| 19 | Dungeons           | Branching dungeon floors to explore, monsters that wander and start fights on touch |

The battle rules don't change.
