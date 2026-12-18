// Starts the game in a window, saves a screenshot, and quits.
// Usage: npm run screenshot -- [file name] [--hold=move_right] [--frames=90]
//   file name  defaults to latest.png, saved in screenshots/
//   --hold     input actions to hold down until the shot (to test walking)
//   --frames   frames to wait before the shot (default 30)
const fs = require('fs');
const path = require('path');
const { runGodot, importProject, PROJECT_DIR } = require('./godot');

const options = process.argv.slice(2);
const fileName = options.find(option => !option.startsWith('--')) || 'latest.png';
const passThrough = options.filter(option => option.startsWith('--'));
const outDir = path.join(PROJECT_DIR, 'screenshots');
fs.mkdirSync(outDir, { recursive: true });
// .gdignore tells Godot not to import the screenshots as game assets.
fs.writeFileSync(path.join(outDir, '.gdignore'), '');
const outPath = path.join(outDir, fileName).replace(/\\/g, '/');
if (fs.existsSync(outPath)) fs.unlinkSync(outPath);

importProject();
// Not headless: the screenshot needs the real renderer.
// Everything after "--" is for the game itself (read by game/debug/auto_screenshot.gd).
runGodot(['--', `--screenshot=${outPath}`, ...passThrough]);
if (!fs.existsSync(outPath)) {
  console.error('No screenshot was saved.');
  process.exit(1);
}
console.log('Saved ' + outPath);
