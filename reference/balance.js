/* Plays whole runs with a careful bot and a sloppy bot. node reference/balance.js */
const D = require('./data.js'), Sim = require('./sim.js'), S = D.skills;
function rngOf(seed) { return () => { seed |= 0; seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

function choose(b, smart, rng) {
  const u = b.actor, us = b.alive('us'), foes = b.alive('foe');
  const low = us.slice().sort((a, c) => a.hp / a.hpMax - c.hp / c.hpMax)[0], lr = low.hp / low.hpMax;
  const down = b.units.find(x => x.side === 'us' && x.hp <= 0);
  const has = id => u.skills.includes(id) && b.can(id);
  if (down && b.can('tonic')) return ['tonic', down.i, 0];
  if (us.filter(x => x.hp / x.hpMax < .55).length > 1) for (const h of ['vigil', 'balm']) if (has(h)) return [h, 0, Math.min(2, b.flames)];
  if (lr < .45) { if (has('mend')) return ['mend', low.i, b.flames > 2 ? 1 : 0]; if (lr < .35 && b.can('tonic')) return ['tonic', low.i, 0]; }
  const charged = foes.some(f => f.charge && !f.shat);
  if (smart && b.toll && b.round % 3 === 2 && !charged && rng() < .5) return ['defend', u.i, 0];
  if (smart && charged && foes[0].guard > 3) { return ['defend', u.i, 0]; }
  let best = null;
  for (const id of u.skills) {
    const s = S[id]; if (!s.type || !b.can(id)) continue;
    for (const f of foes) {
      const weak = f.weak.includes(s.type) && (f.known.includes(s.type) || rng() < .4);
      let v = s.pow * u[s.stat] * (s.to === 'foes' ? foes.length * .8 : 1) * (weak ? 1.35 : 1) + (weak && !f.shat ? 14 : 0) + (f.shat ? 12 : 0) - (s.sp || 0) * .8;
      if (!smart) v *= .4 + rng() * 1.2;
      if (!best || v > best.v) best = { v, id, f, s, weak };
    }
  }
  let fl = 0;
  if (best.f.shat) fl = Math.min(3, b.flames); else if (best.weak && best.s.basic && best.f.guard <= b.flames + 1) fl = Math.min(3, best.f.guard - 1);
  else if (b.flames >= 5) fl = 2;
  if (!smart && rng() < .5) fl = 0;
  return [best.id, best.f.i, fl];
}
function fight(G, foes, o) {
  const b = new Sim.Battle(G, foes, { rng: o.rng, toll: o.toll }); let turns = 0;
  while (!b.over && turns < 400) { const { actor } = b.advance(); if (!actor) break; turns++; if (actor.side === 'foe') b.foeAct(); else b.act(...choose(b, o.smart, o.rng)); }
  const us = b.units.filter(u => u.side === 'us');
  return { win: b.over === 'win', rounds: b.round, hp: us.reduce((a, u) => a + u.hp / u.hpMax, 0) / us.length };
}
function manage(G, days) {
  const log = [];
  const tryPlace = r => { for (const i of [0, 1, 2, 3].sort((a, c) => (D.species[r.sp].likes === G.floors[c].use) - (D.species[r.sp].likes === G.floors[a].use))) if (Sim.place(G, r.id, i)) return; };
  Sim.setUse(G, 1, 'den'); Sim.setUse(G, 2, 'school'); Sim.setUse(G, 3, 'forge'); Sim.setUse(G, 0, 'town');
  for (let d = 0; d < days; d++) {
    for (const sp of ['imp', 'capling', 'pagewing', 'gloop']) if (!G.res.some(r => r.sp === sp) || d > 3) Sim.summon(G, sp);
    if (!G.ally) { const r = G.res.find(x => x.sp === 'imp'); if (r) Sim.place(G, r.id, 'party'); }
    for (const r of G.res) if (r.at < 0 && G.ally !== r.id) tryPlace(r);
    Sim.rankUp(G); const f = Sim.passDay(G);
    log.push(`d${G.day} vis${f.visitors} ${f.danger}/${f.comfort} +${f.coins}c +${f.essence}e xp${f.xp} fg${f.forge} | lv${G.lv} g${G.gear} c${G.coins} e${G.essence} t${G.tonics} r${G.rank}`);
    if (G.event) Sim.answer(G, G.event === 4 ? 'a' : 'a') || Sim.answer(G, 'b');
  }
  return log;
}
const N = 400;
for (const smart of [true, false]) {
  const st = {}; const add = (k, r, lv) => { const s = st[k] ??= { n: 0, w: 0, rd: 0, hp: 0, lv: 0 }; s.n++; s.w += r.win; s.rd += r.rounds; s.hp += r.hp; s.lv += lv; };
  for (let k = 0; k < N; k++) {
    const rng = rngOf(k * 7 + 1), G = Sim.newGame();
    D.floors.forEach((f, i) => {
      if (i === 1) G.party.push('sefa');
      Sim.rest(G);
      f.fights.forEach((ff, j) => { let r, t = 0; do { r = fight(G, ff, { rng, smart }); if (!t) add(`F${i + 1}.${j + 1}`, r, G.lv); if (!r.win) Sim.rest(G); } while (!r.win && ++t < 12); });
      if (f.chest) for (const c in f.chest) G[c] += f.chest[c];
    });
    Sim.claimTower(G);
    for (const days of [1, 4, 7, 10]) {
      const H = JSON.parse(JSON.stringify(G)); const log = manage(H, days);
      if (k === 0 && days === 10 && smart) console.log(log.join('\n'));
      let ok = true, last;
      D.expedition.floors.forEach((f, i) => { if (!ok) return; Sim.rest(H); for (const ff of f.fights) { last = fight(H, ff, { rng, smart, toll: true }); ok = ok && last.win; if (f.chest) for (const c in f.chest) H[c] += f.chest[c]; } });
      add(`expedition after ${days}d`, { win: ok, rounds: last.rounds, hp: last.hp }, H.lv);
    }
  }
  console.log(smart ? '--- careful' : '--- sloppy');
  for (const k in st) { const s = st[k]; console.log(k.padEnd(22), 'win', (100 * s.w / s.n).toFixed(0).padStart(3) + '%', 'rounds', (s.rd / s.n).toFixed(1), 'hp left', (100 * s.hp / s.n).toFixed(0) + '%', 'lv', (s.lv / s.n).toFixed(1)); }
}
