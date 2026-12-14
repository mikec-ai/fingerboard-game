// Shared pieces of the differential harness: a move-list replayer in the
// independent vertex model, reference interval DPs written from the brief's
// reduced view (and validated against the vertex oracle in diff-fixed.mjs),
// generators and a tiny reporter.
import { initial, isStraight, straightMarks, rng } from './oracle.mjs';
export { rng };
import nodePath from 'node:path';
import { fileURLToPath } from 'node:url';
// Root of the code under test. CREASE_ROOT lets controls.mjs point the same
// harness at deliberately broken copies (negative controls).
export const ROOT = process.env.CREASE_ROOT ? nodePath.resolve(process.env.CREASE_ROOT) : nodePath.resolve(nodePath.dirname(fileURLToPath(import.meta.url)), '../..');
const FAILFAST = !!process.env.CREASE_FAILFAST;

const S = { M: 1, V: -1, '?': 0 };

// Replay Codex-format moves [{at,left,sense}] on vertex coordinates.
// `at` is an original mark index; the turn happens at that mark's current
// coordinate; `left` says which side is reflected; `sense` is the world sense
// that forward-facing layers receive. Options:
//   checkSense: fixed marks must satisfy sign*orientation == sense
//   requireShort: the moved side must not be longer than the other
// Returns {ok, reason, turns, bent:[[marks]...]}.
export function replayMoves(widths, signs, moves, { checkSense = true, requireShort = true, complete = true } = {}) {
  let pos = initial(widths);
  const orig = pos, N = pos.length - 1, bentAll = [];
  if (!Array.isArray(moves)) return { ok: false, reason: 'moves not an array' };
  for (let t = 0; t < moves.length; t++) {
    const mv = moves[t];
    const { at, left, sense } = mv ?? {};
    if (!Number.isInteger(at) || at < 1 || at > N - 1 || typeof left !== 'boolean' || (sense !== 'M' && sense !== 'V'))
      return { ok: false, reason: `move ${t}: malformed ${JSON.stringify(mv)}` };
    if (!isStraight(pos, at)) return { ok: false, reason: `move ${t}: mark ${at} already bent` };
    const h = pos[at];
    // Codex's stated convention: the longer side stays put, so a named hinge is still at its original coordinate
    if (requireShort && h !== orig[at]) return { ok: false, reason: `move ${t}: mark ${at} has moved; moves must name a stationary hinge` };
    let lo = Infinity, hi = -Infinity;
    for (let i = 0; i < N; i++) {
      const a = Math.min(pos[i], pos[i + 1]), b = Math.max(pos[i], pos[i + 1]);
      if (a < h && h < b) return { ok: false, reason: `move ${t}: panel ${i} lies across hinge of mark ${at}` };
      if (a < lo) lo = a; if (b > hi) hi = b;
    }
    if (requireShort && (left ? h - lo > hi - h : hi - h > h - lo))
      return { ok: false, reason: `move ${t}: longer side moved` };
    const bent = [];
    let world = 0;
    for (let j = 1; j < N; j++) {
      if (pos[j] !== h || !isStraight(pos, j)) continue;
      bent.push(j);
      const s = S[signs[j - 1]];
      if (!s) continue;
      const v = s * (pos[j] - pos[j - 1] > 0 ? 1 : -1);
      if (world && world !== v) return { ok: false, reason: `move ${t}: sign clash at mark ${j}` };
      world = v;
    }
    if (checkSense && world && world !== S[sense]) return { ok: false, reason: `move ${t}: stated sense ${sense} contradicts signs` };
    bentAll.push(bent);
    pos = pos.map((p) => ((left ? p < h : p > h) ? 2 * h - p : p));
  }
  if (complete) {
    const rest = straightMarks(pos);
    if (rest.length) return { ok: false, reason: `unfinished: straight marks ${rest}` };
  }
  return { ok: true, turns: moves.length, bent: bentAll, pos };
}

