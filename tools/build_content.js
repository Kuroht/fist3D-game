// Rebuilds content/data/*.tres from reference/data.js. Usage: npm run content
// Step 1 (Node): export data.js to JSON, because Godot can't run JavaScript.
// Step 2 (Godot): turn that JSON into typed Resource files.
const fs = require('fs');
const path = require('path');
const { runGodot, importProject } = require('./godot');

const outDir = path.join(__dirname, 'generated');
fs.mkdirSync(outDir, { recursive: true });
const data = require('../reference/data.js');
fs.writeFileSync(path.join(outDir, 'data.json'), JSON.stringify(data, null, 2));
console.log('Exported reference/data.js to tools/generated/data.json');

importProject();
const { status, output } = runGodot(['--headless', '--script', 'res://tools/build_content.gd']);
if (status !== 0 || /SCRIPT ERROR|Parse Error/.test(output)) {
  console.error('Building content FAILED');
  process.exit(1);
}
// Import again so Godot registers the new files.
importProject();
