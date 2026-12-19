# Lanternspire 2: redesign plan

A dungeon diver, tower manager and RPG. This plan is for approval: nothing
here is built yet.

## The pitch

Tobin died in his old world and woke up in this one with one gift: he grows
without limit, faster than anyone around him. All he wants is a quiet life.
He finds a dead tower with a dark lamp on top. If he climbs it and relights
the lamp, the tower is his: a place to live slowly. But a tower draws
adventurers, monsters and rivals. So he dives its floors, builds on them, and
the tower grows with him.

The genre's habits we use: an overpowered newcomer who downplays himself,
cheat skills, slow-life building, and a dungeon tower that grows as it's run.
We copy no names, characters, scenes or layouts from any manga, anime or game.

## Design rules (unchanged, still decide every question)

1. **Each half needs the other.** Building makes the party stronger; diving
   unlocks floors, areas and plots to build on.
2. **The hero always fights.** Party level caps tower rank. With no level cap,
   rank has no ceiling either.
3. **Other towers are places to conquer.** They never raid the player.

## What changes about the "source of truth"

`reference/*.js` has been the source of truth. From milestone 8, the Godot
`sim/` becomes the source of truth for the new rules. The JS stays for the
parts that don't change: the battle core keeps its golden parity tests.
The balance bot (`tools/balance.gd`) moves to Godot only, with new targets
written down in this file as they are set.

## The new systems

### 1. Boundless growth (Tobin's cheats)

- **No level cap.** The XP curve keeps going with a formula past the last
  table entry. Monsters scale with floor depth so there is always a next fight.
- **Boundless Growth:** Tobin gains XP and stats faster than the others
  (for example 1.5x XP and bigger stat gains per level). The party stays
  useful; Tobin pulls ahead.
- **Cheat skills,** unlocked as Tobin levels. Each one plugs into a system
  the game already has:
  - **Appraisal:** see every foe's weaknesses at once (they are hidden now
    until hit).
  - **Bottomless Satchel:** no cap on tonics; chests give more.
  - **Lamp's Favour:** start each fight with extra flames.
  - **Builder's Eye:** buildings cost less and build faster.
  - More unlock deeper in (the list grows with the tower).

### 2. Floors as maps

Each floor becomes a 3D map of several connected rooms (the cellar diorama
becomes one room of the cellar floor). It has corridors, fight rooms, a chest
room, a stair room and empty **plots** for building. The camera follows Tobin
from room to room. Kenney's free 3D packs could supply props and building
models. I'd ask you about each pack, with its link and licence, before
downloading it.

### 3. Building on floors

This replaces "one use per floor". Floors have plots, and you build on them:
inn, farm, market, forge, library, monster den and more. Which buildings fit
depends on the floor ("certain levels"). Each building produces something
every day and appears on the floor's map. Residents (monsters) work in
buildings that suit them.

### 4. Rank opens the floors up

Ranking up unlocks sealed areas on existing floors: new rooms, new plots and
new things to find. Because rank is capped by party level (rule 2), diving
and building keep pulling on each other.

### 5. Growing the tower (later)

New floors are added on top. The plan is to generate them from room pieces,
so we don't have to hand-build every level. That makes the dive endless, to
match the endless growth.

## Milestones

Each one ends as before: tests, screenshots, commit, then wait for you.

| #  | Milestone              | Done when                                                                 |
|----|------------------------|---------------------------------------------------------------------------|
| 8  | Rules v2 (done)        | No level cap, Tobin's growth, the first cheat skills, the balance bot's new targets, save migration |
| 9  | Floor maps (done)      | The cellar is a multi-room map; then the other four floors               |
| 10 | Building (done)        | Plots, buildings and daily production, shown on the maps; residents work there |
| 11 | Rank opens floors (done) | Ranking up unlocks new areas and plots                                   |
| 12 | The story (done)       | Intro, talks and the ending rewritten for the new premise                |
| 13 | Growing the tower (done) | New floors on top, generated from room pieces; endless dive              |

## Rules v2 balance (milestone 8)