// ---------------------------------------------------------------------------
// Reference interval DP for fully assigned strips, from the brief's reduced
// view: state = original interval [l,r] (panels l..r-1). A turn at mark c
// moving the left side (k = c-l panels) is legal iff k <= r-c, the inner
// mirrored panels have equal widths, the moving end panel is not wider than
// its partner, and mirrored marks carry opposite signs. Symmetric on the
// right. ALL legal hinges are tried (no "deepest hinge suffices" lemma).
// Returns {cost(l,r), move(l,r)}; cost is Infinity when the cut cannot fold.
export function intervalDP(widths, signs) {
  const N = widths.length, INF = 65535;
  const cost = new Uint16Array((N + 1) * (N + 1)).fill(INF);
  const choice = new Int32Array((N + 1) * (N + 1));
  // leftOK(c, k): left side of k panels ending at mark c mirrors onto the right
  const okL = (c, k) => {
    for (let d = 1; d < k; d++) {
      if (widths[c - d] !== widths[c + d - 1]) return false;
      if (signs[c - d - 1] === signs[c + d - 1]) return false;
    }
    return !(widths[c - k] > widths[c + k - 1]);
  };
  const okR = (c, k) => {
    for (let d = 1; d < k; d++) {
      if (widths[c - d] !== widths[c + d - 1]) return false;
      if (signs[c - d - 1] === signs[c + d - 1]) return false;
    }
    return !(widths[c + k - 1] > widths[c - k]);
  };
  for (let l = 0; l < N; l++) cost[l * (N + 1) + l + 1] = 0;
  for (let w = 2; w <= N; w++) for (let l = 0; l + w <= N; l++) {
    const r = l + w;
    let best = INF, ch = 0;
    for (let k = 1; 2 * k <= w; k++) {
      const a = cost[(l + k) * (N + 1) + r];
      if (a + 1 < best && okL(l + k, k)) { best = a + 1; ch = l + k; }
      const b = cost[l * (N + 1) + r - k];
      if (b + 1 < best && okR(r - k, k)) { best = b + 1; ch = -(r - k); }
    }
    cost[l * (N + 1) + r] = best;
    choice[l * (N + 1) + r] = ch;
  }
  return {
    cost: (l = 0, r = N) => { const c = cost[l * (N + 1) + r]; return c >= INF ? Infinity : c; },
    feasible: (l = 0, r = N) => cost[l * (N + 1) + r] < INF,
  };
}

// Unit-strip cubic reference using precomputed antisymmetry radii, for longer
// words. Triangular Uint16 table. Tries every legal overlap from both ends.
export function unitCubic(pattern) {
  const n = pattern.length + 1; // panels
  const rad = new Int32Array(n + 1);
  for (let h = 1; h < n; h++) {
    let k = 1;
    while (h - k >= 1 && h + k <= n - 1 && pattern[h - k - 1] !== pattern[h + k - 1]) k++;
    rad[h] = k; // overlaps 1..k are sign-compatible (subject to room)
  }
  const idx = (l, r) => r * (r - 1) / 2 + l;
  const cost = new Uint16Array((n + 1) * n / 2 + 1);
  for (let w = 2; w <= n; w++) for (let l = 0; l + w <= n; l++) {
    const r = l + w;
    let best = 65535;
    for (let k = 1; 2 * k <= w; k++) {
      if (rad[l + k] >= k) { const a = cost[idx(l + k, r)]; if (a < best) best = a; }
      if (rad[r - k] >= k) { const b = cost[idx(l, r - k)]; if (b < best) best = b; }
    }
    cost[idx(l, r)] = best + 1;
  }
  return { cost: (l = 0, r = n) => cost[idx(l, r)], rad };
}

// ---------------------------------------------------------------------------
// generators
export function* words(n, alpha) {
  const a = Array(n).fill(0);
  for (;;) {
    yield a.map((i) => alpha[i]).join('');
    let k = 0;
    while (k < n && a[k] === alpha.length - 1) a[k++] = 0;
    if (k === n) return;
    a[k]++;
  }
}
export function* widthVecs(n, max) {
  const a = Array(n).fill(1);
  for (;;) {
    yield a.slice();
    let k = 0;
    while (k < n && a[k] === max) a[k++] = 1;
    if (k === n) return;
    a[k]++;
  }
}
export const flip = (c) => (c === 'M' ? 'V' : c === 'V' ? 'M' : c);
export const randWord = (R, n, alpha = 'MV') => Array.from({ length: n }, () => alpha[Math.floor(R() * alpha.length)]).join('');
export const paperfold = (n) => Array.from({ length: n }, (_, i) => { const k = i + 1; return ((k / (k & -k)) % 4 === 1) ? 'M' : 'V'; }).join('');
export function fibWord(n) { let a = 'M', b = 'MV'; while (b.length < n) [a, b] = [b, b + a]; return b.slice(0, n); }
export function thueMorse(n) { return Array.from({ length: n }, (_, i) => { let c = 0; for (let x = i; x; x &= x - 1) c ^= 1; return c ? 'V' : 'M'; }).join(''); }

