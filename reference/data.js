/* Lanternspire: content only. Plain data with no logic, so it can be saved as
   JSON and loaded by Godot or Unreal later. */
const DATA = {
  types: {
    blade: 'Blade', blunt: 'Blunt', pierce: 'Pierce',
    fire: 'Fire', frost: 'Frost', light: 'Light',
  },

  /* to: foe | foes | ally | allies | self.  stat: which stat drives it. */
  skills: {
    lamp:     { name: 'Lamp strike', type: 'blunt', stat: 'atk', pow: 1, sp: 0, to: 'foe', basic: true, info: 'A swing of the lantern staff.' },
    kindle:   { name: 'Fire Ball', type: 'fire', stat: 'mag', pow: 1.55, sp: 4, to: 'foe', info: 'Hurls a ball of fire at one enemy.' },
    read:     { name: 'Appraise', stat: 'mag', sp: 2, to: 'foe', reveal: true, info: 'Sees through an enemy: reveals two weaknesses.' },
    radiance: { name: 'Holy Light', type: 'light', stat: 'mag', pow: 1.15, sp: 8, to: 'foes', info: 'Holy light rains on every enemy.' },

    hew:      { name: 'Hew', type: 'blade', stat: 'atk', pow: 1, sp: 0, to: 'foe', basic: true, info: 'A clean sword cut.' },
    cast:     { name: 'Spear Throw', type: 'pierce', stat: 'atk', pow: 1.5, sp: 4, to: 'foe', info: 'Throws a spear at one enemy.' },
    bulwark:  { name: 'Iron Wall', stat: 'atk', sp: 4, to: 'self', wall: 2, info: 'Draws every attack and takes 45% less damage for 2 rounds.' },
    whirl:    { name: 'Whirlwind Slash', type: 'blade', stat: 'atk', pow: 1.05, sp: 7, to: 'foes', info: 'A spinning cut through every enemy.' },

    loose:    { name: 'Loose', type: 'pierce', stat: 'atk', pow: 1.05, sp: 0, to: 'foe', basic: true, info: 'An arrow from the short bow.' },
    rime:     { name: 'Ice Arrow', type: 'frost', stat: 'mag', pow: 1.5, sp: 4, to: 'foe', info: 'Shoots an arrow of ice at one enemy.' },
    mend:     { name: 'Heal', stat: 'mag', pow: 1.9, sp: 5, to: 'ally', heal: true, info: 'Heals one ally.' },
    hail:     { name: 'Ice Storm', type: 'frost', stat: 'mag', pow: 1.1, sp: 8, to: 'foes', info: 'Ice shards rain on every enemy.' },
    vigil:    { name: 'Healing Circle', stat: 'mag', pow: 1.4, sp: 11, to: 'allies', heal: true, info: 'Heals the whole party.' },

    defend:   { name: 'Defend', sp: 0, to: 'self', guard: true, noFlame: true, info: 'Halves damage until your next turn. Gives 2 flames instead of 1.' },
    tonic:    { name: 'Tonic', sp: 0, to: 'ally', heal: true, pct: 0.5, item: 'tonics', noFlame: true, info: 'Restores half of an ally\'s health and some skill points.' },

    /* summons that join the party */
    bounce:   { name: 'Bounce', type: 'blunt', stat: 'atk', pow: 1, sp: 0, to: 'foe', basic: true, info: 'A heavy, wobbling slam.' },
    engulf:   { name: 'Engulf', stat: 'atk', sp: 4, to: 'self', wall: 2, info: 'Draws every attack and takes 45% less damage for 2 rounds.' },
    prick:    { name: 'Prick', type: 'pierce', stat: 'atk', pow: 1, sp: 0, to: 'foe', basic: true, info: 'A thorn jab.' },
    balm:     { name: 'Healing Spores', stat: 'mag', pow: 1.1, sp: 6, to: 'allies', heal: true, info: 'Heals the whole party a little.' },
    papercut: { name: 'Papercut', type: 'blade', stat: 'atk', pow: 1, sp: 0, to: 'foe', basic: true, info: 'A very sharp page.' },
    gospel:   { name: 'Holy Page', type: 'light', stat: 'mag', pow: 1.1, sp: 6, to: 'foes', info: 'Pages of holy light rain on every enemy.' },
    clang:    { name: 'Clang', type: 'blunt', stat: 'atk', pow: 1, sp: 0, to: 'foe', basic: true, info: 'A hammer blow.' },
    stoke:    { name: 'Flame Spit', type: 'fire', stat: 'mag', pow: 1.6, sp: 4, to: 'foe', info: 'Spits a ball of fire at one enemy.' },
    eruption: { name: 'Fire Rain', type: 'fire', stat: 'mag', pow: 1.2, sp: 8, to: 'foes', info: 'Fire rains on every enemy.' },

    /* enemy moves */
    f_slam:   { name: 'Slam', type: 'blunt', stat: 'atk', pow: 1, to: 'foe' },
    f_spore:  { name: 'Spore cloud', type: 'pierce', stat: 'atk', pow: 0.6, to: 'foes' },
    f_page:   { name: 'Page storm', type: 'blade', stat: 'atk', pow: 0.65, to: 'foes' },
    f_hammer: { name: 'Hot hammer', type: 'fire', stat: 'atk', pow: 1.35, to: 'foe' },
    f_key:    { name: 'Iron key', type: 'blunt', stat: 'atk', pow: 1.1, to: 'foe' },
    f_lift:   { name: 'Raises the great key', charge: 'f_lock', to: 'self', tell: 'Shatter it before it swings!' },
    f_lock:   { name: 'Lockdown', type: 'blunt', stat: 'atk', pow: 1.75, to: 'foes' },
    f_bite:   { name: 'Cold bite', type: 'frost', stat: 'atk', pow: 1.15, to: 'foe' },
    f_chime:  { name: 'Chime', type: 'light', stat: 'atk', pow: 0.7, to: 'foes' },
    f_swell:  { name: 'Draws in the tide', charge: 'f_wave', to: 'self', tell: 'Shatter it, or defend!' },
    f_wave:   { name: 'Undertow', type: 'frost', stat: 'atk', pow: 1.8, to: 'foes' },
  },

  /* skills: [id, party level needed] */
  heroes: {
    tobin: { name: 'Tobin', role: 'Lamplighter', hp: 64, hpG: 10, sp: 20, spG: 3, atk: 11, atkG: 1.7, mag: 13, magG: 2.1, def: 5, defG: .9, spd: 9, skills: [['lamp', 1], ['kindle', 1], ['read', 1], ['radiance', 3]] },
    maren: { name: 'Maren', role: 'Wall guard', hp: 86, hpG: 13, sp: 16, spG: 2, atk: 14, atkG: 2.2, mag: 6, magG: .8, def: 8, defG: 1.3, spd: 7, skills: [['hew', 1], ['cast', 1], ['bulwark', 2], ['whirl', 4]] },
    sefa:  { name: 'Sefa', role: 'Frost healer', hp: 56, hpG: 8.5, sp: 26, spG: 3.5, atk: 10, atkG: 1.5, mag: 14, magG: 2.2, def: 4, defG: .8, spd: 11, skills: [['loose', 1], ['rime', 1], ['mend', 1], ['hail', 4], ['vigil', 6]] },
  },

  foes: {
    gloop:     { name: 'Gloop', hp: 62, atk: 21, def: 3, spd: 5, guard: 2, weak: ['blade', 'fire'], xp: 11, coins: 5, moves: [['f_slam', 1]] },
    capling:   { name: 'Capling', hp: 72, atk: 24, def: 4, spd: 8, guard: 2, weak: ['fire', 'pierce'], xp: 13, coins: 7, moves: [['f_slam', 3], ['f_spore', 2]] },
    pagewing:  { name: 'Pagewing', hp: 84, atk: 31, def: 4, spd: 12, guard: 3, weak: ['pierce', 'light', 'fire'], xp: 16, coins: 9, moves: [['f_slam', 3], ['f_page', 2]] },
    imp:       { name: 'Cinder imp', hp: 132, atk: 38, def: 7, spd: 9, guard: 3, weak: ['frost', 'blunt'], xp: 20, coins: 12, moves: [['f_slam', 2], ['f_hammer', 2]] },
    warden:    { name: 'Hollow Warden', hp: 1050, atk: 40, def: 9, spd: 8, guard: 6, weak: ['light', 'frost', 'pierce'], xp: 80, coins: 80, boss: true, cycle: ['f_key', 'f_key', 'f_lift'] },
    drownling: { name: 'Drownling', hp: 250, atk: 66, def: 9, spd: 11, guard: 3, weak: ['blade', 'fire', 'light'], xp: 30, coins: 20, moves: [['f_bite', 3], ['f_slam', 2]] },
    chimer:    { name: 'Chimer', hp: 215, atk: 58, def: 8, spd: 13, guard: 4, weak: ['blunt', 'pierce'], xp: 32, coins: 22, moves: [['f_chime', 2], ['f_bite', 2]] },
    tidebell:  { name: 'The Tidebell', hp: 2900, atk: 70, def: 12, spd: 10, guard: 8, weak: ['blunt', 'fire', 'blade'], xp: 220, coins: 250, boss: true, cycle: ['f_chime', 'f_bite', 'f_swell'] },
  },

  /* The floors you climb are the floors you later run. fits = the use it is naturally good at. */
  floors: [
    { name: 'Mossy cellar', theme: 'cellar', fits: 'garden', fights: [['gloop', 'gloop']], chest: { tonics: 2 } },
    { name: 'Fungus hall', theme: 'fungus', fits: 'den', fights: [['capling', 'gloop'], ['capling', 'gloop', 'capling']], chest: { coins: 25 } },
    { name: 'Flooded library', theme: 'library', fits: 'school', fights: [['pagewing', 'capling'], ['pagewing', 'capling', 'pagewing']], chest: { tonics: 2 } },
    { name: 'Cold forge', theme: 'forge', fits: 'forge', fights: [['imp', 'pagewing'], ['imp', 'pagewing', 'imp']], chest: { gear: 1 } },
    { name: 'Core chamber', theme: 'core', fights: [['warden']] },
  ],

  expedition: {
    name: 'The Drowned Carillon',
    rule: 'The bell tolls every third round. Anyone not defending is hurt, and every enemy recovers guard.',
    floors: [
      { name: 'Tidal steps', theme: 'drowned', fights: [['drownling', 'chimer']], chest: { tonics: 2 } },
      { name: 'Rope loft', theme: 'drowned', fights: [['chimer', 'drownling', 'chimer']] },
      { name: 'Belfry', theme: 'drowned', fights: [['tidebell']] },
    ],
  },

  uses: {
    none:   { name: 'Empty', info: 'Nothing here yet.' },
    den:    { name: 'Monster den', info: 'Adventurers come to fight. Makes essence, raises danger.' },
    town:   { name: 'Town', info: 'Inns and stalls. Makes coins, raises comfort.' },
    garden: { name: 'Garden', info: 'Brews tonics for the party, raises comfort.' },
    school: { name: 'School', info: 'Trains the party. Gives experience every day.' },
    forge:  { name: 'Forge', info: 'Improves the party\'s weapons and armour over time.' },
  },

  species: {
    gloop:    { name: 'Gloop', evo: 'Great Gloop', cost: 20, likes: 'garden', role: 'Tank', hp: 80, hpG: 12, sp: 14, spG: 2, atk: 12, atkG: 1.9, mag: 6, magG: 1, def: 8, defG: 1.3, spd: 5, skills: ['bounce', 'engulf'], evoSkill: null },
    capling:  { name: 'Capling', evo: 'Elder Capling', cost: 25, likes: 'den', role: 'Healer', hp: 58, hpG: 9, sp: 22, spG: 3, atk: 10, atkG: 1.6, mag: 12, magG: 2, def: 5, defG: .9, spd: 8, skills: ['prick', 'balm'], evoSkill: null },
    pagewing: { name: 'Pagewing', evo: 'Folio Moth', cost: 30, likes: 'school', role: 'Light mage', hp: 50, hpG: 8, sp: 22, spG: 3, atk: 11, atkG: 1.8, mag: 13, magG: 2.1, def: 4, defG: .8, spd: 13, skills: ['papercut', 'gospel'], evoSkill: null },
    imp:      { name: 'Cinder imp', evo: 'Furnace Imp', cost: 35, likes: 'forge', role: 'Fire striker', hp: 62, hpG: 10, sp: 18, spG: 3, atk: 14, atkG: 2.2, mag: 13, magG: 2.1, def: 6, defG: 1, spd: 10, skills: ['clang', 'stoke'], evoSkill: 'eruption' },
    warden:   { name: 'Hollow Warden', evo: 'Hollow Warden', cost: 0, likes: 'den', role: 'Guardian', fixed: true },
  },

  ranks: [
    { need: 0, cost: 0, slots: 2 },
    { need: 6, cost: 110, slots: 3 },
    { need: 8, cost: 260, slots: 4 },
  ],

  events: {
    2: { who: 'sefa', title: 'A lost adventurer', text: 'A girl with a wooden sword has been going round and round the fungus hall since yesterday. She is hungry and very embarrassed.',
         a: { label: 'Walk her out for free', say: 'She tells everyone. Comfort rises for good.', comfort: 2 },
         b: { label: 'Charge a rescue fee', say: 'She pays, and takes the long way home.', coins: 35 } },
    4: { who: 'tobin', title: 'Writing inside the core', text: 'There are scratches on the inside of the core crystal. A travelling scholar thinks she can read them, but she wants paying.',
         a: { label: 'Pay 30 coins', need: 30, coins: -30, xp: 45, say: '"Eighth keeper. The other towers were not built to be climbed. They were built to hold the bell down." The party learns a lot from her.' },
         b: { label: 'Send her away', say: 'She shrugs, and copies the scratches into her notebook anyway.' } },
    6: { who: 'maren', title: 'Old friends at the gate', text: 'Four guards from the old wall are at the gate. They heard Maren was here and want to spar.',
         a: { label: 'Open the yard to them', say: 'Everyone is bruised and happy.', xp: 60 },
         b: { label: 'Sell them ale instead', say: 'They drink the cellar dry.', coins: 50 } },
  },

  talk: {
    intro: [
      ['tobin', 'The lamp on top of this tower went out eleven days ago. Nobody else is coming to light it, so I suppose it is me.'],
      ['maren', 'You, a stick and a lamp. I counted three things wrong with that plan before breakfast.'],
      ['tobin', 'You came anyway.'],
      ['maren', 'Somebody has to carry you back down. Stay behind me.'],
    ],
    sefa: [
      ['sefa', 'Do not step on the blue ones. They scream, and then everything else wakes up.'],
      ['maren', 'Who are you, and how long have you been in here?'],
      ['sefa', 'Sefa. I pick frostcap for the clinic. I have been stuck since the light went out.'],
      ['tobin', 'We are going up. You could come with us.'],
      ['sefa', 'Up. Fine. At least it is drier.'],
    ],
    library: [
      ['sefa', 'Somebody wrote all of this by hand. Every shelf is a list of names.'],
      ['tobin', 'Keepers. Seven of them.'],
    ],
    warden: [
      ['maren', 'That armour is empty. Why is it looking at us?'],
      ['warden', 'THE SEVENTH KEEPER IS GONE. THE DOOR IS SHUT. LEAVE THE LAMP.'],
      ['tobin', 'I can\'t do that. It is my job to light it.'],
    ],
    claim: [
      ['warden', 'A LAMPLIGHTER. NOT A KING THIS TIME.'],
      ['warden', 'THEN THE FLOORS ARE YOURS. I WILL HOLD THE ONE YOU GIVE ME.'],
      ['tobin', 'The floors? All of them?'],
      ['maren', 'Congratulations. You own a cellar full of slimes.'],
      ['sefa', 'And a forge, and a library. We could do something with this.'],
    ],
    carillon: [
      ['sefa', 'The whole tower is under the sea, and it is still ringing.'],
      ['maren', 'Listen to the bell. Every third beat, get your shield up.'],
    ],
    tidebell: [
      ['tobin', 'It isn\'t guarding the bell. It is the bell.'],
    ],
    ending: [
      ['tobin', 'It stopped ringing.'],
      ['sefa', 'Look at the horizon. Two lamps lit. I can see where a third one should be.'],
      ['maren', 'Of course you can. Give me one day off first.'],
    ],
  },
};
if (typeof module !== 'undefined') module.exports = DATA;
