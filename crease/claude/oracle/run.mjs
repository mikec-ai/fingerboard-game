// One command to rerun everything.
//   node crease/claude/oracle/run.mjs              quick run (a few minutes)
//   node crease/claude/oracle/run.mjs --long       long run (about 40 minutes; needs ~8 GB)
//   add --controls to also run the negative controls (mutants), --complexity for the work-count tables
// Seeds are fixed inside each script; output is deterministic except timings.
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url));
const LONG = process.argv.includes('--long');
const steps = [
  ['selftest.mjs', false], ['claims.mjs', false], ['lemma-spacing.mjs', true],
  ['diff-fixed.mjs', true], ['diff-mixed.mjs', true], ['diff-cuts.mjs', true], ['diff-repair.mjs', true],
  ['diff-shortmixed.mjs', true], ['diff-deep.mjs', true], ['diff-affine.mjs', true], ['attack-bounds.mjs', true],
  ['checker-fuzz.mjs', true], ['diff-internals.mjs', true], ['diff-large.mjs', true],
];
if (process.argv.includes('--complexity')) steps.push(['complexity.mjs', true]);
if (process.argv.includes('--controls')) steps.push(['controls.mjs', false]);
fs.mkdirSync(path.join(here, 'out'), { recursive: true });
const log = path.join(here, 'out', (LONG ? 'run-long' : 'run-quick') + (process.argv.includes('--controls') ? '-controls' : '') + '.txt');
fs.writeFileSync(log, '');
let failed = 0;
for (const [script, takesLong] of steps) {
  const t = Date.now();
  const args = ['--max-old-space-size=8000', '--disable-warning=ExperimentalWarning', path.join(here, script)];
  if (LONG && takesLong) args.push('--long');
  const r = spawnSync(process.execPath, args, { encoding: 'utf8', maxBuffer: 1 << 28 });
  const secs = ((Date.now() - t) / 1000).toFixed(1);
  fs.appendFileSync(log, `### ${script}${LONG && takesLong ? ' --long' : ''}  (${secs}s, exit ${r.status})\n${r.stdout}${r.stderr}\n`);
  const fails = (r.stdout.match(/FAIL /g) ?? []).length;
  console.log(`${r.status === 0 ? 'ok  ' : 'FAIL'} ${script.padEnd(22)} ${secs.padStart(7)}s  ${r.status === 0 ? '' : (r.stdout + r.stderr).split('\n').filter((l) => /FAIL|Error/.test(l)).slice(0, 3).join(' | ').slice(0, 300)}`);
  if (r.status !== 0) failed++;
}
console.log(failed ? `${failed} script(s) reported discrepancies; see ${log}` : `all ${steps.length} scripts clean; full output in ${log}`);
process.exitCode = failed ? 1 : 0;
