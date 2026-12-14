// Negative controls: the harness must FAIL on deliberately broken solvers.
// Each mutant is a copy of Codex's sources with one small edit; the relevant
// differential script is rerun against it (CREASE_ROOT) and must exit 1.
// A mutant that survives means the harness is blind there.
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const crease = path.resolve(here, '../..');
const DIRS = ['lab', 'strip', 'mixed', 'frontier', 'review', 'review/explore'];

const mutants = [
  ['sparse: midpoint legality off by one', 'lab/sparse.mjs', 'radius[l+w/2]>=w/2', 'radius[l+w/2]>w/2', 'diff-fixed.mjs'],
  ['sparse: heavy hinge window ignores radius', 'lab/sparse.mjs', 'if (w-u<=Math.min(u,radius[h])) {', 'if (w-u<=u) {', 'diff-fixed.mjs'],
  ['dyadic: left reach ignores room on the right', 'lab/dyadic.mjs', 'L.reach(l,Math.max(h-left[h],2*h-r))', 'L.reach(l,h-left[h])', 'diff-fixed.mjs'],
  ['dyadic: jump chain may leave the scale', 'lab/dyadic.mjs', 'if (y>h && y-l>=2*b)', 'if (y>h)', 'diff-fixed.mjs'],
  ['limits: overhang allowed on the wrong side', 'lab/limits.mjs', 'if (gaps[h-k]<gaps[h+k-1]) right[h]--', 'if (gaps[h-k]>gaps[h+k-1]) right[h]--', 'diff-fixed.mjs'],
  ['limits: 32-bit window keeps scanning past a clash in the next word', 'lab/limits.mjs', 'for (let k=1; k<cap; k+=32) {', 'for (let k=1; k<cap; k+=33) {', 'diff-fixed.mjs'],
  ['two-ends: tie broken without checking cost', 'strip/two-ends.ts', 'const takeLeft = cost[a][hi] <= cost[lo][b]', 'const takeLeft = cost[a][hi] <= cost[lo][b] + 1', 'diff-fixed.mjs'],
  ['scan: transferred pin keeps its sign', 'review/scan.mjs', "pins[to]=from==='V' ? 'M' : 'V'", 'pins[to]=from', 'diff-mixed.mjs'],
  ['scan: equal end panels treated as smaller-left regardless of policy... inner width check skipped', 'review/scan.mjs', 'if (gaps[h-d]!==gaps[h+d-1]) return null', 'if (d>3 && gaps[h-d]!==gaps[h+d-1]) return null', 'diff-mixed.mjs'],
  ['ordinal: inner radius requirement relaxed', 'mixed/linear.ts', 'if (k > room || radius[h] < k-1) return false', 'if (k > room || radius[h] < k-2) return false', 'diff-mixed.mjs'],
  ['assignments: parity ignored', 'mixed/assignments.ts', "const vote = Number(sign === 'V') ^ groups!.parity[i]", "const vote = Number(sign === 'V')", 'diff-mixed.mjs'],
  ['mixedIndex: equal panel does not end visibility', 'frontier/mixed.mjs', 'if (gaps[i]===gaps[j]) break', 'if (false) break', 'diff-cuts.mjs'],
  ['mixedIndex: unknown sign never fixed after a merge', 'frontier/mixed.mjs', 'pin[y]=-pin[x]', 'pin[y]=pin[y]', 'diff-deep.mjs'],
  ['mixedIndex: left representative not updated', 'frontier/mixed.mjs', 'pin[x]=pin[x] || -pin[y]', 'pin[x]=pin[x]', 'diff-deep.mjs'],
  ['mixedIndex: min-list splice dropped', 'frontier/mixed.mjs', 'if (!a) nextMin[x]=ends[i]+1', 'if (false) nextMin[x]=ends[i]+1', 'diff-deep.mjs'],
  ['mixedIndex: max-list splice dropped', 'frontier/mixed.mjs', 'if (!b) nextMax[y]=ends[j-1]', 'if (false) nextMax[y]=ends[j-1]', 'diff-deep.mjs'],
  ['mixedIndex: window symmetry never checked', 'frontier/mixed.mjs', 'radius[h]<h-s-1) blocked=s', 'false) blocked=s', 'diff-cuts.mjs'],
  ['mixedIndex: equal pins accepted in deep windows', 'frontier/mixed.mjs', 'if (pin[x]===pin[y]) { blocked=s; break }', 'if (pin[x]===pin[y] && t-s<12) { blocked=s; break }', 'diff-affine.mjs'],
  ['rank: price delta not negated on the right representative', 'frontier/rank.mjs', 'delta[y]=-d', 'delta[y]=d', 'diff-deep.mjs'],
  ['rank: merges straddling the cut not excluded', 'frontier/rank.mjs', 'inside(l,r,gap) { return end[r]-start[l]+start[gap]-end[gap+1] }', 'inside(l,r,gap) { return end[r]-start[l] }', 'diff-cuts.mjs'],
  ['rmq: wrong block boundary', 'frontier/rmq.mjs', 'if (a===b) return local(l,r)', 'if (a===b || b===a+1) return local(l,r)', 'diff-cuts.mjs'],
  ['windows: off-by-one in opening test', 'lab/windows.mjs', 'while (size && A[stack[size-1]]<=r) size--', 'while (size && A[stack[size-1]]<r) size--', 'diff-cuts.mjs'],
  ['repair: parity ignored', 'mixed/repair.ts', 'const sign = bit ^ tree.parity[i]', 'const sign = bit', 'diff-repair.mjs'],
  ['load: loads summed per mark instead of per class', 'mixed/load.ts', 'sums[root[i+1]] += BigInt(weights[i])', 'sums[i+1] += BigInt(weights[i])', 'diff-repair.mjs'],
  ['shortestMixed: dominance compares against free marks', 'review/mixed.mjs', "if(other==='?') return false", "if(other==='?') continue", 'diff-shortmixed.mjs'],
  ['shortestMixed: quotient drops two pins of a parity', 'review/mixed.mjs', "if(count===1) a[first]='?'", "if(count<=2) a[first]='?'", 'diff-shortmixed.mjs'],
  ['shortestMixed: side closed after any legal child', 'review/mixed.mjs', 'if(!child.added) closed[side]=true', 'closed[side]=true', 'diff-shortmixed.mjs'],
  ['capacityBound: one allocation must fit both ways', 'review/explore/span.mjs', 'return turns + Number(!oddFirst && !evenFirst)', 'return turns + Number(!oddFirst || !evenFirst)', 'diff-shortmixed.mjs'],
  ['spanBound: free mark treated as mountain', 'review/explore/span.mjs', "const down = sign === 'V' ? 1 : -1", "const down = sign === 'M' ? -1 : 1", 'attack-bounds.mjs'],
];

