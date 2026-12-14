// Independent brute-force oracle for the Crease strip-folding model.
// Written from crease/claude/BRIEF.md alone (phase 1), before reading any Codex
// solver or oracle. Works directly on vertex coordinates of the folded chain.
//
// Strip: N panels, widths g[0..N-1] (positive integers, number or bigint),
// vertices 0..N, marks 1..N-1. signs is a string of length N-1 over "MV?"
// (signs[j-1] is the sign of mark j).
//
// State: integer coordinate pos[0..N] of each vertex on the line. Panel i is
// the segment pos[i]..pos[i+1]; its orientation is sign(pos[i+1]-pos[i]).
// Mark j is straight iff panels j-1 and j have the same orientation.
//
// Turn at coordinate h:
//  1. no panel has h strictly inside it; at least one straight mark sits at h;
//  2. every vertex with coordinate > h is reflected to 2h - coordinate
//     (reflecting the other side instead gives the mirror image, same thing);
//  3. all straight marks at h bend; with o_j the orientation of mark j's layer
//     and s_j = +1 (M) / -1 (V), the products s_j * o_j of all non-'?'
//     straight marks at h must be equal;
//  4. nothing unfolds (automatic: a bent mark has both panels on one side).

const S = { M: 1, V: -1, '?': 0 };

export function initial(widths) {
  const pos = [0];
  for (const w of widths) {
    const v = Number(w);
    if (!(Number.isSafeInteger(v) && v > 0)) throw new Error('bad width ' + w);
    pos.push(pos[pos.length - 1] + v);
  }
  return pos;
}

export function isStraight(pos, j) {
  return (pos[j] - pos[j - 1] > 0) === (pos[j + 1] - pos[j] > 0);
}

export function straightMarks(pos) {
  const out = [];
  for (let j = 1; j < pos.length - 1; j++) if (isStraight(pos, j)) out.push(j);
  return out;
}

// Try a turn at coordinate h. Returns {ok, reason} or {ok:true, pos, bent:[marks]}.
export function turn(pos, signs, h) {
  const N = pos.length - 1;
  for (let i = 0; i < N; i++) {
    const a = Math.min(pos[i], pos[i + 1]), b = Math.max(pos[i], pos[i + 1]);
    if (a < h && h < b) return { ok: false, reason: `panel ${i} lies across ${h}` };
  }
  const bent = [];
  let sense = 0;
  for (let j = 1; j < N; j++) {
    if (pos[j] !== h || !isStraight(pos, j)) continue;
    bent.push(j);
    const s = S[signs[j - 1]];
    if (s === undefined) throw new Error('bad sign');
    if (s === 0) continue;
    const o = pos[j] - pos[j - 1] > 0 ? 1 : -1;
    if (sense === 0) sense = s * o;
    else if (sense !== s * o) return { ok: false, reason: `sign clash at mark ${j}` };
  }
  if (bent.length === 0) return { ok: false, reason: `no straight mark at ${h}` };
  const next = pos.map((p) => (p > h ? 2 * h - p : p));
  return { ok: true, pos: next, bent };
}

function canon(pos) {
  let lo = Infinity, hi = -Infinity;
  for (const p of pos) { if (p < lo) lo = p; if (p > hi) hi = p; }
  const a = pos.map((p) => p - lo), b = pos.map((p) => hi - p);
  const ka = a.join(','), kb = b.join(',');
  return ka <= kb ? ka : kb;
}

// Naive BFS on coordinates. Returns {foldable, turns, plan}; plan is a list of
// hinge marks (one straight mark at the hinge per turn; all straight marks at
// the same coordinate bend with it).
export function solveNaive(widths, signs) {
  const N = widths.length;
  if (signs.length !== Math.max(0, N - 1)) throw new Error('signs length');
  const start = initial(widths);
  if (N <= 1) return { foldable: true, turns: 0, plan: [] };
  const seen = new Map([[canon(start), null]]);
  let layer = [start];
  let depth = 0;
  while (layer.length) {
    const nextLayer = [];
    depth++;
    for (const pos of layer) {
      const key = canon(pos);
      const hs = new Set(straightMarks(pos).map((j) => pos[j]));
      for (const h of hs) {
        const r = turn(pos, signs, h);
        if (!r.ok) continue;
        const k = canon(r.pos);
        if (seen.has(k)) continue;
        seen.set(k, { prev: key, mark: r.bent[0] });
        if (straightMarks(r.pos).length === 0) {
          const plan = [];
          for (let c = k; seen.get(c); c = seen.get(c).prev) plan.push(seen.get(c).mark);
          return { foldable: true, turns: depth, plan: plan.reverse(), states: seen.size };
        }
        nextLayer.push(r.pos);
      }
    }
    layer = nextLayer;
  }
  return { foldable: false, turns: Infinity, plan: null, states: seen.size };
}

