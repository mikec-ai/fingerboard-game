// Exact set of foldable complete words for every cut of a strip with up to a
// few hundred panels, WITHOUT assuming Codex's structure theorems.
// The all-hinges interval recurrence (brief's reduced view) says
//   F(l,r) = union over geometry-legal hinges of
//            { words : mirrored marks opposite } ∩ F(child).
// Every term is an affine subspace over GF(2) described by "these two marks
// differ" constraints, so F(l,r) is kept as a list of maximal subspaces (a
// subspace contained in another is dropped; nothing else is discarded).
// If Codex's "one schedule serves every feasible completion" theorem holds,
// each list has length <= 1; the code does not rely on that and reports the
// longest list it met. Validated against wordtables.mjs in diff-affine.mjs.

function canonical(parent, parity, lo, hi) {
  // DSU arrays over marks lo..hi-1 -> canonical root (min element) / parity to root
  const find = (i) => { let p = 0, x = i; while (parent[x] !== x) { p ^= parity[x]; x = parent[x]; } return [x, p]; };
  const n = hi - lo, root = new Int32Array(n), par = new Uint8Array(n), minOf = new Map();
  const tmp = [];
  for (let i = lo; i < hi; i++) { const [r, p] = find(i); tmp.push([r, p]); if (!minOf.has(r)) minOf.set(r, [i, p]); }
  for (let i = lo; i < hi; i++) { const [r, p] = tmp[i - lo]; const [m, pm] = minOf.get(r); root[i - lo] = m; par[i - lo] = p ^ pm; }
  return { lo, hi, root, par, classes: minOf.size, key: root.join(',') + '|' + par.join('') };
}
// child subspace (over marks child.lo..child.hi-1) plus pairs [i,j] that must differ, on marks lo..hi-1
function extend(child, lo, hi, pairs) {
  const parent = new Int32Array(hi + 1), parity = new Uint8Array(hi + 1);
  for (let i = lo; i < hi; i++) parent[i] = i;
  if (child) for (let i = child.lo; i < child.hi; i++) { parent[i] = child.root[i - child.lo]; parity[i] = child.par[i - child.lo]; }
  const find = (i) => { let p = 0, x = i; while (parent[x] !== x) { p ^= parity[x]; x = parent[x]; } return [x, p]; };
  for (const [a, b] of pairs) {
    const [ra, pa] = find(a), [rb, pb] = find(b);
    if (ra === rb) { if ((pa ^ pb) !== 1) return null; continue; }
    parent[ra] = rb; parity[ra] = pa ^ pb ^ 1;
  }
  return canonical(parent, parity, lo, hi);
}
const contained = (A, B) => { // A ⊆ B (same mark range)
  for (let i = 0; i < B.root.length; i++) { const bi = B.root[i] - B.lo; if (A.root[i] !== A.root[bi] || (A.par[i] ^ A.par[bi]) !== B.par[i]) return false; }
  return true;
};

