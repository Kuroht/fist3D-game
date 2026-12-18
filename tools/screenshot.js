// Starts the game in a window, saves a screenshot, and quits.
// Usage: npm run screenshot -- [file name]   (default: screenshots/latest.png)
const fs = require('fs');
const path = require('path');
const { runGodot, importProject, PROJECT_DIR } = require('./godot');

const fileName = process.argv[2] || 'latest.png';
const outDir = path.join(PROJECT_DIR, 'screenshots');
fs.mkdirSync(outDir, { recursive: true });
const outPath = path.join(outDir, fileName).replace(/\\/g, '/');

importProject();
// Not headless: the screenshot needs the real renderer.
// Everything after "--" is for the game itself (read by game/debug/auto_screenshot.gd).
runGodot(['--', `--screenshot=${outPath}`]);
if (!fs.existsSync(outPath)) {
  console.error('No screenshot was saved.');
  process.exit(1);
}
console.log('Saved ' + outPath);