function copyTree(dst) {
  for (const d of DIRS) {
    fs.mkdirSync(path.join(dst, d), { recursive: true });
    for (const f of fs.readdirSync(path.join(crease, d))) if (/\.(mjs|ts)$/.test(f) && !/\.test\./.test(f)) fs.copyFileSync(path.join(crease, d, f), path.join(dst, d, f));
  }
}
const only = process.argv[2];
let killed = 0, survived = 0;
const base = path.join(here, 'mutants-ctl');
fs.rmSync(base, { recursive: true, force: true });
for (let i = 0; i < mutants.length; i++) {
  const [name, file, from, to, script] = mutants[i];
  if (only && !name.includes(only)) continue;
  const dst = path.join(base, 'm' + i);
  copyTree(dst);
  const p = path.join(dst, file), src = fs.readFileSync(p, 'utf8');
  if (src.split(from).length !== 2) { console.log(`?? mutant ${i} pattern not found exactly once: ${name}`); survived++; continue; }
  fs.writeFileSync(p, src.replace(from, to));
  const r = spawnSync(process.execPath, [path.join(here, script)], { env: { ...process.env, CREASE_ROOT: dst, CREASE_FAILFAST: '1' }, encoding: 'utf8', maxBuffer: 1 << 26 });
  const line = (r.stdout.split('\n').find((l) => l.startsWith('FAILFAST')) ?? r.stderr.split('\n').find((l) => /Error/.test(l)) ?? '').slice(0, 150);
  if (r.status !== 0) { killed++; console.log(`killed   [${script}] ${name}\n           ${line}`); }
  else { survived++; console.log(`SURVIVED [${script}] ${name}`); }
}
fs.rmSync(base, { recursive: true, force: true });
console.log(`controls: ${killed} mutants killed, ${survived} survived`);
process.exitCode = survived ? 1 : 0;
