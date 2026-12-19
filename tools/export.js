// Builds the Windows game into builds/windows/Lanternspire.exe (one file,
// the game data embedded). Usage: npm run export
// Needs Godot's export templates for this exact version. Install them once in
// the editor: Editor > Manage Export Templates > Download and Install.
const fs = require('fs');
const os = require('os');
const path = require('path');
const { runGodot, importProject, PROJECT_DIR, GODOT } = require('./godot');

// "Godot_v4.8-stable_win64_console.exe" -> "4.8.stable", the templates' folder name.
function templateVersion() {
  const match = path.basename(GODOT).match(/v([\d.]+)-([a-z0-9]+)/);
  return match ? `${match[1]}.${match[2]}` : null;
}

const version = templateVersion();
const appData = process.env.APPDATA || path.join(os.homedir(), 'AppData', 'Roaming');
const templateDir = version && path.join(appData, 'Godot', 'export_templates', version);
if (templateDir && !fs.existsSync(path.join(templateDir, 'windows_release_x86_64.exe'))) {
  console.error(`Godot's export templates for ${version} are not installed (looked in ${templateDir}).`);
  console.error('Open the Godot editor, then Editor > Manage Export Templates > Download and Install.');
  process.exit(1);
}

const outputDir = path.join(PROJECT_DIR, 'builds', 'windows');
fs.mkdirSync(outputDir, { recursive: true });
importProject();
const { status, output } = runGodot(['--headless', '--export-release', 'Windows', 'builds/windows/Lanternspire.exe']);
const exe = path.join(outputDir, 'Lanternspire.exe');
if (status !== 0 || /SCRIPT ERROR|Parse Error/.test(output) || !fs.existsSync(exe)) {
  console.error('Export failed.');
  process.exit(1);
}
console.log(`Built ${exe} (${(fs.statSync(exe).size / 1e6).toFixed(0)} MB)`);