// Build a foldable strip by unfolding: start from one panel and repeatedly
// reflect a prefix/suffix of the current strip outward (the inverse of a turn).
// Returns {gaps, signs} fully signed and foldable by construction.
export function unfoldStrip(R, target, { maxW = 3, unit = false } = {}) {
  let gaps = [unit ? 1 : 1 + Math.floor(R() * maxW)], signs = [];
  while (gaps.length < target) {
    const n = gaps.length;
    const k = 1 + Math.floor(R() * Math.min(n, target - n)); // panels to add
    const s = R() < 0.5 ? 'M' : 'V';
    if (R() < 0.5) {
      // add k panels on the left mirroring panels 0..k-1; the new end panel may be shorter
      const add = gaps.slice(0, k).reverse();
      if (!unit && R() < 0.5 && add[0] > 1) add[0] = 1 + Math.floor(R() * add[0]);
      const sg = signs.slice(0, k - 1).reverse().map(flip);
      gaps = [...add, ...gaps];
      signs = [...sg, s, ...signs];
    } else {
      const add = gaps.slice(n - k).reverse();
      if (!unit && R() < 0.5 && add[k - 1] > 1) add[k - 1] = 1 + Math.floor(R() * add[k - 1]);
      const sg = signs.slice(signs.length - (k - 1)).reverse().map(flip);
      gaps = [...gaps, ...add];
      signs = k - 1 ? [...signs, s, ...sg] : [...signs, s];
    }
  }
  return { gaps, signs: signs.join('') };
}

// reporter
export function reporter(name) {
  const counts = {}, fails = [];
  return {
    tick(k, n = 1) { counts[k] = (counts[k] ?? 0) + n; },
    fail(kind, detail) {
      if (FAILFAST) { console.log('FAILFAST ' + kind + ' ' + JSON.stringify(detail, (k, v) => (typeof v === 'bigint' ? v + 'n' : v)).slice(0, 300)); process.exit(1); }
      if (fails.length < 50) fails.push({ kind, ...detail }); counts['FAIL ' + kind] = (counts['FAIL ' + kind] ?? 0) + 1; },
    done() {
      console.log(`== ${name}`);
      for (const [k, v] of Object.entries(counts)) console.log(`   ${k}: ${v}`);
      for (const f of fails.slice(0, 12)) console.log('   FAILURE ' + JSON.stringify(f, (k, v) => (typeof v === 'bigint' ? v + 'n' : v)));
      return fails;
    },
    fails,
  };
}
export const U = (n) => Array(n).fill(1);

// Linear-time replay in the brief's reduced view (interval + transferred
// pins), for strips too long for the O(N * turns) vertex replay. Works for
// number or bigint widths (only equality and order of single widths are used).
export function replayReduced(widths, signs, moves, { checkSense = true } = {}) {
  const N = widths.length, pins = ['?', ...signs];
  let l = 0, r = N;
  if (!Array.isArray(moves)) return { ok: false, reason: 'moves not an array' };
  for (let t = 0; t < moves.length; t++) {
    const { at, left, sense } = moves[t] ?? {};
    if (!Number.isInteger(at) || typeof left !== 'boolean' || (sense !== 'M' && sense !== 'V')) return { ok: false, reason: `move ${t}: malformed` };
    if (!(l < at && at < r)) return { ok: false, reason: `move ${t}: hinge ${at} outside (${l},${r})` };
    const k = left ? at - l : r - at, room = left ? r - at : at - l;
    if (k > room) return { ok: false, reason: `move ${t}: moving side has more panels` };
    for (let d = 1; d < k; d++) if (widths[at - d] !== widths[at + d - 1]) return { ok: false, reason: `move ${t}: inner panels differ at distance ${d}` };
    const end = left ? widths[at - k] : widths[at + k - 1], partner = left ? widths[at + k - 1] : widths[at - k];
    if (end > partner) return { ok: false, reason: `move ${t}: moving end panel wider than its partner` };
    const step = left ? 1 : -1;
    for (let d = 1; d < k; d++) {
      const from = pins[at - step * d], to = at + step * d;
      if (from === '?') continue;
      if (pins[to] === from) return { ok: false, reason: `move ${t}: sign clash between marks ${at - step * d} and ${to}` };
      pins[to] = from === 'M' ? 'V' : 'M';
    }
    if (checkSense && pins[at] !== '?' && pins[at] !== sense) return { ok: false, reason: `move ${t}: stated sense contradicts signs` };
    if (left) l = at; else r = at;
  }
  if (r - l !== 1) return { ok: false, reason: `unfinished: interval (${l},${r})` };
  return { ok: true, turns: moves.length };
}