// Replay a plan. Each step is either a mark index (number) meaning "turn at the
// current coordinate of that mark", or {h} giving a raw coordinate in the
// frame where reflections are always applied to the high side.
// Returns {ok, turns, reason, pos, bentPerTurn}.
export function replay(widths, signs, plan) {
  let pos = initial(widths);
  const bentPerTurn = [];
  for (let t = 0; t < plan.length; t++) {
    const step = plan[t];
    let h;
    if (typeof step === 'number') {
      if (!(Number.isInteger(step) && step >= 1 && step < pos.length - 1)) return { ok: false, reason: `step ${t}: bad mark ${step}` };
      if (!isStraight(pos, step)) return { ok: false, reason: `step ${t}: mark ${step} already bent` };
      h = pos[step];
    } else h = step.h;
    const r = turn(pos, signs, h);
    if (!r.ok) return { ok: false, reason: `step ${t}: ${r.reason}` };
    pos = r.pos;
    bentPerTurn.push(r.bent);
  }
  const left = straightMarks(pos);
  if (left.length) return { ok: false, reason: `marks left straight: ${left}`, pos, bentPerTurn };
  return { ok: true, turns: plan.length, pos, bentPerTurn };
}

// ---------------------------------------------------------------------------
// Faster engine. A reachable state is determined by the set of bent marks
// (coordinates follow by walking the chain), so states are bitmasks; but every
// transition is still derived from vertex coordinates exactly as above. The
// transition graph for a width vector is sign-independent and cached.
// N - 1 <= 30.

const geomCache = new Map();

function coords(widths, mask) {
  const N = widths.length;
  const pos = new Array(N + 1);
  pos[0] = 0;
  let dir = 1;
  for (let i = 0; i < N; i++) {
    if (i > 0 && (mask >> (i - 1)) & 1) dir = -dir;
    pos[i + 1] = pos[i] + dir * widths[i];
  }
  return pos;
}

export class Geometry {
  constructor(widths) {
    this.w = widths.map(Number);
    this.N = this.w.length;
    if (this.N - 1 > 30) throw new Error('too many marks for bitmask engine');
    this.full = this.N <= 1 ? 0 : (2 ** (this.N - 1) - 1) | 0;
    this.moves = new Map(); // mask -> Int32Array triples [nextMask, plusMask, minusMask]
  }
  movesOf(mask) {
    let m = this.moves.get(mask);
    if (m) return m;
    const pos = coords(this.w, mask), N = this.N;
    const byH = new Map();
    for (let j = 1; j < N; j++) {
      if ((mask >> (j - 1)) & 1) continue;
      const h = pos[j];
      let e = byH.get(h);
      if (!e) byH.set(h, (e = [0, 0]));
      if (pos[j] - pos[j - 1] > 0) e[0] |= 1 << (j - 1); else e[1] |= 1 << (j - 1);
    }
    const out = [];
    for (const [h, e] of byH) {
      let blocked = false;
      for (let i = 0; i < N && !blocked; i++) {
        const a = pos[i], b = pos[i + 1];
        if ((a < h && h < b) || (b < h && h < a)) blocked = true;
      }
      if (!blocked) out.push(mask | e[0] | e[1], e[0], e[1]);
    }
    m = Int32Array.from(out);
    this.moves.set(mask, m);
    return m;
  }
}

export function geometry(widths) {
  const key = widths.join(',');
  let g = geomCache.get(key);
  if (!g) {
    if (geomCache.size > 2000) geomCache.clear();
    geomCache.set(key, (g = new Geometry(widths)));
  }
  return g;
}

function masks(signs) {
  let M = 0, V = 0;
  for (let i = 0; i < signs.length; i++) {
    if (signs[i] === 'M') M |= 1 << i;
    else if (signs[i] === 'V') V |= 1 << i;
    else if (signs[i] !== '?') throw new Error('bad sign ' + signs[i]);
  }
  return [M, V];
}

function legal(plus, minus, M, V) {
  // sense +1 group: (M & plus) | (V & minus); sense -1 group: (V & plus) | (M & minus)
  return !((((M & plus) | (V & minus)) !== 0) && (((V & plus) | (M & minus)) !== 0));
}

// Minimum number of turns (Infinity if not foldable), with plan of hinge marks.
export function solve(widths, signs, wantPlan = true, start = 0) {
  const g = geometry(widths);
  if (signs.length !== Math.max(0, g.N - 1)) throw new Error('signs length');
  if (g.N <= 1) return { foldable: true, turns: 0, plan: [] };
  const [M, V] = masks(signs);
  if (start === g.full) return { foldable: true, turns: 0, plan: [] };
  const prev = new Map([[start, -1]]);
  let layer = [start], depth = 0;
  while (layer.length) {
    depth++;
    const nl = [];
    for (const s of layer) {
      const mv = g.movesOf(s);
      for (let k = 0; k < mv.length; k += 3) {
        if (!legal(mv[k + 1], mv[k + 2], M, V)) continue;
        const t = mv[k];
        if (prev.has(t)) continue;
        prev.set(t, s);
        if (t === g.full) {
          let plan = null;
          if (wantPlan) {
            plan = [];
            for (let c = t; prev.get(c) !== -1; c = prev.get(c)) {
              const d = c & ~prev.get(c);
              plan.push(32 - Math.clz32(d & -d)); // lowest bent mark as hinge representative
            }
            plan.reverse();
          }
          return { foldable: true, turns: depth, plan, states: prev.size };
        }
        nl.push(t);
      }
    }
    layer = nl;
  }
  return { foldable: false, turns: Infinity, plan: null, states: prev.size };
}

