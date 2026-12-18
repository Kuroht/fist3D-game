// Records what the JavaScript reference does, so the Godot port can be
// checked against it event by event. Usage: npm run golden
// Writes tests/golden/*.json. tests/parity/test_parity.gd replays the same
// scenarios in Godot and compares.
//
// If you change these scenarios, change tests/parity/test_parity.gd to match.
const fs = require('fs');
const path = require('path');
const D = require('../../reference/data.js');
const Sim = require('../../reference/sim.js');

const OUT_DIR = path.join(__dirname, '..', '..', 'tests', 'golden');

// Same generator as reference/balance.js.
function rngOf(seed) { return () => { seed |= 0; seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

// A random player: any usable skill, any target index (even a bad one, to
// test the fallbacks), and 0 to 3 flames.
function randomChoice(battle, rng) {
  const options = [...battle.actor.skills, 'defend', 'tonic'].filter(id => battle.can(id));
  const skill = options[Math.floor(rng() * options.length)];
  return [skill, Math.floor(rng() * battle.units.length), Math.floor(rng() * 4)];
}

// Plays one battle and returns every event.
function fight(G, foes, rng, toll) {
  const battle = new Sim.Battle(G, foes, { rng, toll });
  const events = [];
  let turns = 0;
  while (!battle.over && turns < 400) {
    const { ev, actor } = battle.advance();
    events.push(...ev);
    if (!actor) break;
    turns++;
    events.push(...(actor.side === 'foe' ? battle.foeAct() : battle.act(...randomChoice(battle, rng))));
  }
  return events;
}

// Copies (not references), so later changes to G don't leak into the record.
const partySnapshot = G => JSON.parse(JSON.stringify({ lv: G.lv, xp: G.xp, coins: G.coins, tonics: G.tonics, gear: G.gear, hp: G.hp, sp: G.sp, known: G.known || {} }));

// The whole climb, with a half rest after each fight.
function climb(seed) {
  const rng = rngOf(seed), G = Sim.newGame(), fights = [];
  D.floors.forEach((floor, i) => {
    if (i === 1) G.party.push('sefa');
    Sim.rest(G);
    for (const foes of floor.fights) {
      const events = fight(G, foes, rng, false);
      fights.push({ foes, events, after: partySnapshot(G) });
      Sim.rest(G, 0.5);
    }
    if (floor.chest) for (const item in floor.chest) G[item] += floor.chest[item];
  });
  return { seed, fights };
}

// The second tower with a monster in the party (evolved on even seeds) and the bell rule.
function expedition(seed) {
  const rng = rngOf(seed), G = Sim.skipToTower(), fights = [];
  const imp = Sim.summon(G, 'imp');
  Sim.place(G, imp.id, 'party');
  if (seed % 2 === 0) imp.tier = 2;
  for (const floor of D.expedition.floors) {
    Sim.rest(G);
    for (const foes of floor.fights) {
      const events = fight(G, foes, rng, true);
      fights.push({ foes, events, after: partySnapshot(G) });
    }
  }
  return { seed, fights };
}

const towerSnapshot = G => ({
  day: G.day, coins: G.coins, essence: G.essence, tonics: G.tonics, lv: G.lv, xp: G.xp,
  gear: G.gear, forge: G.forge, rank: G.rank, comfort: G.comfort, ally: G.ally, event: G.event,
  uses: G.floors.map(f => f.use), res: G.res.map(r => ({ ...r })),
});

// A scripted run of the tower: uses, summons, placing, swapping, rank-ups and events.
function tower() {
  const G = Sim.skipToTower(), steps = [];
  G.essence += 100;  // enough to summon two monsters straight away
  const log = (op, extra = {}) => steps.push({ op, ...extra, state: towerSnapshot(G) });
  log('start', { forecast: Sim.forecast(G) });
  log('uses', { ok: [Sim.setUse(G, 0, 'town'), Sim.setUse(G, 1, 'den'), Sim.setUse(G, 2, 'school'), Sim.setUse(G, 3, 'forge'), Sim.setUse(G, 4, 'den')] });
  const imp = Sim.summon(G, 'imp'), capling = Sim.summon(G, 'capling');
  log('summon', { ok: [!!imp, !!capling], costNext: Sim.summonCost(G, 'gloop') });
  log('place', { ok: [Sim.place(G, imp.id, 3), Sim.place(G, capling.id, 1), Sim.place(G, 1, 1)] });
  for (let day = 1; day <= 14; day++) {
    if (day % 3 === 0) {
      const r = Sim.summon(G, day % 2 ? 'pagewing' : 'gloop');
      if (r) Sim.place(G, r.id, day % 4);
    }
    if (day === 5) log('swap', { ok: Sim.setUse(G, 0, 'garden') });
    if (day === 7) log('party', { ok: [Sim.place(G, 1, 'party'), Sim.place(G, imp.id, 'party')] });
    log('rank', { next: Sim.nextRank(G), ok: Sim.rankUp(G) });
    const report = Sim.passDay(G);
    log('day', { forecast: Sim.forecast(G), report });
    if (G.event) {
      const pick = day % 2 ? 'a' : 'b';
      log('answer', { pick, result: Sim.answer(G, pick) || Sim.answer(G, 'b') });
    }
  }
  return steps;
}

// The first numbers of a few seeds, times 2^32 so they are exact whole numbers.
function rngSamples() {
  return [1, 8, 12345, 4000000000].map(seed => {
    const rng = rngOf(seed);
    return { seed, values: Array.from({ length: 8 }, () => rng() * 4294967296) };
  });
}

fs.mkdirSync(OUT_DIR, { recursive: true });
const write = (name, value) => {
  fs.writeFileSync(path.join(OUT_DIR, name), JSON.stringify(value, null, 1));
  console.log('wrote tests/golden/' + name);
};
write('rng.json', rngSamples());
write('climb.json', [1, 2, 3].map(climb));
write('expedition.json', [1, 2, 3, 4].map(expedition));
write('tower.json', tower());
