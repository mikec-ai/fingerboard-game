// Independent cap-enforcing replay for K-capped folding in model A (carried tips by default).
// Shares no code with capfold.py.  Written from the model statement:
//   paper = the whole integer line, sites 1..n are the only points allowed to bend;
//   a phase starts flat; a turn (H, s) reflects everything strictly left of H about H;
//   every site on H whose two neighbours are on opposite sides (a straight layer) is creased
//   with sense s if the layer runs left-to-right, -s otherwise; a site on H whose neighbours
//   coincide is an old tip: left alone (carried) or an error (--strict);
//   no straight layer on H may be a non-site (the two rays);  a turn must crease something;
//   CAP: a turn may crease at most K straight layers;  last write wins across phases.
// File format (text):  line 1: n K ; line 2: target word over M,V  (or "uniform" / "pleat");
//   then one phase per line: "H,s H,s ..." with s in {1,-1}.
// Usage: node check.mjs prog.txt [more.txt ...] [--strict] [--full] [--thickness] [--cap K' | --capdelta D]
// One output line per file (JSON if accepted, 'ILLEGAL: ...' if not); exit code 1 if any file is rejected.
// --capdelta D replays every file under its own K plus D (D = -1: the cap lowered by one).
// --full disables the window optimisation (simulate all n+2 points in every phase).
// Window optimisation: with lo/hi the least/greatest hinge of a phase and R = hi - lo, material
// left of lo-R-1 lands beyond hi at the first turn and material right of hi+R+1 never moves, so
// neither can meet a hinge; the code ASSERTS this (boundary points > hi) instead of trusting it.
import { readFileSync } from 'node:fs'
const args = process.argv.slice(2)
const strict = args.includes('--strict'), full = args.includes('--full'), thick = args.includes('--thickness')
const capArg = args.includes('--cap') ? Number(args[args.indexOf('--cap') + 1]) : null
const capDelta = args.includes('--capdelta') ? Number(args[args.indexOf('--capdelta') + 1]) : 0
const files = args.filter((a, i) => !a.startsWith('--') && !(i > 0 && (args[i - 1] === '--cap' || args[i - 1] === '--capdelta')))
class Illegal extends Error {}
const fail = msg => { throw new Illegal(msg) }
function checkFile(file) {
  const lines = readFileSync(file, 'utf8').split('\n').filter(l => l.length)
  const [n, K0] = lines[0].split(' ').map(Number)
  const K = capArg !== null ? capArg : K0 + capDelta
  let target
  if (lines[1] === 'uniform') target = i => 1
  else if (lines[1] === 'pleat') target = i => (i % 2 ? 1 : -1)
  else { const w = lines[1]; if (w.length !== n) fail('target length'); target = i => (w[i - 1] === 'M' ? 1 : -1) }
  const ink = new Int8Array(n + 2)
  let turns = 0, phases = 0, maxStraight = 0, tipContacts = 0, writes = 0, peak = 1, longest = 0
  for (let li = 2; li < lines.length; li++) {
    const phase = lines[li].split(' ').map(t => t.split(',').map(Number))
    phases++; longest = Math.max(longest, phase.length)
    let lo = Infinity, hi = -Infinity
    for (const [H, s] of phase) {
      if (!Number.isInteger(H)) fail(`non-integer hinge in phase ${phases}`)
      if (s !== 1 && s !== -1) fail('bad sense')
      lo = Math.min(lo, H); hi = Math.max(hi, H)
    }
    const R = hi - lo
    const a = full ? 0 : Math.max(0, lo - R - 1), b = full ? n + 1 : Math.min(n + 1, hi + R + 1)
    const len = b - a + 1
    const p = new Float64Array(len)
    for (let j = 0; j < len; j++) p[j] = a + j
    for (const [H, s] of phase) {
      // rays (only real when the window end is the true end of the sites)
      if (a === 0 && (H - p[0]) * (p[0] - p[1]) >= 0) fail(`crease outside 1..n, left ray, phase ${phases}`)
      if (b === n + 1 && (H - p[len - 1]) * (p[len - 1] - p[len - 2]) >= 0) fail(`crease outside 1..n, right ray, phase ${phases}`)
      let fresh = 0
      for (let j = 1; j < len - 1; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) { if (strict) fail(`old tip on hinge, phase ${phases}`); tipContacts++; continue }
        ink[a + j] = p[j - 1] < p[j] ? s : -s; fresh++
      }
      // window ends that are not true ends must never be on a hinge
      if ((a > 0 && p[0] === H) || (b < n + 1 && p[len - 1] === H)) fail(`internal: window end on hinge, phase ${phases}`)
      if (!fresh) fail(`turn creases nothing, phase ${phases} hinge ${H}`)
      if (fresh > K) fail(`CAP exceeded: ${fresh} straight layers > K=${K}, phase ${phases} hinge ${H}`)
      maxStraight = Math.max(maxStraight, fresh); writes += fresh; turns++
      for (let j = 0; j < len; j++) if (p[j] < H) p[j] = 2 * H - p[j]
      if (!full) {   // soundness of the window: unsimulated material stays right of every hinge
        if (a > 0 && !(p[0] > hi)) fail(`internal: left window boundary not beyond hi, phase ${phases}`)
        if (b < n + 1 && !(p[len - 1] > hi)) fail(`internal: right window boundary not beyond hi, phase ${phases}`)
      }
      if (thick) {
        let mn = Infinity, mx = -Infinity
        for (let j = 0; j < len; j++) { if (p[j] < mn) mn = p[j]; if (p[j] > mx) mx = p[j] }
        const cnt = new Int32Array(mx - mn + 1)
        for (let j = 0; j + 1 < len; j++) cnt[Math.min(p[j], p[j + 1]) - mn]++
        for (let x = 0; x < cnt.length; x++) if (cnt[x] > peak) peak = cnt[x]
      }
    }
  }
  let wrong = 0, firstWrong = 0
  for (let i = 1; i <= n; i++) if (ink[i] !== target(i)) { wrong++; if (!firstWrong) firstWrong = i }
  if (wrong) fail(`${wrong} sites wrong, first at ${firstWrong}`)
  return { file: file.split('/').pop(), n, K, ok: true, variant: strict ? 'strict' : 'carried', turns, phases, longestPhase: longest, maxStraight, writes, tipContacts, peakThickness: thick ? peak : undefined, ratio_to_n: +(turns / n).toFixed(4), saving_factor: +(n / turns).toFixed(2) }
}
let bad = 0
for (const f of files) {
  try { console.log(JSON.stringify(checkFile(f))) }
  catch (e) { if (!(e instanceof Illegal)) throw e; bad++; console.log(`ILLEGAL: ${e.message}`) }
}
process.exit(bad ? 1 : 0)
