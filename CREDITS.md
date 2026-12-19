# Credits

## Code and design

Lanternspire. Rules and content from `reference/`.

## Art

All sprites and textures are placeholders drawn by `tools/make_placeholder_art.gd`.
The window frames come from one outside pack (below).

## UI frames

- **Fantasy UI Borders** by Kenney (www.kenney.nl), CC0. Two designs (006, 014)
  are in `game/art/ui/frames/kenney/` with the pack's licence; `tools/art/ui_frames.gd`
  tints them into the game's window frames. https://kenney.nl/assets/fantasy-ui-borders

## 3D models

- **Mini Dungeon** by Kenney (www.kenney.nl), CC0: barrels, columns, banners,
  rocks, mine supports, tables, weapons and more.
  https://kenney.nl/assets/mini-dungeon
- **Modular Dungeon Kit** by Kenney (www.kenney.nl), CC0: the stone archways
  between chambers. https://kenney.nl/assets/modular-dungeon-kit

The models used are in `game/art/models/kenney/` with each pack's licence.

## Characters (3D)

The heroes are KayKit models by Kay Lousberg (www.kaylousberg.com), CC0,
recoloured, slimmed and given new faces, weapons and race parts (ears, tails
and Tobin's lantern we modelled in Blender, `tools/blender/character_parts.py`). Copied into
`game/art/models/kaykit/` by `npm run models`, with the packs' licences.

- **KayKit Character Pack: Adventurers** (Free 2.0): heroes, weapons, shields.
  https://kaylousberg.itch.io/kaykit-adventurers
- **KayKit Character Animations** (Free 1.1): the heroes' animations.
  https://kaylousberg.itch.io/kaykit-character-animations
- **KayKit Character Pack: Skeletons** (Free 1.1): the Hollow Warden.
  https://kaylousberg.itch.io/kaykit-skeletons
- **KayKit Dungeon Pack** (Free 1.1): the Warden's iron key.
  https://kaylousberg.itch.io/kaykit-dungeon-remastered

The rest are by Quaternius (quaternius.com), CC0. Copied from the pack zips into
`game/art/models/quaternius/` by `npm run models`, with the packs' licences;
`game/characters/` builds, toon-shades and animates them.

- **Universal Base Characters** (Standard): bodies and hairstyles.
  https://quaternius.itch.io/universal-base-characters
- **Modular Character Outfits - Fantasy** (Standard): peasant and ranger outfits.
  https://quaternius.itch.io/modular-character-outfits-fantasy
- **Universal Animation Library** (Standard): the human animations.
  https://quaternius.itch.io/universal-animation-library
- **LowPoly Animated Monsters**: slime, bat, dragon, skeleton.
  https://quaternius.itch.io/lowpoly-animated-monsters
- **Ultimate Monsters**: the foes (Gloop, Capling, Pagewing, Cinder imp,
  Drownling, Chimer, the Tidebell).
  https://quaternius.com/packs/ultimatemonsters.html
`game/world/props/kenney_pixel.gdshader` re-skins them to match the pixel art.

## Sound and music

All placeholder, made by `tools/make_placeholder_sounds.gd` with a tiny
built-in synthesizer (`tools/sound/`). No outside sounds are used yet.

## Fonts

Both are under the SIL Open Font License 1.1 (free to use and ship in a game;
the licence texts are next to the fonts in `game/ui/fonts/`). From Google Fonts.

- **Grenze Gotisch** (titles), by the Grenze Gotisch Project Authors (Omnibus-Type).
  https://fonts.google.com/specimen/Grenze+Gotisch
- **Alegreya Sans** (all other text), by the Alegreya Sans Project Authors
  (Huerta Tipográfica). https://fonts.google.com/specimen/Alegreya+Sans

## Engine

[Godot Engine](https://godotengine.org), MIT licence.

<!-- Add every outside asset here: name, author, link, licence. Prefer CC0. -->
