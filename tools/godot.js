// Finds the Godot executable and runs it. Shared by the other tool scripts.
// Set the GODOT environment variable to use a different Godot build.
const { spawnSync } = require('child_process');
const path = require('path');

const PROJECT_DIR = path.resolve(__dirname, '..');
// The "_console" build prints to the terminal, which headless runs need.
const GODOT = process.env.GODOT || 'F:/Godot_v4.8/Godot_v4.8-stable_win64_console.exe';

// Runs Godot with the given arguments in the project folder.
// Returns { status, output } and also prints the output unless quiet is set.
function runGodot(args, { quiet = false } = {}) {
  const result = spawnSync(GODOT, ['--path', PROJECT_DIR, ...args], {
    encoding: 'utf8',
    maxBuffer: 64 * 1024 * 1024,
  });
  if (result.error) {
    console.error(`Could not start Godot at ${GODOT}: ${result.error.message}`);
    process.exit(1);
  }
  const output = (result.stdout || '') + (result.stderr || '');
  if (!quiet) process.stdout.write(output);
  return { status: result.status, output };
}

// Godot only knows about new class_name scripts after it has scanned the
// project ("import"). Run this before any headless script.
function importProject() {
  return runGodot(['--headless', '--import'], { quiet: true });
}

module.exports = { runGodot, importProject, PROJECT_DIR, GODOT };
