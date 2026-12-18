/* Lanternspire: rules only. No drawing and no page access, so it can be tested
   on its own (see test/balance.js) and ported to an engine. */
const Sim = (() => {
  const D = typeof DATA !== 'undefined' ? DATA : require('./data.js');
  const S = D.skills;
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const MAX_FLAMES = 6;

  /* ---------- the save ---------- */
  function newGame() {
    return {
      v: 1, phase: 'climb', floor: 0, fight: 0, chests: [], seen: {},
      party: ['tobin', 'maren'], lv: 1, xp: 0, gear: 0, forge: 0,
      hp: {}, sp: {}, tonics: 2, coins: 0, essence: 0,
      day: 1, rank: 1, comfort: 0, event: null,
      floors: D.floors.map(() => ({ use: 'none' })),
      res: [], nextId: 1, ally: null, exp: null, won: false,
    };
  }

  function claimTower(G) {
    G.phase = 'manage'; G.floor = 0; G.fight = 0; G.day = 1;
    G.coins += 60; G.essence += 45;
    G.res.push({ id: G.nextId++, sp: 'warden', tier: 2, grow: 0, at: -1 });
    rest(G);
    return G;
  }

  /* A save that starts right after the climb, for testing the second half. */
  function skipToTower() {
    const G = newGame();
    Object.assign(G, { party: ['tobin', 'maren', 'sefa'], lv: 5, gear: 1, tonics: 4, coins: 90 });
    for (const k of ['intro', 'sefa', 'library', 'warden', 'claim']) G.seen[k] = 1;
    return claimTower(G);
  }

  /* ---------- levels ---------- */
  const xpNeed = lv => 18 + lv * 16;
  function gainXp(G, n) {
    const from = G.lv; G.xp += Math.round(n);
    while (G.xp >= xpNeed(G.lv)) { G.xp -= xpNeed(G.lv); G.lv++; }
    return G.lv - from;
  }

  /* ---------- units ---------- */
  function grow(b, lv, gear, mul = 1) {
    const n = lv - 1, g = (1 + gear * .08) * mul;
    return {
      hpMax: Math.round((b.hp + b.hpG * n) * mul), spMax: Math.round(b.sp + b.spG * n),
      atk: (b.atk + b.atkG * n) * g, mag: (b.mag + b.magG * n) * g,
      def: (b.def + b.defG * n) * mul + gear, spd: b.spd + n * .5,
    };
  }
  const base = { shat: 0, wall: 0, guarding: false, charge: null, known: [], cyc: 0 };
  function hero(G, id) {
    const h = D.heroes[id], u = { ...base, known: [], key: id, art: id, side: 'us', name: h.name, ...grow(h, G.lv, G.gear) };
    u.skills = h.skills.filter(s => s[1] <= G.lv).map(s => s[0]);
    u.hp = clamp(Math.round((G.hp[id] ?? 1) * u.hpMax), 1, u.hpMax);
    u.sp = clamp(Math.round((G.sp[id] ?? 1) * u.spMax), 0, u.spMax);
    return u;
  }
  function allyUnit(G, r) {
    const s = D.species[r.sp], up = r.tier > 1;
    const u = { ...base, known: [], key: 'ally', art: r.sp, tier: r.tier, side: 'us', name: up ? s.evo : s.name, ...grow(s, G.lv, G.gear * .5, up ? 1.22 : 1) };
    u.skills = [...s.skills, ...(up && s.evoSkill ? [s.evoSkill] : [])];
    u.hp = clamp(Math.round((G.hp.ally ?? 1) * u.hpMax), 1, u.hpMax);
    u.sp = clamp(Math.round((G.sp.ally ?? 1) * u.spMax), 0, u.spMax);
    return u;
  }
  function foe(id) {
    const f = D.foes[id];
    return { ...base, known: [], key: id, art: id, side: 'foe', name: f.name, hp: f.hp, hpMax: f.hp, sp: 0, spMax: 0, atk: f.atk, mag: f.atk, def: f.def, spd: f.spd, guard: f.guard, guardMax: f.guard, weak: f.weak, boss: !!f.boss };
  }
  function partyUnits(G) {
    const us = G.party.map(id => hero(G, id));
    const r = G.ally && G.res.find(x => x.id === G.ally);
    if (r) us.push(allyUnit(G, r));
    return us;
  }
  function rest(G, part = 1) {
    for (const id of [...G.party, 'ally']) {
      G.hp[id] = clamp((G.hp[id] ?? 1) + part, 0, 1);
      G.sp[id] = clamp((G.sp[id] ?? 1) + part, 0, 1);
    }
  }

  /* ---------- battle ---------- */
  class Battle {
    constructor(G, foes, opts = {}) {
      this.G = G; this.rng = opts.rng || Math.random; this.toll = !!opts.toll;
      this.units = [...partyUnits(G), ...foes.map(foe)];
      const seen = {};
      this.units.forEach((u, i) => {
        u.i = i;
        if (u.side === 'foe') {
          u.known = [...(G.known?.[u.key] || [])];
          if (foes.filter(f => f === u.key).length > 1) { seen[u.key] = (seen[u.key] || 0) + 1; u.name += ' ' + 'ABC'[seen[u.key] - 1]; }
        }
      });
      this.flames = 1; this.round = 0; this.queue = []; this.nextQueue = this.order(); this.over = null; this.actor = null;
    }
    alive(side) { return this.units.filter(u => u.side === side && u.hp > 0); }
    order() {
      const o = [];
      for (const u of this.units) if (u.hp > 0) {
        o.push([u.i, u.spd + this.rng() * 3]);
        if (u.boss) o.push([u.i, u.spd - 6 + this.rng() * 3]);   /* bosses act twice a round */
      }
      return o.sort((a, b) => b[1] - a[1]).map(x => x[0]);
    }
    /* who still acts this round, then next round */
    timeline() {
      const ok = i => this.units[i].hp > 0;
      return {
        now: this.queue.filter(i => ok(i) && !this.units[i].shat),
        next: this.nextQueue.filter(i => ok(i) && this.units[i].shat < 2),
      };
    }
    startRound(ev) {
      this.round++;
      this.queue = this.nextQueue.filter(i => this.units[i].hp > 0);
      this.nextQueue = this.order();
      for (const u of this.units) {
        if (u.shat > 0 && --u.shat === 0 && u.hp > 0) { u.guard = u.guardMax; ev.push({ t: 'recover', u: u.i }); }
        if (u.wall > 0) u.wall--;
      }
      ev.push({ t: 'round', n: this.round });
      if (this.toll && this.round % 3 === 0) {
        ev.push({ t: 'toll' });
        for (const u of this.alive('us')) {
          if (u.guarding) continue;
          const d = Math.min(u.hp - 1, Math.round(u.hpMax * .14));
          u.hp -= d; ev.push({ t: 'hit', u: -1, to: u.i, dmg: d, type: 'light' });
        }
        for (const u of this.alive('foe')) if (!u.shat && u.guard < u.guardMax) { u.guard++; ev.push({ t: 'recover', u: u.i }); }
      }
    }
    /* Moves to the next unit that can act. */
    advance() {
      const ev = [];
      if (this.over) return { ev, actor: null };
      for (let n = 0; n < 60; n++) {
        if (!this.queue.length) this.startRound(ev);
        const u = this.units[this.queue.shift()];
        if (!u || u.hp <= 0 || u.shat > 0) continue;
        u.guarding = false; this.actor = u;
        return { ev, actor: u };
      }
      return { ev, actor: null };
    }
    can(id, u = this.actor) {
      const s = S[id];
      if (s.item) return this.G[s.item] > 0;
      return u.sp >= (s.sp || 0);
    }
    targets(s, u, ti) {
      const other = u.side === 'us' ? 'foe' : 'us';
      if (s.to === 'foes') return this.alive(other);
      if (s.to === 'allies') return this.alive(u.side);
      if (s.to === 'self') return [u];
      if (s.to === 'ally') { const t = this.units[ti]; return [t && t.side === u.side ? t : u]; }
      const walls = this.alive(other).filter(x => x.wall > 0);
      if (u.side === 'foe' && walls.length) return [walls[0]];
      const t = this.units[ti];
      return [t && t.side === other && t.hp > 0 ? t : this.alive(other)[0]];
    }
    act(id, ti, flames = 0) {
      const u = this.actor, s = S[id], ev = [], mine = u.side === 'us';
      flames = s.noFlame || !mine ? 0 : clamp(flames, 0, Math.min(3, this.flames));
      u.sp -= s.sp || 0;
      if (s.item) this.G[s.item]--;
      const tg = this.targets(s, u, ti);
      ev.push({ t: 'use', u: u.i, skill: id, flames, to: tg.map(x => x.i) });

      if (s.charge) { u.charge = s.charge; ev.push({ t: 'charge', u: u.i, text: s.tell }); }
      if (s.guard) { u.guarding = true; ev.push({ t: 'guard', u: u.i }); }
      if (s.wall) { u.wall = s.wall + 1 + (flames > 1 ? 1 : 0); ev.push({ t: 'guard', u: u.i }); }
      if (s.reveal) for (const x of tg) {
        const hid = x.weak.filter(w => !x.known.includes(w)).slice(0, 2 + flames);
        hid.forEach(w => this.learn(x, w)); ev.push({ t: 'reveal', u: x.i, n: hid.length });
      }
      if (s.heal) for (const x of tg) {
        if (x.hp <= 0 && !s.item) continue;
        const amt = Math.round(s.pct ? x.hpMax * s.pct : u[s.stat] * s.pow * (1 + .5 * flames) * (.95 + this.rng() * .1));
        const up = x.hp <= 0; x.hp = Math.min(x.hpMax, Math.max(0, x.hp) + amt);
        if (s.item) x.sp = Math.min(x.spMax, x.sp + Math.round(x.spMax * .35));
        ev.push({ t: 'heal', to: x.i, amt, up });
      }
      if (s.type) {
        const hits = s.basic ? 1 + flames : 1, pow = s.pow * (s.basic ? 1 : 1 + .55 * flames);
        for (let h = 0; h < hits; h++) for (const x of tg) {
          if (x.hp <= 0) continue;
          const weak = x.side === 'foe' && x.weak.includes(s.type);
          let d = u[s.stat] * pow * 12 / (12 + x.def) * (.93 + this.rng() * .14);
          if (weak) d *= 1.35;
          if (x.shat) d *= 1.8;
          if (x.guarding) d *= .5;
          if (x.wall) d *= .55;
          d = Math.max(1, Math.round(d)); x.hp = Math.max(0, x.hp - d);
          ev.push({ t: 'hit', u: u.i, to: x.i, dmg: d, type: s.type, weak });
          if (weak) {
            this.learn(x, s.type);
            if (!x.shat && x.hp > 0 && --x.guard <= 0) {
              x.guard = 0; x.shat = 2; x.charge = null; this.flames = Math.min(MAX_FLAMES, this.flames + 1);
              ev.push({ t: 'shatter', u: x.i });
            }
          }
          if (x.hp <= 0) { x.charge = null; x.wall = 0; x.guarding = false; ev.push({ t: 'ko', u: x.i }); }
        }
      }
      if (mine) this.flames = clamp(this.flames - flames + (s.guard ? 2 : flames ? 0 : 1), 0, MAX_FLAMES);
      if (!this.alive('foe').length) this.finish(true, ev);
      else if (!this.alive('us').length) this.finish(false, ev);
      return ev;
    }
    learn(x, w) {
      const k = (this.G.known ??= {})[x.key] ??= [];
      if (!k.includes(w)) k.push(w);
      for (const y of this.units) if (y.key === x.key && !y.known.includes(w)) y.known.push(w);
    }
    foeAct() {
      const u = this.actor, f = D.foes[u.key]; let id;
      if (u.charge) { id = u.charge; u.charge = null; }
      else if (f.cycle) id = f.cycle[u.cyc++ % f.cycle.length];
      else {
        let n = this.rng() * f.moves.reduce((a, m) => a + m[1], 0);
        id = f.moves.find(m => (n -= m[1]) < 0)[0];
      }
      const us = this.alive('us');
      return this.act(id, us[Math.floor(this.rng() * us.length)].i);
    }
    finish(win, ev) {
      this.over = win ? 'win' : 'lose';
      const G = this.G, out = { t: 'end', win, xp: 0, coins: 0, ups: 0 };
      for (const u of this.units) if (u.side === 'us') { G.hp[u.key] = Math.max(.15, u.hp / u.hpMax); G.sp[u.key] = u.sp / (u.spMax || 1); }
      if (win) {
        for (const u of this.units) if (u.side === 'foe') { out.xp += D.foes[u.key].xp; out.coins += D.foes[u.key].coins; }
        G.coins += out.coins; out.ups = gainXp(G, out.xp);
        rest(G, out.ups ? 1 : .35);
      }
      ev.push(out);
    }
  }

  /* ---------- running the tower ---------- */
  const at = (G, i) => G.res.filter(r => r.at === i);
  const power = (G, r, use) => r.tier + (D.species[r.sp].likes === use ? 1 : 0);
  const slots = G => D.ranks[G.rank - 1].slots;
  const SWAP = 20;

  /* What one day will bring, with each floor's share, before you commit. */
  function forecast(G) {
    const out = { coins: 0, essence: 0, xp: 0, tonics: 0, forge: 0, danger: 0, comfort: 2 + G.comfort, visitors: 0, floors: [] };
    G.floors.forEach((f, i) => {
      if (i === 4) return;
      const rs = at(G, i);
      if (f.use === 'den') out.danger += 1 + rs.reduce((a, r) => a + r.tier, 0);
      if (f.use === 'town') out.comfort += 3 + rs.length;
      if (f.use === 'garden') out.comfort += 2;
    });
    const gap = out.danger - out.comfort;
    out.visitors = Math.max(1, Math.round(3 + G.rank * 2 + Math.min(out.danger, out.comfort) * 1.6 - Math.max(0, gap) * 1.5));
    out.mood = out.danger === 0 ? 'bored' : gap > 0 ? 'scared' : gap < -3 ? 'calm' : 'keen';
    G.floors.forEach((f, i) => {
      const o = { coins: 0, essence: 0, xp: 0, tonics: 0, forge: 0 };
      if (i < 4 && f.use !== 'none') {
        const p = at(G, i).reduce((a, r) => a + power(G, r, f.use), 0), fit = D.floors[i].fits === f.use ? 1.5 : 1;
        if (f.use === 'den') o.essence = Math.round((3 + p * 2 + out.visitors * .7) * fit);
        if (f.use === 'town') o.coins = Math.round(out.visitors * (1.6 + p * .35) * fit);
        if (f.use === 'garden') o.tonics = Math.min(3, Math.round((.7 + p * .25) * fit));
        if (f.use === 'school') o.xp = Math.round((9 + p * 5) * fit);
        if (f.use === 'forge') o.forge = Math.round((2 + p * 1.4) * fit);
      }
      out.floors.push(o);
      for (const k in o) out[k] += o[k];
    });
    out.coins += out.visitors;               /* gate fee */
    return out;
  }
  const forgeNeed = G => 8 + G.gear * 5;

  function passDay(G) {
    const f = forecast(G), news = [];
    G.day++; G.coins += f.coins; G.essence += f.essence; G.tonics = Math.min(9, G.tonics + f.tonics);
    const ups = f.xp ? gainXp(G, f.xp) : 0;
    G.forge += f.forge; let gear = 0;
    while (G.forge >= forgeNeed(G)) { G.forge -= forgeNeed(G); G.gear++; gear++; }
    for (const r of G.res) if (r.at >= 0 && r.tier < 2) {
      r.grow += D.species[r.sp].likes === G.floors[r.at].use ? 2 : 1;
      if (r.grow >= 6) { r.tier = 2; news.push({ t: 'evolve', sp: r.sp }); }
    }
    if (ups) news.push({ t: 'level', n: G.lv });
    if (gear) news.push({ t: 'gear', n: G.gear });
    rest(G);
    if (D.events[G.day]) G.event = G.day;
    return { ...f, news };
  }

  function setUse(G, i, use) {
    const f = G.floors[i]; if (i > 3 || f.use === use) return false;
    const cost = f.use === 'none' ? 0 : SWAP;
    if (G.coins < cost) return false;
    G.coins -= cost; f.use = use; return true;
  }
  const summonCost = (G, sp) => D.species[sp].cost + G.res.filter(r => r.sp !== 'warden').length * 6;
  function summon(G, sp) {
    const c = summonCost(G, sp); if (G.essence < c) return null;
    G.essence -= c; const r = { id: G.nextId++, sp, tier: 1, grow: 0, at: -1 };
    G.res.push(r); return r;
  }
  function place(G, id, where) {
    const r = G.res.find(x => x.id === id);
    if (where === 'party') { if (D.species[r.sp].fixed) return false; G.ally = id; r.at = -1; G.hp.ally = 1; G.sp.ally = 1; return true; }
    if (where >= 0 && (G.floors[where].use === 'none' || at(G, where).length >= slots(G))) return false;
    if (G.ally === id) G.ally = null;
    r.at = where; return true;
  }
  function nextRank(G) {
    const r = D.ranks[G.rank]; if (!r) return null;
    return { ...r, ok: G.lv >= r.need && G.coins >= r.cost };
  }
  function rankUp(G) { const r = nextRank(G); if (!r?.ok) return false; G.coins -= r.cost; G.rank++; return true; }

  function answer(G, pick) {
    const e = D.events[G.event][pick]; if (e.need && G.coins < e.need) return null;
    G.coins += e.coins || 0; G.comfort += e.comfort || 0;
    const ups = e.xp ? gainXp(G, e.xp) : 0; G.event = null;
    return { say: e.say, ups };
  }

  return { newGame, claimTower, skipToTower, xpNeed, gainXp, Battle, partyUnits, rest, forecast, passDay, setUse, summon, summonCost, place, at, slots, nextRank, rankUp, answer, forgeNeed, SWAP, MAX_FLAMES };
})();
if (typeof module !== 'undefined') module.exports = Sim;
