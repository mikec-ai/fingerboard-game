// Deep differential test at 8..22 panels (Codex's own exhaustive checks stop
// at 7 panels for the cut index and 8 unit marks for shortestMixed).
// Reference: wordtables.mjs = exact min-turn table for every complete word on
// every cut. Counts and mixed optima follow by enumerating completions.
// Covers: mixedIndex (possible/blocker/count/exponent/optimum with prices),
// cutIndex, schedule x2, ordinal, assignments, repair, shortestMixed (all
// option sets), shortestAssigned / shortestIndex, spanBound & co (unit).
import { wordTables } from './wordtables.mjs';
import { tables } from './tables.mjs';
import { replayPlan, nestedGeometry, randWord, unfoldStrip, reporter, rng, flip, widthVecs, words , ROOT } from './lib.mjs';
const { mixedIndex } = await import(ROOT + '/frontier/mixed.mjs');
const { cutIndex } = await import(ROOT + '/lab/cuts.mjs');
const { schedule } = await import(ROOT + '/review/scan.mjs');
const { ordinal } = await import(ROOT + '/mixed/ordinal.ts');
const { assignments } = await import(ROOT + '/mixed/assignments.ts');
const { repair } = await import(ROOT + '/mixed/repair.ts');
const { shortestMixed } = await import(ROOT + '/review/mixed.mjs');
const { shortestAssigned, shortestIndex } = await import(ROOT + '/lab/assigned.mjs');
const { spanBound, capacityBound, singletonBound } = await import(ROOT + '/review/explore/span.mjs');

const LONG = process.argv.includes('--long');
const rep = reporter('deep test, 8..22 panels' + (LONG ? ' (long)' : ''));
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };
const R = rng(20261213);
const combos = [];
for (const quotient of [true, false]) for (const dominance of [true, false]) for (const bound of ['capacity', 'span', 'width']) combos.push({ quotient, dominance, bound });

// 0. validate wordTables against the vertex-oracle tables (exhaustive small)
for (let N = 1; N <= 7; N++) for (const g of widthVecs(N, N <= 6 ? 3 : 2)) {
  const W = wordTables(g);
  for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) {
    const T = tables(g.slice(l, r)), t = W.T[l][r];
    for (let w = 0; w < t.length; w++) if (t[w] !== T.turnsFixed[w]) { rep.fail('wordTables mismatch with vertex oracle (harness bug or reduced view wrong)', { g, l, r, w }); break; }
  }
  rep.tick('wordTables validated against vertex oracle (geometries, N<=7)');
}

function geometries(N) {
  const tent = Array.from({ length: N }, (_, i) => 1 + Math.min(i, N - 1 - i));
  const pal = (() => { const h = Array.from({ length: Math.ceil(N / 2) }, () => 1 + Math.floor(R() * 2)); return [...h, ...h.slice(0, N - h.length).reverse()]; })();
  const out = [
    ['unit', Array(N).fill(1)],
    ['unfolded w<=2', unfoldStrip(R, N, { maxW: 2 }).gaps],
    ['unfolded w<=3', unfoldStrip(R, N, { maxW: 3 }).gaps],
    ['unfolded w<=5', unfoldStrip(R, N, { maxW: 5 }).gaps],
    ['tent', tent],
    ['palindrome', pal],
    ['comb', Array.from({ length: N }, (_, i) => (i % 2 ? 1 : 2))],
    ['random 1..2', Array.from({ length: N }, () => 1 + Math.floor(R() * 2))],
    ['mostly unit', Array.from({ length: N }, () => (R() < 0.15 ? 2 : 1))],
  ];
  const p = unfoldStrip(R, N, { maxW: 3 }).gaps; p[Math.floor(R() * N)]++; out.push(['unfolded, one panel widened', p]);
  for (let j = 0; j < 6; j++) out.push(['nested windows', nestedGeometry(R, N, 3 + (j % 3))]);
  return out;
}

