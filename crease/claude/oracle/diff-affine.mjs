// Differential test at 20..200 panels with MANY free marks, where plain
// enumeration is impossible. Reference: affine.mjs (exact foldable-word sets
// for every cut as unions of GF(2) subspaces, from the all-hinges recurrence).
// Covers mixedIndex (possible / blocker / count / exponent / priced optimum),
// cutIndex, schedule x2, ordinal, assignments, repair; and checks the
// structural claim that every cut's foldable set is ONE subspace (2^f words).
import { affineTables } from './affine.mjs';
import { wordTables } from './wordtables.mjs';
import { replayPlan, nestedGeometry, randWord, unfoldStrip, reporter, rng, flip, ROOT } from './lib.mjs';
const { mixedIndex } = await import(ROOT + '/frontier/mixed.mjs');
const { cutIndex } = await import(ROOT + '/lab/cuts.mjs');
const { schedule } = await import(ROOT + '/review/scan.mjs');
const { ordinal } = await import(ROOT + '/mixed/ordinal.ts');
const { assignments } = await import(ROOT + '/mixed/assignments.ts');
const { repair } = await import(ROOT + '/mixed/repair.ts');

const LONG = process.argv.includes('--long');
const rep = reporter('affine-reference test, 20..200 panels, many free marks' + (LONG ? ' (long)' : ''));
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };
const R = rng(77001);
const log2big = (c) => { const s = c.toString(2); return /^10*$/.test(s) ? s.length - 1 : NaN; };

// 0. validate the affine reference against word tables (small N, all cuts)
for (let t = 0; t < (LONG ? 600 : 150); t++) {
  const N = 2 + Math.floor(R() * 13);
  const g = [() => unfoldStrip(R, N, { maxW: 3 }).gaps, () => Array.from({ length: N }, () => 1 + Math.floor(R() * 2)), () => nestedGeometry(R, N, 4), () => Array(N).fill(1)][t % 4]();
  const W = wordTables(g), A = affineTables(g);
  for (let q = 0; q < 60; q++) {
    const s = randWord(R, N - 1, ['MV?', 'MV????', '?'][q % 3]), l = Math.floor(R() * N), r = l + 1 + Math.floor(R() * (N - l));
    if (BigInt(W.query(s, l, r).count) !== A.count(s, l, r)) rep.fail('affine reference mismatch with word tables (harness bug)', { g, s, l, r });
    rep.tick('affine reference validated against word tables (queries)');
  }
}

function geometry(N, t) {
  switch (t % 8) {
    case 0: return ['nested windows h<=4', nestedGeometry(R, N, 4)];
    case 1: return ['nested windows h<=6', nestedGeometry(R, N, 6)];
    case 2: return ['nested windows h<=3', nestedGeometry(R, N, 3)];
    case 3: return ['unfolded w<=3', unfoldStrip(R, N, { maxW: 3 }).gaps];
    case 4: return ['unfolded w<=6', unfoldStrip(R, N, { maxW: 6 }).gaps];
    case 5: return ['unit', Array(N).fill(1)];
    case 6: { const g = nestedGeometry(R, N, 5); g[Math.floor(R() * N)] += R() < 0.5 ? 1 : 0; const p = Math.floor(R() * N); g[p] = Math.max(1, g[p] - 1); return ['nested, perturbed', g]; }
    default: return ['tent/palindrome', (() => { const h = Array.from({ length: Math.ceil(N / 2) }, (_, i) => (R() < 0.5 ? 1 + (i % 4) : 1 + Math.floor(R() * 3))); return [...h, ...h.slice(0, N - h.length).reverse()]; })()];
  }
}
function signWords(A, N) {
  const m = N - 1, out = ['?'.repeat(m)];
  // a foldable complete word of the longest foldable prefix: take the subspace, all class bits 0
  let base = [...randWord(R, m)];
  for (let r = N; r >= 2; r--) if (A.F[0][r].length) { const S = A.F[0][r][0]; const bit = new Map(); for (let i = S.lo; i < S.hi; i++) { const rt = S.root[i - S.lo]; if (!bit.has(rt)) bit.set(rt, R() < 0.5 ? 1 : 0); base[i - 1] = (bit.get(rt) ^ S.par[i - S.lo]) ? 'V' : 'M'; } break; }
  for (const hide of [0.95, 0.8, 0.5, 0.2]) {
    const a = base.map((c) => (R() < hide ? '?' : c)); out.push(a.join(''));
    const pinned = a.map((c, i) => (c === '?' ? -1 : i)).filter((i) => i >= 0);
    if (pinned.length) { const b = a.slice(), p = pinned[Math.floor(R() * pinned.length)]; b[p] = flip(b[p]); out.push(b.join('')); }
  }
  out.push(base.join(''));
  for (const k of [2, 2, 3, 4, 6]) { const a = Array(m).fill('?'); for (let j = 0; j < k; j++) a[Math.floor(R() * m)] = R() < 0.5 ? 'M' : 'V'; out.push(a.join('')); }
  for (let j = 0; j < 3; j++) { const a = Array(m).fill('?'); const p1 = Math.floor(R() * m), p2 = Math.floor(R() * m); a[p1] = base[p1]; a[p2] = base[p2]; out.push(a.join('')); a[p2] = flip(a[p2]); out.push(a.join('')); }
  out.push(randWord(R, m, 'MV??????'), randWord(R, m, 'MV'));
  return out;
}

