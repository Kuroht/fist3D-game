# Lanternspire 3: look and feel plan

Milestones 1-13 made the rules, the tower and the story. This plan changes
how the game looks, first. The target is the HD-2D JRPG look the user showed
in reference screenshots: detailed pixel-art characters with big heads and
lots of animation, standing in rich, lit 3D scenes (real textures, plants,
light shafts, mist, strong blur at the frame's edges), a clean translucent
battle UI, and large portraits in conversations. We follow the genre's
habits; we copy no game's art, UI, names, maps or music.

The rules (`sim/`), the tower management and the story stay as they are.

## Free art only

The user chose free art only. No free pack offers a matching cast of
detailed, animated battle sprites, so we make our own from 3D:

- **Characters:** the CC0 Quaternius models (bodies, outfits, hair, the
  animation library, monsters) are edited and rendered in **Blender**, run by
  scripts from the command line: big-head proportions, recoloured outfits,
  weapons in hand, then rendered as pixel art (fixed palette, flat light
  bands, a clean outline from the model's edges), about 70 px tall, with
  idle, walk, attack, cast, hurt, fall and victory animations.
- **Portraits:** close-up renders of the same models with painterly toon shading.
- **Scenes:** CC0 textures from Poly Haven and plants and rocks from the
  Quaternius Stylized Nature MegaKit (each to be approved before adding).

It will look like good pixel art made from 3D, not hand-drawn pixel art.

Milestone 14 (Tobin, Maren, Sefa and the Gloop as 3D toon models) becomes the
source for the sprites; in the game they go back to being sprites.

## Milestones

Each one ends as before: tests, screenshots, commit, then wait for you.

| #  | Milestone          | Done when |
|----|--------------------|-----------|
| 15 | Sprite pipeline    | A Blender script turns a character look into a pixel-art sprite sheet and a portrait; Tobin, Maren, Sefa and the Gloop are in the game as the new sprites |
| 16 | Visual slice       | The cellar and one battle at the target quality: new textures and plants, light shafts, mist, edge blur; the battle in our own translucent UI (turn order on top, commands on the right, party cards at the bottom); one conversation with a large portrait |
| 17 | Everyone           | Every hero, monster, resident and adventurer as new sprites |
| 18 | Every room         | The other rooms and the tower screen restyled like the slice |
| 19 | Dungeons           | Branching dungeon floors to explore, monsters that wander and start fights on touch |

The battle rules don't change.