function signWords(W, N) {
  const m = N - 1, out = ['?'.repeat(m)];
  // a foldable complete word of the whole strip (if any), else of the longest foldable prefix
  let base = null;
  for (let r = N; r >= 2 && !base; r--) {
    const t = W.T[0][r];
    const start = Math.floor(R() * t.length);
    for (let i = 0; i < t.length; i++) { const w = (start + i) % t.length; if (t[w] !== 255) { base = Array.from({ length: m }, (_, j) => (j < r - 1 ? ((w >> j) & 1 ? 'V' : 'M') : (R() < 0.5 ? 'M' : 'V'))); break; } }
  }
  base ??= [...randWord(R, m)];
  for (const hide of [0.9, 0.7, 0.4, 0.15]) {
    const a = base.map((c) => (R() < hide ? '?' : c));
    out.push(a.join(''));
    const pinned = a.map((c, i) => (c === '?' ? -1 : i)).filter((i) => i >= 0);
    if (pinned.length) { const b = a.slice(), p = pinned[Math.floor(R() * pinned.length)]; b[p] = flip(b[p]); out.push(b.join('')); }
  }
  out.push(base.join(''));
  out.push(randWord(R, m, 'MV????????'), randWord(R, m, 'MV??'), randWord(R, m, 'MMMV??'));
  // exactly 2, 3, 4 pins at random places (conflicts then come only from parity chains)
  for (const k of [2, 2, 2, 3, 3, 4, 5]) { const a = Array(m).fill('?'); for (let j = 0; j < k; j++) a[Math.floor(R() * m)] = R() < 0.5 ? 'M' : 'V'; out.push(a.join('')); }
  // a foldable word with exactly two marks revealed, and the same with one of them flipped
  for (let j = 0; j < 3; j++) { const a = Array(m).fill('?'); const p1 = Math.floor(R() * m), p2 = Math.floor(R() * m); a[p1] = base[p1]; a[p2] = base[p2]; out.push(a.join('')); a[p2] = flip(a[p2]); out.push(a.join('')); }
  return out;
}

