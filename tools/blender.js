// Runs a Blender Python script from tools/blender/ in the background and waits
// for it. Blender from the Microsoft Store starts through a launcher that
// returns at once and prints nothing, so the script writes a log file and a
// "done" marker, which this waits for and then prints.
// Usage: node tools/blender.js <script.py> [args for the script...]
// Set BLENDER to use another Blender executable.
const { spawnSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const PROJECT_DIR = path.resolve(__dirname, '..');
const BLENDER = process.env.BLENDER ||
  path.join(process.env.LOCALAPPDATA || '', 'Microsoft', 'WindowsApps', 'blender-launcher.exe');
// Rendering every character can take a while.
const TIMEOUT_SECONDS = 1800;

// Starts Blender on a script; resolves with true when the script reports success.
function runBlender(scriptName, scriptArgs) {
  const workDir = fs.mkdtempSync(path.join(os.tmpdir(), 'lanternspire-blender-'));
  const logFile = path.join(workDir, 'log.txt');
  const doneFile = path.join(workDir, 'done.txt');
  const script = path.join(PROJECT_DIR, 'tools', 'blender', scriptName);
  const args = ['--background', '--factory-startup', '--python', script, '--',
    '--project', PROJECT_DIR, '--log', logFile, '--done', doneFile, ...scriptArgs];
  const started = spawnSync(BLENDER, args, { stdio: 'inherit' });
  if (started.error) {
    console.error(`Could not start Blender at ${BLENDER}: ${started.error.message}`);
    return false;
  }
  const waitedOk = waitForFile(doneFile, TIMEOUT_SECONDS);
  if (fs.existsSync(logFile)) process.stdout.write(fs.readFileSync(logFile, 'utf8'));
  if (!waitedOk) {
    console.error(`Blender did not finish within ${TIMEOUT_SECONDS} s.`);
    return false;
  }
  return fs.readFileSync(doneFile, 'utf8').trim() === 'ok';
}

// Checks once a second until the file exists or the time runs out.
function waitForFile(file, seconds) {
  for (let second = 0; second < seconds; second++) {
    if (fs.existsSync(file)) return true;
    spawnSync(process.execPath, ['-e', 'setTimeout(() => {}, 1000)']);
  }
  return false;
}

if (require.main === module) {
  const [scriptName, ...scriptArgs] = process.argv.slice(2);
  process.exit(runBlender(scriptName, scriptArgs) ? 0 : 1);
}

module.exports = { runBlender };
