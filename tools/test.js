// Runs every headless test. Usage: npm test
const { runGodot, importProject } = require('./godot');

importProject();
const { status, output } = runGodot(['--headless', '--script', 'res://tests/run_tests.gd']);

// Belt and braces: a script error that slipped past the runner still fails the run.
const hasScriptError = /SCRIPT ERROR|Parse Error/.test(output);
if (status !== 0 || hasScriptError) {
  console.error('\nTests FAILED');
  process.exit(1);
}
console.log('\nTests passed');
