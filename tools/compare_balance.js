// Runs the balance bot in Node (reference/balance.js) and in Godot
// (tools/balance.gd) and prints the win rates side by side. Usage: npm run balance
const { spawnSync } = require('child_process');
const path = require('path');
const { runGodot, importProject } = require('./godot');

const ROW = /^(\S.*?)\s+win\s+(\d+)%\s+rounds\s+([\d.]+)\s+hp left\s+(\d+)%\s+lv\s+([\d.]+)/;

// Splits bot output into { careful: [...rows], sloppy: [...rows] } plus the manage log.
function parse(output) {
  const tables = { careful: [], sloppy: [] }, log = [];
  let current = null;
  for (const line of output.split(/\r?\n/)) {
    if (line.startsWith('--- ')) { current = line.slice(4).trim(); continue; }
    if (/^d\d+ vis/.test(line)) { log.push(line.trim()); continue; }
    const match = line.match(ROW);
    if (current && match) tables[current].push({ name: match[1], win: +match[2], line: line.trim() });
  }
  return { tables, log };
}

console.log('Running node reference/balance.js ...');
const node = spawnSync('node', [path.join(__dirname, '..', 'reference', 'balance.js')], { encoding: 'utf8' });
console.log('Running Godot tools/balance.gd (this takes a while) ...');
importProject();
const started = Date.now();
const godot = runGodot(['--headless', '--script', 'res://tools/balance.gd'], { quiet: true });
console.log(`Godot finished in ${((Date.now() - started) / 1000).toFixed(0)} s\n`);

const js = parse(node.stdout), gd = parse(godot.output);
let worst = 0, identical = true;
for (const table of ['careful', 'sloppy']) {
  console.log(`--- ${table}`);
  console.log('row'.padEnd(22), 'node win', 'godot win', 'diff');
  js.tables[table].forEach((row, i) => {
    const other = gd.tables[table][i] || { win: NaN, line: '' };
    const diff = other.win - row.win;
    worst = Math.max(worst, Math.abs(diff));
    if (row.line !== other.line) identical = false;
    console.log(row.name.padEnd(22), String(row.win + '%').padStart(8), String(other.win + '%').padStart(9), String(diff).padStart(4));
  });
}
const logsMatch = js.log.join('\n') === gd.log.join('\n');
console.log(`\nLargest win-rate gap: ${worst} points (limit 5).`);
console.log(`Every line identical (rounds, hp, level too): ${identical ? 'yes' : 'no'}`);
console.log(`Tower management log identical: ${logsMatch ? 'yes' : 'no'}`);

// Rules v2 (Tobin's cheats) have no JS reference: show them next to the JS
// rules instead, so you can see how much easier the cheats make each fight.
console.log('\nRunning Godot tools/balance.gd -- --cheats (rules v2) ...');
const v2 = parse(runGodot(['--headless', '--script', 'res://tools/balance.gd', '--', '--cheats'], { quiet: true }).output);
for (const table of ['careful', 'sloppy']) {
  console.log('--- ' + table + ' (rules v2)');
  console.log('row'.padEnd(22), ' js win', ' v2 win', 'change');
  gd.tables[table].forEach((row, i) => {
    const other = v2.tables[table][i] || { win: NaN };
    console.log(row.name.padEnd(22), String(row.win + '%').padStart(7), String(other.win + '%').padStart(7), String(other.win - row.win).padStart(6));
  });
}

if (worst > 5 || Number.isNaN(worst)) process.exit(1);