export function foldable(widths, signs) {
  // DFS reachability
  const g = geometry(widths);
  if (g.N <= 1) return true;
  const [M, V] = masks(signs);
  const seen = new Set([0]);
  const stack = [0];
  while (stack.length) {
    const s = stack.pop();
    const mv = g.movesOf(s);
    for (let k = 0; k < mv.length; k += 3) {
      if (!legal(mv[k + 1], mv[k + 2], M, V)) continue;
      const t = mv[k];
      if (t === g.full) return true;
      if (!seen.has(t)) { seen.add(t); stack.push(t); }
    }
  }
  return false;
}

export function completions(signs) {
  const idx = [];
  for (let i = 0; i < signs.length; i++) if (signs[i] === '?') idx.push(i);
  const out = [];
  const a = signs.split('');
  for (let m = 0; m < 2 ** idx.length; m++) {
    idx.forEach((p, b) => { a[p] = (m >> b) & 1 ? 'V' : 'M'; });
    out.push(a.join(''));
  }
  return out;
}

// Number of full M/V completions that are foldable (plain enumeration).
// Bitmask of bent marks after replaying a list of hinge marks (null if illegal).
export function maskAfter(widths, signs, marks) {
  const g = geometry(widths);
  const [M, V] = masks(signs);
  let s = 0;
  for (const m of marks) {
    const mv = g.movesOf(s);
    let hit = -1;
    for (let k = 0; k < mv.length; k += 3) if (((mv[k + 1] | mv[k + 2]) >> (m - 1)) & 1) hit = k;
    if (hit < 0 || !legal(mv[hit + 1], mv[hit + 2], M, V)) return null;
    s = mv[hit];
  }
  return s;
}

export function countCompletions(widths, signs) {
  let c = 0;
  for (const s of completions(signs)) if (foldable(widths, s)) c++;
  return c;
}

// Minimum turns over completions, computed the slow way (cross-check for solve with '?').
export function minOverCompletions(widths, signs) {
  let best = Infinity;
  for (const s of completions(signs)) best = Math.min(best, solve(widths, s, false).turns);
  return best;
}

// Everything for one strip.
export function analyse(widths, signs) {
  const r = solve(widths, signs);
  return { foldable: r.foldable, turns: r.turns, plan: r.plan, count: countCompletions(widths, signs) };
}

// Every contiguous sub-strip: panels a..b-1 (0 <= a < b <= N), marks a+1..b-1.
// Returns map key `${a},${b}` -> {foldable, turns, count}.
export function allCuts(widths, signs, { counts = true, turns = true } = {}) {
  const N = widths.length, out = new Map();
  for (let a = 0; a < N; a++) for (let b = a + 1; b <= N; b++) {
    const w = widths.slice(a, b), s = signs.slice(a, b - 1);
    const e = {};
    if (turns) { const r = solve(w, s, false); e.foldable = r.foldable; e.turns = r.turns; }
    else e.foldable = foldable(w, s);
    if (counts) e.count = countCompletions(w, s);
    out.set(a + ',' + b, e);
  }
  return out;
}

// deterministic RNG (mulberry32)
export function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// Longest complete program (max number of turns), -Infinity if not foldable.
export function longest(widths, signs) {
  const g = geometry(widths);
  if (g.N <= 1) return 0;
  const [M, V] = masks(signs);
  const memo = new Map();
  const go = (s) => {
    if (s === g.full) return 0;
    let v = memo.get(s);
    if (v !== undefined) return v;
    v = -Infinity;
    const mv = g.movesOf(s);
    for (let k = 0; k < mv.length; k += 3) if (legal(mv[k + 1], mv[k + 2], M, V)) v = Math.max(v, 1 + go(mv[k]));
    memo.set(s, v);
    return v;
  };
  return go(0);
}

// All complete programs as lists of per-turn bent-mark bitmasks (small strips only).
export function* programs(widths, signs) {
  const g = geometry(widths);
  const [M, V] = masks(signs);
  const path = [];
  function* go(s) {
    if (s === g.full) { yield path.slice(); return; }
    const mv = g.movesOf(s);
    for (let k = 0; k < mv.length; k += 3) if (legal(mv[k + 1], mv[k + 2], M, V)) {
      path.push(mv[k + 1] | mv[k + 2]);
      yield* go(mv[k]);
      path.pop();
    }
  }
  yield* go(0);
}
