// Makes the placeholder sounds into game/audio/. Usage: npm run sounds [-- --force]
// Without --force, files that already exist are kept (so your own sounds are safe).
const { runGodot, importProject } = require('./godot');

const force = process.argv.includes('--force');
importProject();
const args = ['--headless', '--script', 'res://tools/make_placeholder_sounds.gd'];
if (force) args.push('--', '--force');
const { status, output } = runGodot(args);
if (status !== 0 || /SCRIPT ERROR|Parse Error/.test(output)) process.exit(1);
importProject();
