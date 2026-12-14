// Differential test: shortest program with unknown signs.
//   review/mixed.mjs shortestMixed, all 12 option combinations
//   review/explore/span.mjs spanBound, capacityBound, singletonBound (unit words):
//   a lower bound must never exceed the true optimum.
import { tables, untern, tern } from './tables.mjs';
import { replayPlan as replayMoves, words, widthVecs, randWord, unfoldStrip, reporter, rng, U, flip , ROOT } from './lib.mjs';
import { solve } from './oracle.mjs';
const { shortestMixed, canonical, project } = await import(ROOT + '/review/mixed.mjs');
const { fits, radii } = await import(ROOT + '/mixed/linear.ts');
const { spanBound, capacityBound, singletonBound } = await import(ROOT + '/review/explore/span.mjs');

const LONG = process.argv.includes('--long');
const rep = reporter('shortest mixed program and lower bounds' + (LONG ? ' (long)' : ''));
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };

const combos = [];
for (const quotient of [true, false]) for (const dominance of [true, false]) for (const bound of ['capacity', 'span', 'width']) combos.push({ quotient, dominance, bound });

function check(gaps, signs, want, opts, replayGaps = gaps) {
  for (const o of opts) {
    const a = tryCall('shortestMixed', { gaps, signs, o }, () => shortestMixed({ gaps, signs }, o));
    if (!a) continue;
    rep.tick('shortestMixed runs');
    if (a.turns !== want) { rep.fail('wrong optimum', { gaps, signs, o, got: a.turns, want }); continue; }
    if (want === Infinity) { if (a.moves.length) rep.fail('moves on infeasible', { gaps, signs, o }); continue; }
    if (a.moves.length !== want) rep.fail('plan length differs from stated cost', { gaps, signs, o });
    const r = replayMoves(replayGaps, signs, a.moves);
    if (!r.ok) rep.fail('illegal plan', { gaps, signs, o, reason: r.reason });
  }
}

// 0. the two claims underneath the search, tested directly (not through the memo):
//    (a) quotient: canonical(s) has the same optimum as s;
//    (b) recurrence: optimum(s) = 1 + min over legal (hinge, side) of optimum(project(s)).
{
  const maxN = LONG ? 12 : 10;
  for (let n = 1; n <= maxN; n++) {
    const T = tables(U(n + 1));
    for (let t = 0; t < 3 ** n; t++) {
      const w = untern(t, n), opt = T.turns[t];
      const c = canonical(w);
      if (T.turns[tern(c)] !== opt) rep.fail('quotient changes the optimum', { w, canonical: c, opt, other: T.turns[tern(c)] });
      let best = 255;
      for (let h = 1; h <= n; h++) for (const left of [true, false]) {
        const k = left ? h : n + 1 - h;
        if (2 * k > n + 1) continue;
        const ch = project(w, h, left);
        if (!ch) continue;
        const v = 1 + tables(U(ch.signs.length + 1)).turnsOf(ch.signs);
        if (v < best) best = v;
      }
      if (best !== opt) rep.fail('projection recurrence disagrees with the oracle', { w, opt, best });
    }
    rep.tick(`unit words: quotient invariance + projection recurrence (1..${maxN} marks)`, 3 ** n);
  }
  for (let N = 2; N <= (LONG ? 7 : 6); N++) for (const g of widthVecs(N, 3)) {
    const T = tables(g), rad = radii(g), n = N - 1;
    for (let t = 0; t < 3 ** n; t++) {
      const w = untern(t, n), opt = T.turns[t];
      if (T.turns[tern(canonical(w))] !== opt) rep.fail('quotient changes the optimum', { g, w });
      let best = 255;
      for (let h = 1; h <= n; h++) for (const left of [true, false]) {
        const k = left ? h : N - h;
        if (!fits(g, rad, h, left, k, N - k)) continue;
        const ch = project(w, h, left);
        if (!ch) continue;
        const v = 1 + tables(left ? g.slice(h) : g.slice(0, h)).turnsOf(ch.signs);
        if (v < best) best = Math.min(v, 255);
      }
      if (best !== opt) rep.fail('projection recurrence disagrees with the oracle', { g, w, opt, best });
      rep.tick('width strips: quotient invariance + projection recurrence');
    }
  }
}

// 1. lower bounds on unit words, exhaustive
{
  const maxN = LONG ? 15 : 13;
  let tight = 0, total = 0;
  for (let n = 1; n <= maxN; n++) {
    const T = tables(U(n + 1), { keep: n <= 11 });
    const size = 3 ** n;
    for (let t = 0; t < size; t++) {
      const w = untern(t, n), opt = T.turns[t];
      const width = Math.ceil(Math.log2(n + 1));
      const sp = spanBound(w), cp = capacityBound(w), sg = singletonBound(w);
      if (width > opt) rep.fail('unsound bound', { bound: 'width', w, value: width, opt });
      if (sp > opt) rep.fail('unsound bound', { bound: 'spanBound', w, value: sp, opt });
      if (cp > opt) rep.fail('unsound bound', { bound: 'capacityBound', w, value: cp, opt });
      if (sg > opt) rep.fail('unsound bound', { bound: 'singletonBound', w, value: sg, opt });
      total++; if (cp === opt) tight++;
    }
    rep.tick(`unit words with all bounds checked (1..${maxN} marks)`, size);
  }
  console.log(`   [info] capacityBound tight on ${tight} of ${total} unit words`);
}