export function affineTables(gaps) {
  const N = gaps.length;
  const F = Array.from({ length: N + 1 }, () => Array(N + 1).fill(null));
  let longestList = 0;
  for (let l = 0; l < N; l++) F[l][l + 1] = [canonical(new Int32Array(l + 2), new Uint8Array(l + 2), l + 1, l + 1)];
  for (let w = 2; w <= N; w++) for (let l = 0; l + w <= N; l++) {
    const r = l + w, list = [], seen = new Set();
    const add = (S) => {
      if (!S || seen.has(S.key)) return;
      seen.add(S.key);
      for (const T of list) if (contained(S, T)) return;
      for (let i = list.length - 1; i >= 0; i--) if (contained(list[i], S)) list.splice(i, 1);
      list.push(S);
    };
    for (let k = 1; 2 * k <= w; k++) {
      for (const left of [true, false]) {
        const c = left ? l + k : r - k;
        let ok = true;
        for (let d = 1; d < k && ok; d++) if (gaps[c - d] !== gaps[c + d - 1]) ok = false;
        if (!ok) continue;
        if (left ? gaps[c - k] > gaps[c + k - 1] : gaps[c + k - 1] > gaps[c - k]) continue;
        const pairs = []; for (let d = 1; d < k; d++) pairs.push([c - d, c + d]);
        for (const child of (left ? F[c][r] : F[l][c])) add(extend(child, l + 1, r, pairs));
      }
    }
    F[l][r] = list;
    if (list.length > longestList) longestList = list.length;
  }
  // number of foldable completions of the cut as {count: BigInt}; prices optional -> {cost, ties}
  function restrict(S, signs) {
    // returns number of classes left free, or -1 if the pins contradict S
    const val = new Map(); let free = S.classes;
    for (let i = S.lo; i < S.hi; i++) {
      const c = signs[i - 1]; if (c === '?') continue;
      const v = (c === 'V' ? 1 : 0) ^ S.par[i - S.lo], rt = S.root[i - S.lo];
      if (val.has(rt)) { if (val.get(rt) !== v) return -1; } else { val.set(rt, v); free--; }
    }
    return free;
  }
  function meet(A, B) {
    const pairs = [], same = [];
    // encode B's constraints as extra relations on top of A
    const parent = new Int32Array(A.hi + 1), parity = new Uint8Array(A.hi + 1);
    for (let i = A.lo; i < A.hi; i++) { parent[i] = A.root[i - A.lo]; parity[i] = A.par[i - A.lo]; }
    const find = (i) => { let p = 0, x = i; while (parent[x] !== x) { p ^= parity[x]; x = parent[x]; } return [x, p]; };
    for (let i = B.lo; i < B.hi; i++) {
      const j = B.root[i - B.lo], rel = B.par[i - B.lo]; if (j === i) continue;
      const [ra, pa] = find(i), [rb, pb] = find(j);
      if (ra === rb) { if ((pa ^ pb) !== rel) return null; continue; }
      parent[ra] = rb; parity[ra] = pa ^ pb ^ rel;
    }
    return canonical(parent, parity, A.lo, A.hi);
  }
  function count(signs, l = 0, r = N) {
    const list = F[l][r];
    if (list.length === 0) return 0n;
    if (list.length === 1) { const f = restrict(list[0], signs); return f < 0 ? 0n : 1n << BigInt(f); }
    if (list.length > 12) throw new Error('affine: union too long for inclusion-exclusion');
    let total = 0n;
    for (let m = 1; m < 1 << list.length; m++) {
      let S = null, bits = 0, dead = false;
      for (let i = 0; i < list.length && !dead; i++) if ((m >> i) & 1) { bits++; S = S ? meet(S, list[i]) : list[i]; if (!S) dead = true; }
      if (dead) continue;
      const f = restrict(S, signs); if (f < 0) continue;
      total += (bits & 1 ? 1n : -1n) * (1n << BigInt(f));
    }
    return total;
  }
  // cheapest foldable completion under prices[i] = [M price, V price] (numbers), pins hard.
  // Only when the cut's set is a single subspace; otherwise returns undefined.
  function optimum(signs, prices, l = 0, r = N) {
    const list = F[l][r];
    if (list.length === 0) return null;
    if (list.length !== 1) return undefined;
    const S = list[0], cls = new Map();
    for (let i = S.lo; i < S.hi; i++) {
      const rt = S.root[i - S.lo]; let e = cls.get(rt); if (!e) cls.set(rt, (e = { c: [0, 0], ban: [false, false] }));
      for (let v = 0; v < 2; v++) { // v = value of the root bit
        const sign = v ^ S.par[i - S.lo]; // 0 = M, 1 = V at mark i
        e.c[v] += prices[i - 1][sign];
        if (signs[i - 1] !== '?' && (signs[i - 1] === 'V' ? 1 : 0) !== sign) e.ban[v] = true;
      }
    }
    let cost = 0, ties = 0;
    for (const e of cls.values()) {
      if (e.ban[0] && e.ban[1]) return null;
      if (e.ban[0]) cost += e.c[1]; else if (e.ban[1]) cost += e.c[0];
      else { cost += Math.min(e.c[0], e.c[1]); if (e.c[0] === e.c[1]) ties++; }
    }
    return { cost, exponent: ties };
  }
  return { F, count, optimum, N, longestList: () => longestList };
}
