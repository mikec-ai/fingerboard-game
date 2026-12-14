// Does Codex's OWN test suite notice bugs that my harness notices?
// Copies the whole crease/ tree (minus claude/) into ./mutants/suite-N, plants
// one bug, and runs Codex's checks there: frontier/check.mjs (full: all 48.7M
// sections through 7 panels, prices, baselines) and review/check.mjs.
// "SURVIVED" = Codex's suite stays green on a broken solver.
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url));
const crease = path.resolve(here, '../..');
const mutants = [
  // each of these is killed by diff-deep.mjs on the 10-panel geometry 3,2,1,1,2,2,1,1,2,3
  ['mixedIndex: right-hand class representative never learns its sign', 'frontier/mixed.mjs', 'pin[y]=-pin[x]', 'pin[y]=pin[y]'],
  ['mixedIndex: left-hand class representative never learns its sign', 'frontier/mixed.mjs', 'pin[x]=pin[x] || -pin[y]', 'pin[x]=pin[x]'],
  ['rank: price delta not negated on the right representative', 'frontier/rank.mjs', 'delta[y]=-d', 'delta[y]=d'],
  // control: a crude bug that Codex's suite must catch
  ['control: equal panel does not end visibility', 'frontier/mixed.mjs', 'if (gaps[i]===gaps[j]) break', 'if (false) break'],
];
const checks = [['frontier/check.mjs', []], ['review/check.mjs', []], ['lab/check.mjs', ['--quick']]];
const base = path.join(here, 'mutants');
fs.rmSync(base, { recursive: true, force: true });
for (let i = 0; i < mutants.length; i++) {
  const [name, file, from, to] = mutants[i];
  const dst = path.join(base, 'suite-' + i, 'crease');
  fs.mkdirSync(dst, { recursive: true });
  for (const e of fs.readdirSync(crease)) if (e !== 'claude') fs.cpSync(path.join(crease, e), path.join(dst, e), { recursive: true });
  const p = path.join(dst, file), src = fs.readFileSync(p, 'utf8');
  if (src.split(from).length !== 2) { console.log('?? pattern not found: ' + name); continue; }
  fs.writeFileSync(p, src.replace(from, to));
  console.log(`mutant: ${name}`);
  for (const [check, args] of checks) {
    const t = Date.now();
    const r = spawnSync(process.execPath, [path.join(dst, check), ...args], { cwd: path.dirname(dst), encoding: 'utf8', maxBuffer: 1 << 28, timeout: 45 * 60 * 1000 });
    const status = r.error ? 'TIMEOUT/ERROR ' + r.error.code : r.status === 0 ? 'SURVIVED (suite green)' : 'killed (suite red)';
    const hint = r.status === 0 ? '' : ((r.stderr || '') + (r.stdout || '')).split('\n').filter((l) => /Error|Wrong|not ok|assert/i.test(l)).slice(0, 2).join(' | ').slice(0, 220);
    console.log(`   ${check.padEnd(20)} ${status}  ${((Date.now() - t) / 1000).toFixed(0)}s  ${hint}`);
  }
}
fs.rmSync(base, { recursive: true, force: true });