const sizes = LONG ? [20, 22, 23, 26, 31, 32, 33, 40, 48, 63, 64, 65, 66, 80, 96, 97, 127, 128, 129, 160, 200] : [20, 22, 26, 31, 32, 33, 40, 64, 65, 66, 97, 129];
const ROUNDS = LONG ? 24 : 8;
let longest = 0;
for (const N of sizes) for (let t = 0; t < ROUNDS; t++) {
  const [gname, gaps] = geometry(N, t);
  const A = affineTables(gaps);
  longest = Math.max(longest, A.longestList());
  if (A.longestList() > 1) rep.fail('foldable set of some cut is not a single subspace (structure claim)', { gname, gaps: gaps.join(',') });
  rep.tick('geometries');
  const ed = tryCall('assignments', gaps, () => assignments(gaps));
  const edState = Array(N - 1).fill('?');
  for (const signs of signWords(A, N)) {
    const info = { gname, gaps: gaps.join(','), signs };
    rep.tick('sign words');
    const memo = new Map();
    const cnt = (l, r) => { const k = l * 1024 + r; let v = memo.get(k); if (v === undefined) memo.set(k, (v = A.count(signs, l, r))); return v; };
    const ok = (l, r) => cnt(l, r) > 0n;
    const priced = R() < 0.5;
    const prices = Array.from({ length: N - 1 }, () => [Math.floor(R() * 3), Math.floor(R() * 3)]);
    const idx = tryCall('mixedIndex', info, () => mixedIndex({ gaps, signs }, priced ? { prices } : { counts: true }));
    const cidx = signs.includes('?') ? null : tryCall('cutIndex', info, () => cutIndex({ gaps, signs }));
    const all = N <= 66;
    const cuts = [];
    if (all) for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) cuts.push([l, r]);
    else { cuts.push([0, N]); for (let j = 0; j < 1500; j++) { const l = Math.floor(R() * N), r = l + 1 + Math.floor(R() * (N - l) * (j % 3 ? 1 : 0.3)); cuts.push([l, Math.min(N, r)]); } }
    let feasible = 0n;
    if (idx) for (const [l, r] of cuts) {
      const c = cnt(l, r);
      if (c > 0n) feasible++;
      for (const [name, ix] of [['mixedIndex', idx], ['cutIndex', cidx]]) {
        if (!ix) continue;
        if (ix.possible(l, r) !== c > 0n) rep.fail('wrong cut decision', { solver: name, ...info, l, r, want: c > 0n });
        const b = ix.blocker(l, r);
        if (c > 0n) { if (b !== null) rep.fail('blocker on feasible cut', { solver: name, ...info, l, r }); }
        else if (r - l <= 70) {
          let want = null;
          for (let x = r - 1; x >= l && !want; x--) for (let y = x + 1; y <= r; y++) if (!ok(x, y)) { want = { l: x, r: y }; break; }
          if (!b || b.l !== want.l || b.r !== want.r) rep.fail('wrong blocker', { solver: name, ...info, l, r, got: b, want });
        } else if (!b || ok(b.l, b.r) || !(b.l >= l && b.r <= r) || (b.r - b.l > 1 && !(ok(b.l + 1, b.r) && ok(b.l, b.r - 1)))) rep.fail('blocker is not a minimal obstruction inside the cut', { solver: name, ...info, l, r, b });
      }
      const e = idx.exponent(l, r), want = c > 0n ? log2big(c) : null;
      if (e !== want) rep.fail('wrong cut exponent', { ...info, l, r, got: e, want, count: String(c) });
      if (priced) {
        const want = A.optimum(signs, prices, l, r), got = idx.optimum(l, r);
        if (want !== undefined && (want === null ? got !== null : (!got || got.cost !== BigInt(want.cost) || got.exponent !== want.exponent))) rep.fail('wrong priced optimum', { ...info, prices: JSON.stringify(prices), l, r, got: got && { cost: String(got.cost), e: got.exponent }, want });
        rep.tick('priced cut queries');
      }
      rep.tick('cut queries');
    }
    if (idx && all && idx.count !== feasible) rep.fail('wrong feasible-section count', { ...info, got: String(idx.count), want: String(feasible) });
    // twins: bigint widths scaled past 2^64, and numbers squeezed just under 2^53 (same order and ties)
    if (idx && R() < 0.35) {
      const mx = Math.max(...gaps);
      const twins = [['bigint', gaps.map((x) => BigInt(x) * (2n ** 64n + 7n))], ['near 2^53', gaps.map((x) => Number.MAX_SAFE_INTEGER - (mx - x))]];
      for (const [tn, tg] of twins) {
        const ti = tryCall('mixedIndex/' + tn, info, () => mixedIndex({ gaps: tg, signs }, { counts: true }));
        const tc = signs.includes('?') ? null : tryCall('cutIndex/' + tn, info, () => cutIndex({ gaps: tg, signs }));
        const ts = tryCall('schedule/' + tn, info, () => schedule({ gaps: tg, signs }));
        const to = tryCall('ordinal/' + tn, info, () => ordinal({ gaps: tg, signs }));
        const c0 = cnt(0, N);
        if (ts && (ts.foldable !== c0 > 0n || ts.exponent !== (c0 > 0n ? log2big(c0) : null))) rep.fail('schedule differs on a ' + tn + ' twin', info);
        if (to && to.foldable !== c0 > 0n) rep.fail('ordinal differs on a ' + tn + ' twin', info);
        if (ts?.foldable && !replayPlan(gaps, signs, ts.moves).ok) rep.fail('illegal plan on a ' + tn + ' twin', info);
        if (ti) for (const [l, r] of cuts) {
          const c = cnt(l, r);
          if (ti.possible(l, r) !== c > 0n || ti.exponent(l, r) !== (c > 0n ? log2big(c) : null)) { rep.fail('mixedIndex differs on a ' + tn + ' twin', { ...info, l, r }); break; }
          if (tc && tc.possible(l, r) !== c > 0n) { rep.fail('cutIndex differs on a ' + tn + ' twin', { ...info, l, r }); break; }
        }
        rep.tick('bigint / near-2^53 twin indices');
      }
    }
    // stand-alone solvers on the whole strip and a few cuts
    const tryCuts = [[0, N]]; for (let j = 0; j < 4; j++) { const l = Math.floor(R() * (N - 1)), r = l + 2 + Math.floor(R() * (N - l - 1)); tryCuts.push([l, r]); }
    for (const [l, r] of tryCuts) {
      const sub = { gaps: gaps.slice(l, r), signs: signs.slice(l, r - 1) }, c = cnt(l, r);
      for (const [name, f] of [['schedule(left)', () => schedule(sub, true)], ['schedule(right)', () => schedule(sub, false)], ['ordinal', () => ordinal(sub)]]) {
        const a = tryCall(name, sub, f); if (!a) continue;
        if (a.foldable !== c > 0n) { rep.fail('wrong decision', { solver: name, gaps: sub.gaps.join(','), signs: sub.signs }); continue; }
        if (name !== 'ordinal' && a.exponent !== (c > 0n ? log2big(c) : null)) rep.fail('wrong exponent', { solver: name, gaps: sub.gaps.join(','), signs: sub.signs, got: a.exponent, count: String(c) });
        if (a.foldable) { const rr = replayPlan(sub.gaps, sub.signs, a.moves); if (!rr.ok) rep.fail('illegal plan', { solver: name, gaps: sub.gaps.join(','), signs: sub.signs, reason: rr.reason }); }
        rep.tick('decision/schedule runs');
      }
    }
    if (ed) {
      for (let i = 0; i < N - 1; i++) if (edState[i] !== signs[i]) { ed.set(i + 1, signs[i]); edState[i] = signs[i]; }
      const c = cnt(0, N);
      if (ed.exponent() !== (c > 0n ? log2big(c) : null)) rep.fail('assignments wrong exponent', { ...info, got: ed.exponent(), count: String(c) });
      rep.tick('assignment states');
    }
    const rp = tryCall('repair', info, () => repair(gaps));
    if (rp) {
      // soft prices everywhere, hard bans on the pinned marks
      const pr = prices.map((p, i) => (signs[i] === '?' ? p : signs[i] === 'M' ? [p[0], null] : [null, p[1]]));
      pr.forEach((p, i) => rp.set(i + 1, p[0], p[1]));
      const want = A.optimum(signs, prices), got = rp.optimum();
      if (want !== undefined && (want === null ? got !== null : (!got || got.cost !== BigInt(want.cost) || got.exponent !== want.exponent))) rep.fail('wrong repair optimum', { ...info, got: got && { cost: String(got.cost), e: got.exponent }, want });
      if (want) { const tg = rp.target(); let c = 0; for (let i = 0; i < N - 1; i++) c += prices[i][tg[i] === 'V' ? 1 : 0]; if (c !== want.cost || A.count(tg) !== 1n || [...tg].some((ch, i) => signs[i] !== '?' && signs[i] !== ch)) rep.fail('repair target wrong', { ...info, tg }); }
      rep.tick('repair states');
    }
  }
}
console.log(`   [info] longest subspace list met by the reference: ${longest} (1 = every cut's foldable set is a single subspace)`);
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