// 2. shortestMixed on unit words, exhaustive
{
  const allN = LONG ? 11 : 9, defN = LONG ? 13 : 11;
  for (let n = 1; n <= defN; n++) {
    const T = tables(U(n + 1));
    const size = 3 ** n;
    for (let t = 0; t < size; t++) {
      const w = untern(t, n);
      check(U(n + 1), w, T.turns[t], n <= allN ? combos : combos.slice(0, 1));
    }
    rep.tick(`unit mixed words (all 12 option sets through ${allN} marks, defaults through ${defN})`, size);
  }
}

// 3. unequal widths, exhaustive
{
  const plan = LONG ? [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 3], [8, 2], [9, 2], [5, 5]] : [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 2], [8, 2]];
  for (const [N, W] of plan) for (const g of widthVecs(N, W)) {
    const T = tables(g);
    if (!T.countOf('?'.repeat(N - 1))) { check(g, '?'.repeat(N - 1), Infinity, combos); continue; }
    if (!LONG && N === 8 && (g[0] + g[2] + g[5]) % 3) continue;
    let t = 0;
    for (const w of words(N - 1, 'MV?')) {
      const v = T.turnsOf(w);
      check(g, w, v, N <= 7 ? combos : combos.slice(0, (t++ % 12) + 1).slice(-1).concat(combos[0]));
      rep.tick(`width strips (plan ${JSON.stringify(plan)})`);
    }
  }
}

// 4. random larger: unit and widths with up to 16 marks (vertex oracle direct), mostly-free words and adversarial pins
{
  const R = rng(606);
  const T = LONG ? 6000 : 800;
  for (let t = 0; t < T; t++) {
    const N = 10 + Math.floor(R() * 8);
    let gaps, signs;
    if (t % 3 === 0) { gaps = U(N); signs = randWord(R, N - 1, ['MV?', 'MV??', '????M', 'MMV?'][t % 4]); }
    else {
      ({ gaps, signs } = unfoldStrip(R, N, { maxW: 1 + Math.floor(R() * 3), unit: t % 3 === 1 }));
      const a = [...signs];
      for (let j = 0; j < a.length; j++) if (R() < [0.2, 0.5, 0.8][t % 3]) a[j] = '?';
      if (t % 4 === 1) { const p = Math.floor(R() * a.length); a[p] = flip(a[p]); }
      signs = a.join('');
    }
    const want = solve(gaps, signs, false).turns;
    check(gaps, signs, want, [combos[t % 12], combos[0]]);
    if (t % 9 === 0) check(gaps.map((x) => BigInt(x) * 2n ** 80n), signs, want, [combos[0]], gaps);
    rep.tick('random strips, 9..16 marks, vs vertex oracle');
  }
}
// 5. beyond any oracle (17..40 marks): the twelve option sets must agree with each other
//    (the plain search has no quotient, no dominance and only the width bound),
//    every plan must replay, and every lower bound must stay <= the common answer.
{
  const R = rng(1812);
  const T = LONG ? 20000 : 2500;
  let maxStates = 0;
  for (let t = 0; t < T; t++) {
    const N = 18 + Math.floor(R() * (t % 4 === 0 ? 23 : 12));
    let gaps, signs;
    if (t % 3 === 0) { gaps = U(N); signs = randWord(R, N - 1, ['MV?', 'MV??', 'MMV', 'MV???????'][t % 4]); }
    else {
      ({ gaps, signs } = unfoldStrip(R, N, { maxW: 1 + Math.floor(R() * 3), unit: t % 3 === 1 }));
      const a = [...signs];
      for (let j = 0; j < a.length; j++) if (R() < [0.15, 0.4, 0.7][t % 3]) a[j] = '?';
      if (t % 4 === 1) { const p = Math.floor(R() * a.length); a[p] = flip(a[p]); }
      signs = a.join('');
    }
    const first = tryCall('shortestMixed', { gaps, signs }, () => shortestMixed({ gaps, signs }));
    if (!first) continue;
    maxStates = Math.max(maxStates, first.stats.states);
    if (first.stats.states > 3000) { rep.tick('skipped as too slow for the plain search'); continue; }
    for (const o of combos) {
      const a = o === combos[0] ? first : tryCall('shortestMixed', { gaps, signs, o }, () => shortestMixed({ gaps, signs }, o));
      if (!a) continue;
      if (a.turns !== first.turns) rep.fail('option sets disagree', { gaps: gaps.join(','), signs, o, got: a.turns, default: first.turns });
      if (a.turns !== Infinity) { const r = replayMoves(gaps, signs, a.moves); if (!r.ok || a.moves.length !== a.turns) rep.fail('illegal plan', { gaps: gaps.join(','), signs, o, reason: r.reason }); }
      rep.tick('shortestMixed runs');
    }
    if (gaps.every((x) => x === 1) && first.turns !== Infinity) for (const [bn, bf] of [['spanBound', spanBound], ['capacityBound', capacityBound], ['singletonBound', singletonBound]]) {
      // first.turns is an upper bound on the optimum (the plan replays), so a larger "lower bound" is unsound
      if (bf(signs) > first.turns) rep.fail('unsound bound', { bound: bn, word: signs, value: bf(signs), upper: first.turns });
    }
    rep.tick('strips with 17..40 marks: twelve option sets cross-checked');
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