const sizes = LONG ? [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22] : [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20];
const ROUNDS = LONG ? 40 : 5;
for (const N of sizes) for (let round = 0; round < ROUNDS; round++) for (const [gname, gaps] of geometries(N)) {
  const W = wordTables(gaps);
  rep.tick('geometries');
  const ed = tryCall('assignments', gaps, () => assignments(gaps));
  const edState = Array(N - 1).fill('?');
  for (const signs of signWords(W, N)) {
    const info = { gname, gaps: gaps.join(','), signs };
    rep.tick('sign words');
    const memo = new Map();
    const q = (l, r) => { const k = l * 64 + r; let v = memo.get(k); if (!v) memo.set(k, (v = W.query(signs, l, r))); return v; };
    const ok = (l, r) => q(l, r).count > 0;
    // --- cut index
    const priced = R() < 0.4;
    const prices = Array.from({ length: N - 1 }, () => [Math.floor(R() * 3), Math.floor(R() * 3)]);
    const idx = tryCall('mixedIndex', info, () => mixedIndex({ gaps, signs }, priced ? { prices } : { counts: true }));
    const cidx = signs.includes('?') ? null : tryCall('cutIndex', info, () => cutIndex({ gaps, signs }));
    let feasibleSections = 0n;
    if (idx) for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) {
      const { count } = q(l, r);
      if (count) feasibleSections++;
      for (const [name, ix] of [['mixedIndex', idx], ['cutIndex', cidx]]) {
        if (!ix) continue;
        if (ix.possible(l, r) !== count > 0) rep.fail('wrong cut decision', { solver: name, ...info, l, r, want: count > 0 });
        const b = ix.blocker(l, r);
        if (count) { if (b !== null) rep.fail('blocker on feasible cut', { solver: name, ...info, l, r }); }
        else {
          let want = null;
          for (let x = r - 1; x >= l && !want; x--) for (let y = x + 1; y <= r; y++) if (!ok(x, y)) { want = { l: x, r: y }; break; }
          if (!b || b.l !== want.l || b.r !== want.r) rep.fail('wrong blocker', { solver: name, ...info, l, r, got: b, want });
        }
      }
      const e = idx.exponent(l, r), wantE = count ? Math.log2(count) : null;
      if (e !== wantE) rep.fail('wrong cut exponent', { ...info, l, r, got: e, want: wantE, count });
      if (priced) {
        // brute-force cheapest foldable completion of the cut
        let fixed = 0, free = 0; const t = W.T[l][r];
        for (let j = l + 1; j < r; j++) { const c = signs[j - 1]; if (c === '?') free |= 1 << (j - l - 1); else if (c === 'V') fixed |= 1 << (j - l - 1); }
        if (free < 2 ** 16 || (free.toString(2).split('1').length - 1) <= 14) {
          let best = Infinity, ties = 0;
          for (let sub = free; ; sub = (sub - 1) & free) {
            const w = fixed | sub;
            if (t[w] !== 255) { let c = 0; for (let j = l + 1; j < r; j++) c += prices[j - 1][(w >> (j - l - 1)) & 1]; if (c < best) { best = c; ties = 1; } else if (c === best) ties++; }
            if (sub === 0) break;
          }
          const got = idx.optimum(l, r);
          if (best === Infinity ? got !== null : (!got || got.cost !== BigInt(best) || got.exponent !== Math.log2(ties))) rep.fail('wrong priced optimum', { ...info, prices: JSON.stringify(prices), l, r, got: got && { cost: String(got.cost), e: got.exponent }, want: { best, ties } });
          rep.tick('priced cut queries');
        }
      }
      rep.tick('cut queries');
    }
    if (idx && idx.count !== feasibleSections) rep.fail('wrong feasible-section count', { ...info, got: String(idx.count), want: String(feasibleSections) });
    // README recipe: "to list all minimal obstructions call blocker(0,r) for every r and keep results ending at r"
    for (const [name, ix] of [['mixedIndex', idx], ['cutIndex', cidx]]) if (ix) {
      const listed = new Set(), want = new Set();
      for (let r = 1; r <= N; r++) { const b = ix.blocker(0, r); if (b && b.r === r) listed.add(b.l + ',' + b.r); }
      for (let l = 0; l < N; l++) for (let r = l + 2; r <= N; r++) if (!ok(l, r) && ok(l + 1, r) && ok(l, r - 1)) want.add(l + ',' + r);
      if (listed.size !== want.size || [...want].some((k) => !listed.has(k))) rep.fail('minimal-obstruction listing recipe wrong', { solver: name, ...info, listed: [...listed], want: [...want] });
      rep.tick('minimal-obstruction listings');
    }
    // --- whole-strip decision / schedule / exponent, plus a few random cuts as stand-alone strips
    const cutsToTry = [[0, N]];
    for (let j = 0; j < 3; j++) { const l = Math.floor(R() * (N - 1)), r = l + 2 + Math.floor(R() * (N - l - 1)); cutsToTry.push([l, r]); }
    for (const [l, r] of cutsToTry) {
      const sub = { gaps: gaps.slice(l, r), signs: signs.slice(l, r - 1) }, want = q(l, r);
      for (const [name, f] of [['schedule(left)', () => schedule(sub, true)], ['schedule(right)', () => schedule(sub, false)], ['ordinal', () => ordinal(sub)]]) {
        const a = tryCall(name, sub, f);
        if (!a) continue;
        if (a.foldable !== want.count > 0) { rep.fail('wrong decision', { solver: name, ...sub }); continue; }
        if (name !== 'ordinal' && a.exponent !== (want.count ? Math.log2(want.count) : null)) rep.fail('wrong exponent', { solver: name, ...sub, got: a.exponent, count: want.count });
        if (a.foldable) { const rr = replayPlan(sub.gaps, sub.signs, a.moves); if (!rr.ok) rep.fail('illegal plan', { solver: name, ...sub, reason: rr.reason }); }
        rep.tick('decision/schedule runs');
      }
      // --- shortest mixed program
      const free = [...sub.signs].filter((c) => c === '?').length;
      if (free <= (LONG ? 14 : 12) || sub.gaps.length <= 14) {
        const opts = [combos[0], combos[Math.floor(R() * 12)]];
        if (sub.gaps.length <= 13) opts.push(combos[4], combos[11]);
        for (const o of opts) {
          const a = tryCall('shortestMixed', { ...sub, o }, () => shortestMixed(sub, o));
          if (!a) continue;
          if (a.turns !== want.turns) rep.fail('wrong mixed optimum', { ...sub, o, got: a.turns, want: want.turns });
          else if (want.turns !== Infinity) { const rr = replayPlan(sub.gaps, sub.signs, a.moves); if (!rr.ok || a.moves.length !== want.turns) rep.fail('illegal mixed plan', { ...sub, o, reason: rr.reason }); }
          rep.tick('shortestMixed runs');
        }
      }
      if (gname === 'unit') for (const [bn, bf] of [['spanBound', spanBound], ['capacityBound', capacityBound], ['singletonBound', singletonBound]]) {
        const v = bf(sub.signs);
        if (v > want.turns) rep.fail('unsound bound', { bound: bn, word: sub.signs, value: v, opt: want.turns });
        rep.tick('bound evaluations (unit)');
      }
      if (!sub.signs.includes('?')) {
        const a = tryCall('shortestAssigned', sub, () => shortestAssigned(sub));
        if (a !== undefined && (a === null ? want.turns !== Infinity : a.moves.length !== want.turns)) rep.fail('wrong assigned optimum', { ...sub, got: a?.moves.length, want: want.turns });
      }
    }
    if (!signs.includes('?')) {
      const ix = tryCall('shortestIndex', info, () => shortestIndex({ gaps, signs }));
      if (ix) for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) { if (ix.cost(l, r) !== q(l, r).turns) rep.fail('wrong cut cost', { ...info, l, r, got: ix.cost(l, r), want: q(l, r).turns }); rep.tick('shortestIndex cut costs'); }
    }
    // --- assignments editor: move from the previous word to this one mark by mark
    if (ed) {
      for (let i = 0; i < N - 1; i++) if (edState[i] !== signs[i]) { ed.set(i + 1, signs[i]); edState[i] = signs[i]; }
      const want = q(0, N).count;
      if (ed.exponent() !== (want ? Math.log2(want) : null)) rep.fail('assignments wrong exponent', { ...info, got: ed.exponent(), want });
      rep.tick('assignment states');
    }
    // --- repair with prices and bans on the whole strip
    if (N <= 18) {
      const rp = tryCall('repair', info, () => repair(gaps));
      if (rp) {
        const pr = Array.from({ length: N - 1 }, (_, i) => { const c = signs[i]; const a = Math.floor(R() * 3), b = Math.floor(R() * 3); return c === '?' ? [a, b] : R() < 0.5 ? (c === 'M' ? [0, null] : [null, 0]) : [a, b]; });
        pr.forEach((p, i) => rp.set(i + 1, p[0], p[1]));
        const t = W.T[0][N]; let best = Infinity, ties = 0;
        for (let w = 0; w < t.length; w++) if (t[w] !== 255) { let c = 0; for (let i = 0; i < N - 1 && c !== Infinity; i++) { const p = pr[i][(w >> i) & 1]; c = p === null ? Infinity : c + p; } if (c < best) { best = c; ties = 1; } else if (c === best && c !== Infinity) ties++; }
        const got = rp.optimum();
        if (best === Infinity ? got !== null : (!got || got.cost !== BigInt(best) || got.exponent !== Math.log2(ties))) rep.fail('wrong repair optimum', { ...info, pr: JSON.stringify(pr), got: got && { cost: String(got.cost), e: got.exponent }, want: { best, ties } });
        const tg = rp.target();
        if (best !== Infinity) { let w = 0, c = 0; for (let i = 0; i < N - 1; i++) { const v = tg[i] === 'V' ? 1 : 0; w |= v << i; c += pr[i][v] ?? Infinity; } if (t[w] === 255 || c !== best) rep.fail('repair target not optimal/foldable', { ...info, tg }); }
        rep.tick('repair states');
      }
    }
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
