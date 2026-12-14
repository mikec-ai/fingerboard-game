// Are Codex's own plan checkers as strict as the model? Feed the same move
// lists (solver output, then randomly corrupted) to my vertex replay and to
//   mixed/oracle.mjs replay, review/oracle/vertex.mjs verify,
//   strip/verify.ts verify (unit, fixed signs), lab/quadratic.mjs verify.
// A list accepted by one and rejected by another is reported.
import { replayMoves, replayWorld, randWord, unfoldStrip, reporter, rng, flip, ROOT, U } from './lib.mjs';
const mo = await import(ROOT + '/mixed/oracle.mjs');
const vo = await import(ROOT + '/review/oracle/vertex.mjs');
const sv = await import(ROOT + '/strip/verify.ts');
const qv = await import(ROOT + '/lab/quadratic.mjs');
const { schedule } = await import(ROOT + '/review/scan.mjs');
const { shortestMixed } = await import(ROOT + '/review/mixed.mjs');
const { shortestAssigned } = await import(ROOT + '/lab/assigned.mjs');

const LONG = process.argv.includes('--long');
const rep = reporter('checker fuzz' + (LONG ? ' (long)' : ''));
const R = rng(90210);
const acc = (f) => { try { f(); return true; } catch { return false; } };
function corrupt(moves, n) {
  const m = moves.map((x) => ({ ...x }));
  const k = Math.floor(R() * 6);
  if (!m.length) return m;
  const i = Math.floor(R() * m.length);
  if (k === 0) m[i].left = !m[i].left;
  else if (k === 1) m[i].sense = flip(m[i].sense);
  else if (k === 2) m[i].at = 1 + Math.floor(R() * n);
  else if (k === 3) m.splice(i, 1);
  else if (k === 4) { const j = Math.floor(R() * m.length); [m[i], m[j]] = [m[j], m[i]]; }
  else m.splice(i, 0, { at: 1 + Math.floor(R() * n), left: R() < 0.5, sense: R() < 0.5 ? 'M' : 'V' });
  return m;
}
for (let t = 0; t < (LONG ? 400000 : 60000); t++) {
  const N = 2 + Math.floor(R() * 9), unit = t % 2 === 0;
  let { gaps, signs } = unfoldStrip(R, N, { maxW: 3, unit });
  const fixed = t % 3 !== 0;
  if (!fixed) signs = [...signs].map((c) => (R() < 0.4 ? '?' : c)).join('');
  const strip = { gaps, signs };
  let moves = (t % 4 === 0 ? schedule(strip).moves : fixed ? shortestAssigned(strip).moves : shortestMixed(strip).moves);
  const rounds = Math.floor(R() * 3);
  for (let j = 0; j < rounds; j++) moves = corrupt(moves, N - 1);
  const mine = replayMoves(gaps, signs, moves).ok;
  const a = acc(() => mo.replay(strip, { foldable: true, moves }));
  const b = acc(() => vo.verify(strip, moves));
  if (a !== mine) rep.fail('mixed/oracle.mjs replay disagrees with my replay', { gaps, signs, moves, theirs: a, mine, why: replayMoves(gaps, signs, moves).reason });
  if (b !== mine) rep.fail('review/oracle/vertex.mjs verify disagrees with my replay', { gaps, signs, moves, theirs: b, mine, why: replayMoves(gaps, signs, moves).reason });
  rep.tick(mine ? 'accepted lists' : 'rejected lists');
  if (unit && fixed) {
    // these two take world coordinates and let either side move: compare with my world-coordinate replay
    const w = replayWorld(gaps, signs, moves);
    const c = acc(() => sv.verify(signs, { model: 'crease/strip-a1/v1', pattern: signs, moves }));
    const d = acc(() => qv.verify(signs, moves));
    if (c !== w.ok) rep.fail('strip/verify.ts disagrees with my world replay', { signs, moves, theirs: c, mine: w.ok, why: w.reason });
    if (d !== w.ok) rep.fail('quadratic.mjs verify disagrees with my world replay', { signs, moves, theirs: d, mine: w.ok, why: w.reason });
    if (mine && !w.ok) rep.fail('my two replays disagree (harness bug)', { signs, moves });
    rep.tick('unit fixed lists through the A1 verifiers');
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
