// Per-geometry tables built from the vertex oracle: for every M/V/? word on a
// given width vector, the number of foldable completions and the minimum
// number of turns. Ternary index: digit i (weight 3^i) is mark i+1, 0=M 1=V 2=?.
import { solve, geometry } from './oracle.mjs';

const cache = new Map();
export const D = { M: 0, V: 1, '?': 2 };
export function tern(signs) { let t = 0; for (let i = signs.length - 1; i >= 0; i--) t = t * 3 + D[signs[i]]; return t; }
export function untern(t, m) { let s = ''; for (let i = 0; i < m; i++) { s += 'MV?'[t % 3]; t = Math.floor(t / 3); } return s; }

export function tables(gaps, { keep = true } = {}) {
  const key = gaps.join(',');
  let e = cache.get(key);
  if (e) return e;
  const m = gaps.length - 1, size = 3 ** m;
  const turnsFixed = new Uint8Array(2 ** m); // 255 = not foldable
  const a = Array(m);
  for (let w = 0; w < 2 ** m; w++) {
    for (let i = 0; i < m; i++) a[i] = (w >> i) & 1 ? 'V' : 'M';
    const r = solve(gaps, a.join(''), false);
    turnsFixed[w] = r.foldable ? r.turns : 255;
  }
  const count = new Uint32Array(size), turns = new Uint8Array(size);
  const digits = new Int8Array(m);
  for (let t = 0; t < size; t++) {
    let p = -1, bin = 0;
    for (let i = 0, x = t; i < m; i++, x = Math.floor(x / 3)) { digits[i] = x % 3; if (digits[i] === 2) p = i; else if (digits[i] === 1) bin |= 1 << i; }
    if (p < 0) { turns[t] = turnsFixed[bin]; count[t] = turnsFixed[bin] === 255 ? 0 : 1; }
    else {
      const A = t - 2 * 3 ** p, B = t - 3 ** p;
      count[t] = count[A] + count[B];
      turns[t] = Math.min(turns[A], turns[B]);
    }
  }
  e = { m, count, turns, turnsFixed,
    countOf: (signs) => count[tern(signs)],
    turnsOf: (signs) => { const v = turns[tern(signs)]; return v === 255 ? Infinity : v; } };
  if (keep) { if (cache.size > 30000) cache.clear(); cache.set(key, e); }
  geometry(gaps); // (kept in oracle's own cache)
  return e;
}
