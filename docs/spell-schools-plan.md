# Spell schools (draft plan, not built)

A rules v2 addition: it lives in Godot only, behind `GameState.cheats`, so
the JS rules stay untouched underneath. Nothing here is decided yet.

## The idea

- **Tobin can learn everything.** A new cheat, **All Paths**: every school,
  every tier, no race limits. Everyone else is limited by their **race**:
  each race has *native* schools (every tier, cheaper and a little stronger),
  *open* schools (up to Advanced) and *barred* schools (never). See Races.
- **One academy, many departments.** The tower holds a single academy (one
  building that ranks up). Inside it, each school of magic is a
  **department**, opened one at a time. The first department can be any
  school you like.
- **Teachers teach.** A department needs a teacher to teach. Teachers have a
  rank (F to SSS) that caps the tier they can teach and speeds learning, a
  race that limits what *they* can teach, and a short story ("exiled storm
  mage", "retired knight"). They are found on expeditions and dives and live
  in the tower like residents. A class has a few seats.
- **Learning takes days.** A hero (or a summon) sits a class for some days to
  learn one spell; a better teacher is faster. Studying alone is possible
  but slow and stops at Beginner. Tobin can teach a class himself (another
  use for All Paths), very well but with few seats.
- **Heroes choose what they carry.** Learned spells go in a spellbook; each
  hero carries a chosen set into a fight. Slots start at 6 and grow with
  party level, up to 20.
- **Four tiers** in every school: Beginner, Intermediate, Advanced, Ultimate.
  Ultimates need a high party level, an S-rank (or better) teacher, and most
  spend flames.
- Each school has at least 10 spells (12 schools, about 130 in all).

Ideas taken from the Dragon Academy design: teacher ranks F to SSS that make
classes faster, teachers with a one-line story found on journeys, a few seats
per class, slow self-study, the hero teaching his own small class, and
hidden talents (Appraise could reveal a recruit's true rank).

## Races

| Race | Native schools | Open (up to Advanced) | Barred |
|---|---|---|---|
| Human | Light, Arcane, weapon arts | most others | Spirit |
| Elf (Sefa) | Life, Wind, Frost, Light | Arcane, Water, Time | Shadow, Fire |
| Wolf-folk (Maren) | Weapon arts, Spirit (beasts), Earth | Wind, Fire, Life | Arcane, Time |
| Dwarf | Earth, Fire, Arcane (runes) | Light, Thunder, weapon arts | Wind, Water |
| Orc-folk | Fire, Thunder, weapon arts | Earth, Shadow, Spirit | Life, Time |
| Merfolk | Water, Frost, Thunder | Life, Spirit, Arcane | Fire, Earth |
| Dark elf | Shadow, Arcane, Time | Frost, Wind, Water | Light, Life |
| Fairy-kin | Wind, Life, Time | Light, Water, Spirit | Earth, weapon arts |

Monsters' races decide what summons can learn the same way (a Gloop is
Water and Earth, a Cinder imp is Fire and Shadow...).

## Summons learn spells too

Summons use spells, and how strong they are depends on the **tier you summon
them at**. A summoning spell has the same four tiers: summoned at Beginner a
Gloop comes with its Beginner spells; at Ultimate it comes as its evolved
form with spells up to Ultimate. Summons can also sit classes in their
race's schools, like heroes.

## Tobin's race: Dragon-Spirit Sovereign (chosen)

Tobin is reborn as a **Dragon-Spirit Sovereign**: a dragon's body that is
immortal like a spirit. He is overpowered on purpose (he's an isekai hero);
the challenge is protecting the others and the tower, not whether he can win.
The story never names his race, so only his look changes.

- **Two Natures** (a cheat): he switches between two forms once per turn.
  - **Dragon form:** solid, scaled, raw power. Stronger attacks and weapon
    arts, more defence.
  - **Spirit form:** half see-through, floating, glowing. Stronger spells,
    and attacks can pass through him (a chance to take no damage).
- **All Paths** (a cheat): every school, every tier, no race limits.
- **Evolutions** by party level, each changing his look and opening more
  power (names and levels are a first guess):

  | Evolution | Look (dragon form / spirit form) |
  |---|---|
  | Hatchling Sovereign | Small horns and a short tail / a faint glow, the tail tip a wisp |
  | Young Sovereign | Scales on forearms and cheeks, longer horns / floating a little, wisps around him |
  | Sky Sovereign | Wings he can fold away / wings of light |
  | Elder Sovereign | Horned crown, armoured scales / a halo-like ring of spirit flame |
  | True Sovereign | A huge dragon's shadow behind him in battle / his body made of light |

- **His lantern** holds back his power so he can live a quiet life; the
  higher he evolves, the brighter it burns.
- **In the models:** horns, tail and wings are parts like the beast ears and
  tails (Blender); spirit form is a see-through, glowing version of his
  toon material.

## New rules this needs

The battle today has damage, heals, guarding, walls, weaknesses and shatter.
The schools add:

- **New damage types** (Wind, Thunder, Earth, Water, Shadow): foes need
  weaknesses to them, chosen in Godot (v2), not in `data.js`.
- **Conditions:** burn, freeze, shock (skips a turn), poison, slow, haste,
  regen, blind, silence (no spells), curse (weaker), barrier, revive, wet,
  rooted. Each is one rule to add; they can arrive a few at a time.
- **Combos:** spells that react with conditions (thunder on a wet foe,
  shatter on a frozen one, fire on an oiled one).

---

## Fire (Tobin's affinity)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Fire Ball *(exists)* | Fire on one enemy |
| Beginner | Ember Spray | Weak fire on every enemy |
| Beginner | Warm Glow | Thaws a frozen ally, small heal |
| Intermediate | Flame Lance | Strong fire on one enemy, ignores its guard |
| Intermediate | Fire Rain *(exists, the imp's)* | Fire on every enemy |
| Intermediate | Blazing Weapon | An ally's attacks also deal fire for 3 turns |
| Intermediate | Cinder Trap | The next enemy to attack is burned |
| Advanced | Inferno | Fire on every enemy, burns them |
| Advanced | Phoenix Feather | Revives an ally with a burst of fire on the enemies |
| Advanced | Meltdown | Ends a foe's guard and lowers its defence |
| Ultimate | Sun Collapse | Spends all flames: a huge burst on every enemy, stronger per flame |
| Ultimate | Lantern of Ten Thousand Fires | A fireball at a random enemy every turn for 3 turns |

## Frost (Sefa's affinity)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Ice Arrow *(exists)* | Frost on one enemy |
| Beginner | Chill | Slows one enemy |
| Beginner | Frost Breath | Weak frost on every enemy |
| Intermediate | Ice Storm *(exists)* | Frost on every enemy |
| Intermediate | Frost Armour | An ally takes less damage; attackers are chilled |
| Intermediate | Ice Needle Volley | Several weak frost hits on random enemies |
| Intermediate | Rime Floor | Every enemy is slowed for 2 turns |
| Advanced | Glacier Prison | Freezes one enemy: it skips its next turn |
| Advanced | Shatter Point | Huge damage to a frozen or shattered enemy |
| Advanced | Mirror of Ice | Reflects the next spell cast at an ally |
| Ultimate | Absolute Zero | Frost on every enemy; freezes the weakened ones |
| Ultimate | Winter's Silence | For 2 turns no enemy can charge or cast big attacks |

## Light (Tobin's affinity)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Holy Light *(exists)* | Light on every enemy |
| Beginner | Flash | Blinds one enemy |
| Beginner | Appraise *(exists)* | Reveals two weaknesses |
| Intermediate | Radiant Spear | Strong light on one enemy |
| Intermediate | Purify | Clears an ally's conditions |
| Intermediate | Guiding Star | An ally's next attack can't miss and hits harder |
| Advanced | Judgement Ray | Light on one enemy, doubled if it's charging |
| Advanced | Halo Barrier | The party takes less magic damage for 3 turns |
| Advanced | Banish | Huge light damage to shadow foes and undead (the Warden) |
| Ultimate | Heaven's Gate | Light on every enemy; revives every fallen ally |
| Ultimate | Dawnbreak | Ends every guard and reveals every weakness |

## Life (Sefa's affinity)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Heal *(exists)* | Heals one ally |
| Beginner | Soothing Breeze | Small heal on the party |
| Beginner | Antidote | Cures poison |
| Intermediate | Healing Circle *(exists)* | Heals the party |
| Intermediate | Regen | An ally heals every turn for 4 turns |
| Intermediate | Mana Gift | Gives some SP to an ally |
| Advanced | Revive | Brings back a fallen ally at half health |
| Advanced | Life Link | Damage to one ally is shared with another |
| Advanced | Bloom | The party heals a little whenever it attacks, for 3 turns |
| Ultimate | Sanctuary | Full heal and half damage for 2 turns |
| Ultimate | Second Spring | The next time an ally would fall, they stay up at full health |

## Wind (new type)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Gust | Wind on one enemy; knocks flyers off balance (they act later) |
| Beginner | Tailwind | An ally acts sooner next turn |
| Beginner | Air Blade | A fast cut of wind, hits first |
| Intermediate | Cyclone | Wind on every enemy |
| Intermediate | Feather Step | An ally dodges the next attack |
| Intermediate | Scatter | Blows away a foe's buffs |
| Advanced | Vacuum Slash | Wind on one enemy, ignores defence |
| Advanced | Storm Wall | The party is hard to hit with arrows and thrown things |
| Advanced | Skyfall | Drops flyers: they lose their speed and can't dodge |
| Ultimate | Tempest Crown | Wind on every enemy three times |
| Ultimate | Eye of the Storm | The party acts first every turn for 3 turns |

## Thunder (new type)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Spark | Thunder on one enemy |
| Beginner | Static | A foe may be shocked when it attacks |
| Beginner | Jolt | Wakes a stunned or sleeping ally |
| Intermediate | Chain Lightning | Jumps between enemies, weaker each jump |
| Intermediate | Thunder Spear | Strong thunder on one enemy; double on wet foes |
| Intermediate | Charged Blade | An ally's attacks may shock for 3 turns |
| Advanced | Thunderclap | Thunder on every enemy; may shock |
| Advanced | Lightning Rod | Draws every thunder and spell to one ally (who resists) |
| Advanced | Overload | Spends SP for damage: the more SP, the stronger |
| Ultimate | Heaven's Hammer | A huge bolt on one enemy; shocks it |
| Ultimate | Storm Lord | Every turn for 3 turns, a bolt strikes each enemy |

## Earth (new type)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Stone Shot | Earth on one enemy |
| Beginner | Stone Skin | An ally's defence rises |
| Beginner | Tremor | Weak earth on every grounded enemy |
| Intermediate | Earth Spike | Strong earth on one enemy; roots it |
| Intermediate | Rock Wall | The next attack on an ally is blocked |
| Intermediate | Quicksand | Every grounded enemy is slowed |
| Advanced | Earthquake | Earth on every grounded enemy; breaks guards |
| Advanced | Golem Fist | Huge earth damage to one enemy |
| Advanced | Fortress | The party's defence rises for 3 turns |
| Ultimate | Mountain Fall | A huge earth hit on every enemy |
| Ultimate | World Root | The party can't be knocked out of their place (no stuns, no falls) for 3 turns |

## Water (new type)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Water Bullet | Water on one enemy; makes it wet |
| Beginner | Mist | The party is harder to hit for 2 turns |
| Beginner | Cleanse | Washes off burns |
| Intermediate | Tidal Wave | Water on every enemy; makes them wet |
| Intermediate | Bubble Shield | Absorbs one hit on an ally |
| Intermediate | Undertow | Pulls a foe down: it acts last |
| Advanced | Whirlpool | Water on one enemy every turn for 3 turns |
| Advanced | Rain Dance | Rain for 3 turns: fire is weaker, thunder stronger, the party regenerates |
| Advanced | Drown | Strong water on one enemy; silences it |
| Ultimate | Ocean's Wrath | A huge wave on every enemy |
| Ultimate | Spring of Youth | Full heal to the party and clears every condition |

## Shadow (new type)

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Shadow Bolt | Shadow on one enemy |
| Beginner | Fear | A foe's attack falls |
| Beginner | Veil | An ally is harder to target |
| Intermediate | Curse | A foe takes more damage from everything |
| Intermediate | Life Drain | Shadow on one enemy; heals the caster |
| Intermediate | Poison Mist | Poisons every enemy |
| Advanced | Shadow Bind | A foe can't act for a turn |
| Advanced | Nightmare | Shadow every turn on a sleeping or cursed foe |
| Advanced | Soul Swap | Swaps an ally's health with a foe's (bosses resist) |
| Ultimate | Eclipse | Shadow on every enemy; every spell costs half for 3 turns |
| Ultimate | Abyss Gate | A huge shadow hit on one enemy; heals the party |

## Arcane: runes and barriers

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Magic Missile | Weak arcane hit that never misses |
| Beginner | Rune of Might | An ally's attack rises |
| Beginner | Rune of Mind | An ally's magic rises |
| Intermediate | Barrier | Absorbs damage on an ally |
| Intermediate | Dispel | Removes a foe's buffs and barriers |
| Intermediate | Silence | A foe can't cast for 2 turns |
| Advanced | Reflect | The next spell at an ally goes back to its caster |
| Advanced | Spell Echo | The next spell is cast twice |
| Advanced | Mana Well | The party regains SP every turn for 3 turns |
| Ultimate | Arcane Torrent | Every spell the party knows, in miniature, on random enemies |
| Ultimate | Grand Rune | Every buff at once on the whole party |

## Time

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Haste | An ally acts sooner for 3 turns |
| Beginner | Slow | A foe acts later for 3 turns |
| Beginner | Glimpse | Shows the next 5 turns of the turn order |
| Intermediate | Rewind | Undoes the last damage one ally took |
| Intermediate | Stop | A foe skips its next turn (bosses resist) |
| Intermediate | Quicken | The party's next action comes right now |
| Advanced | Double Time | An ally acts twice next turn |
| Advanced | Age | A foe's attack and defence fall each turn |
| Advanced | Delay Doom | A foe's charged attack is pushed back 2 turns |
| Ultimate | Time Stop | Every enemy skips their turns for 2 rounds |
| Ultimate | Second Chance | If the party loses, the fight restarts from the last turn, once |

## Spirit: summoning and beasts

| Tier | Spell | Effect |
|---|---|---|
| Beginner | Call Familiar | A small spirit fights beside the party for 3 turns |
| Beginner | Beast Sense | Shows every foe's next move |
| Beginner | Spirit Ward | An ally resists the next condition |
| Intermediate | Pack Call | A wolf spirit joins (stronger with Maren in the party) |
| Intermediate | Possess | A summon acts twice this turn |
| Intermediate | Kindred | A summon takes a hit for an ally |
| Advanced | Great Spirit | Calls a resident of the tower to fight for 3 turns |
| Advanced | Spirit Bond | A hero and a summon share their health and buffs |
| Advanced | Ancestral Guard | Every summon guards the party |
| Ultimate | Hundred Spirits | Every resident of the tower lends one attack |
| Ultimate | Tower's Heart | The tower itself fights: a huge hit stronger with every floor grown |

## Weapon arts (Maren's affinity; for every hero, like the spells)

| Art | Tier | Technique | Effect |
|---|---|---|---|
| Sword | Beginner | Hew *(exists)* | A sword cut |
| Sword | Intermediate | Wolf Fang | Two cuts, the second stronger on a weakness |
| Sword | Advanced | Whirlwind Slash *(exists)* | Cut through every enemy |
| Sword | Ultimate | Moonlit Howl | Big attack boost for 3 turns; the party acts first |
| Shield | Beginner | Shield Bash | Blunt hit, may stun |
| Shield | Intermediate | Iron Wall *(exists)* | Draws attacks, takes less damage |
| Shield | Advanced | Counter Stance | Hits back when struck this turn |
| Shield | Ultimate | Unbreakable Bastion | No ally can fall below 1 health for 2 turns |
| Spear | Beginner | Thrust | Pierce, hits first |
| Spear | Intermediate | Spear Throw *(exists)* | Pierce at one enemy |
| Spear | Advanced | Dragon Leap | Leaps up, lands next turn for huge damage |
| Spear | Ultimate | Skypiercer | Pierce through every enemy, ignores guard |
| Bow | Beginner | Loose *(exists)* | An arrow |
| Bow | Intermediate | Twin Shot | Two arrows at random enemies |
| Bow | Advanced | Arrow Rain | Arrows on every enemy |
| Bow | Ultimate | Starfall Arrow | One arrow that hits every enemy and every weakness |

## Combos (two or three heroes, spend flames)

| Combo | Who | Effect |
|---|---|---|
| Steam Burst | Fire + Frost | Hits fire and frost weaknesses at once |
| Holy Blade | Light + Sword | One huge light-edged cut |
| Frozen Spear | Frost + Spear | A spear that freezes on impact |
| Thunderstorm | Wind + Thunder | Bolts on every enemy for 3 turns |
| Magma | Fire + Earth | Burns and roots every grounded enemy |
| Lanternfall | All three heroes | Every flame becomes damage on every enemy |

## Open questions

1. Evolution names and the levels they come at.
2. Spell slots: 6 up to 20, or fixed per hero?
3. Which department opens first in the story (the player can pick any)?
4. Which conditions first? (Suggest: burn, freeze, slow/haste, regen, revive.)
5. Are the race lists above right? (They're a first guess.)
