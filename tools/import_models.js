// Copies the Quaternius models the game uses from the pack zips into
// game/art/models/quaternius/. Usage: npm run models
// The zips are read from the ASSETS folder (default F:/Assets).
const { runGodot, importProject } = require('./godot');

importProject();
const { status, output } = runGodot(['--headless', '--script', 'res://tools/import_models.gd']);
if (status !== 0 || /SCRIPT ERROR|Parse Error/.test(output)) process.exit(1);
importProject();