// Vertex replay when affordable (and then cross-checked with the reduced
// replay: a disagreement is a bug in THIS harness or a hole in the reduced
// view, and throws); reduced replay alone for long strips.
export function replayPlan(widths, signs, moves, opts = {}) {
  const red = replayReduced(widths, signs, moves, opts);
  if (widths.length <= 80 && typeof widths[0] === 'number') {
    const v = replayMoves(widths, signs, moves, opts);
    if (v.ok !== red.ok) throw new Error(`replay disagreement: vertex ${JSON.stringify(v.reason)} vs reduced ${JSON.stringify(red.reason)} on ${widths}|${signs}|${JSON.stringify(moves)}`);
    return v;
  }
  return red;
}

// Nested "visibility window" geometries: a window is [a, interior, b] with a, b
// taller than everything inside and a mirror-symmetric interior made of
// smaller windows and single panels. These are the shapes on which the cut
// index's class bookkeeping (frontier/mixed.mjs) does real work; random
// widths almost never produce two nesting levels with several children.
export function nestedGeometry(R, target, maxH = 4) {
  // returns a symmetric interior of roughly `budget` panels with heights < H
  function interior(budget, H) {
    if (budget <= 0 || H <= 1) return [];
    const half = [];
    let used = 0;
    const wantMiddle = R() < 0.5 ? 1 : 0;
    while (2 * used + wantMiddle < budget) {
      const room = Math.floor((budget - wantMiddle) / 2) - used;
      if (room <= 0) break;
      if (room >= 3 && H > 2 && R() < 0.6) {
        const size = 3 + Math.floor(R() * Math.min(room - 2, 8));
        const h = 2 + Math.floor(R() * (H - 2)); // window end height in 2..H-1
        const inner = interior(size - 2, h);
        const blk = [h, ...inner, R() < 0.8 ? h : Math.max(Math.max(1, ...inner) + 1, 2 + Math.floor(R() * (H - 2)))];
        half.push(blk); used += blk.length;
      } else { half.push([1 + Math.floor(R() * (H - 1))]); used += 1; }
    }
    const left = half.flat(), right = half.slice().reverse().map((b) => b.slice().reverse()).flat();
    const mid = wantMiddle ? (R() < 0.5 && H > 2 ? (() => { const m = interior(Math.min(5, budget - 2 * used), H); return m.length ? m : [1]; })() : [1 + Math.floor(R() * (H - 1))]) : [];
    return [...left, ...mid, ...right];
  }
  const H = 3 + Math.floor(R() * (maxH - 2));
  let g = [H, ...interior(target - 2, H), H];
  if (R() < 0.3) g = g.slice(1);          // drop an outer wall: cuts still contain windows
  if (R() < 0.2) g = [...g, ...interior(Math.max(0, target - g.length), H)];
  while (g.length < target) g.push(1 + Math.floor(R() * H));
  return g.slice(0, target);
}

// World-coordinate replay for the unit "A1" move format of strip/program.ts:
// `at` is a coordinate in the initial frame, either side may move.
export function replayWorld(widths, signs, moves) {
  let pos = initial(widths);
  const N = pos.length - 1;
  if (!Array.isArray(moves)) return { ok: false, reason: 'moves not an array' };
  for (let t = 0; t < moves.length; t++) {
    const { at: h, left, sense } = moves[t] ?? {};
    if (!Number.isInteger(h) || typeof left !== 'boolean' || (sense !== 'M' && sense !== 'V')) return { ok: false, reason: `move ${t}: malformed` };
    for (let i = 0; i < N; i++) { const a = Math.min(pos[i], pos[i + 1]), b = Math.max(pos[i], pos[i + 1]); if (a < h && h < b) return { ok: false, reason: `move ${t}: panel across` }; }
    let any = false;
    for (let j = 1; j < N; j++) {
      if (pos[j] !== h || !isStraight(pos, j)) continue;
      any = true;
      const sgn = S[signs[j - 1]];
      if (sgn && sgn * (pos[j] - pos[j - 1] > 0 ? 1 : -1) !== S[sense]) return { ok: false, reason: `move ${t}: sense clash at mark ${j}` };
    }
    if (!any) return { ok: false, reason: `move ${t}: no straight mark at ${h}` };
    pos = pos.map((p) => ((left ? p < h : p > h) ? 2 * h - p : p));
  }
  const rest = straightMarks(pos);
  return rest.length ? { ok: false, reason: 'unfinished' } : { ok: true, turns: moves.length };
}