The JS rules still match Node exactly. With the cheats on, the balance bot
(400 runs each) wins:

| Fight                | careful: JS | careful: v2 | sloppy: JS | sloppy: v2 |
|----------------------|------------:|------------:|-----------:|-----------:|
| Climb, floors 1-4    | 100%        | 100%        | 100%       | 100%       |
| Warden (F5.1)        | 98%         | 100%        | 88%        | 99%        |
| Expedition after 1 day  | 7%       | 34%         | 0%         | 5%         |
| Expedition after 4 days | 42%      | 88%         | 12%        | 50%        |
| Expedition after 7 days | 75%      | 97%         | 44%        | 79%        |
| Expedition after 10 days| 99%      | 100%        | 84%        | 98%        |

With equipment added (a starting kit, plus one item in each climb chest and
the first two expedition chests), the balance bot wins:

| Fight                   | careful | sloppy |
|-------------------------|--------:|-------:|
| Warden (F5.1)           | 100%    | 100%   |
| Expedition after 1 day  | 53%     | 12%    |
| Expedition after 4 days | 94%     | 65%    |
| Expedition after 7 days | 98%     | 91%    |
| Expedition after 10 days| 100%    | 100%   |

With buildings (milestone 10: one plot on each of floors 1-4, the bot fills
them while saving for the next rank), the balance bot wins:

| Fight                   | careful | sloppy |
|-------------------------|--------:|-------:|
| Warden (F5.1)           | 100%    | 100%   |
| Expedition after 1 day  | 61%     | 14%    |
| Expedition after 4 days | 95%     | 83%    |
| Expedition after 7 days | 100%    | 100%   |
| Expedition after 10 days| 100%    | 100%   |

Two plots a floor pushed the sloppy bot to 90% by day 4, so each floor starts
with one; milestone 11 adds plots with rank, and rank needs party level.
The careful day-1 number (61%) is a little over the target below: it comes
from the bot building on day 1 with its starting coins. Raising prices
barely moved it.

Milestone 11 adds sealed areas (`content/data/area_list.gd`): eight, two
on each of floors 1-4, opened by ranks 2-5. Each holds a one-time find
(supplies, or one of four new pieces of equipment) and adds a plot. Rules v2
adds ranks 4 (party level 10, 450 coins, 4 residents a floor) and 5
(level 12, 700 coins, 5). Rank 2 comes after the early expedition days, so
the numbers barely move: careful 61/95/100/100%, sloppy 14/85/99/100%.

Milestone 13 grows the tower (`sim/tower/growth.gd`). After the expedition,
"Dive deeper" fights for a new floor on top: made from its depth alone (a
home theme, its monsters made stronger), it joins the tower when won, with
a use and two plots. Foes at depth d hit (2.4 + 0.6 d)x as hard, have
(5 + 4 d)x the health, and pay (1 + 0.5 d)x as much. Rewards grow slower
than strength, or the party levels as fast as the floors get harder.
The balance bot dives floor after floor in one go (harder than the game,
where each dive is one floor with days in between):

| Dive, one go            | careful 15d | sloppy 15d | both 30d |
|-------------------------|------------:|-----------:|---------:|
| Floor 1                 | 100%        | 100%       | 100%     |
| Floor 3                 | 99%         | 86%        | 100%     |
| Floor 5                 | 88%         | 17%        | 100%     |
| Floor 6                 | 78%         | 5%         | 100%     |

**Targets for v2,** kept so that building the tower still matters
(design rule 1): a careful player wins the expedition on day 1 at most about
half the time, and a sloppy one needs about a week. Equipment bonuses stay
small (1-3 points) because the expedition is close: a few points moved
day 1 from 34% to 66%. New content (deeper floors, milestone 13) brings its
own targets.

## Open questions for later

- How much stronger should Tobin be than the others? He should feel
  overpowered without making fights trivial. Milestone 8 tries numbers, and
  you play-test them.
- Which buildings go on which floors: the first list is in
  `content/data/building_list.gd`; play-test it.
- Which Kenney 3D packs to use (milestone 9, asked with links and licences).
