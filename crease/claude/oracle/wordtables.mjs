// Exact tables for EVERY complete M/V word on EVERY cut of a strip with up to
// ~22 panels, by lifting the all-hinges interval recurrence (brief's reduced
// view, validated against the vertex oracle in diff-deep.mjs) to all words at
// once. cost(l,r)[word] = minimum turns (255 = cannot fold), where bit i of
// the local word is 1 iff mark l+1+i is V.
export function wordTables(gaps) {
  const N = gaps.length;
  if (N > 26) throw new Error("wordTables: at most 26 panels");
  const T = Array.from({ length: N + 1 }, () => Array(N + 1).fill(null));
  for (let l = 0; l < N; l++) T[l][l + 1] = Uint8Array.of(0);
  for (let w = 2; w <= N; w++) for (let l = 0; l + w <= N; l++) {
    const r = l + w, size = 2 ** (w - 1), out = new Uint8Array(size).fill(255);
    // geometry-legal hinges
    const L = [], Rr = [];
    for (let k = 1; 2 * k <= w; k++) {
      let c = l + k, ok = true;
      for (let d = 1; d < k && ok; d++) if (gaps[c - d] !== gaps[c + d - 1]) ok = false;
      if (ok && !(gaps[c - k] > gaps[c + k - 1])) L.push(k);
      c = r - k; ok = true;
      for (let d = 1; d < k && ok; d++) if (gaps[c - d] !== gaps[c + d - 1]) ok = false;
      if (ok && !(gaps[c + k - 1] > gaps[c - k])) Rr.push(k);
    }
    for (const k of L) {
      const child = T[l + k][r], p = k - 1; // hinge at local bit p
      for (let word = 0; word < size; word++) {
        const cv = child[word >>> k];
        if (cv + 1 >= out[word]) continue;
        let ok = true;
        for (let d = 1; d < k; d++) if ((((word >>> (p - d)) ^ (word >>> (p + d))) & 1) === 0) { ok = false; break; }
        if (ok) out[word] = cv + 1;
      }
    }
    for (const k of Rr) {
      const c = r - k, child = T[l][c], p = c - l - 1, low = 2 ** p - 1;
      for (let word = 0; word < size; word++) {
        const cv = child[word & low];
        if (cv + 1 >= out[word]) continue;
        let ok = true;
        for (let d = 1; d < k; d++) if ((((word >>> (p - d)) ^ (word >>> (p + d))) & 1) === 0) { ok = false; break; }
        if (ok) out[word] = cv + 1;
      }
    }
    T[l][r] = out;
  }
  // signs: M/V/? string for the WHOLE strip. Returns {count, turns} for the cut.
  function query(signs, l = 0, r = N) {
    let fixed = 0, free = 0;
    for (let j = l + 1; j < r; j++) { const c = signs[j - 1]; if (c === '?') free |= 1 << (j - l - 1); else if (c === 'V') fixed |= 1 << (j - l - 1); }
    const t = T[l][r];
    let count = 0, turns = 255;
    for (let sub = free; ; sub = (sub - 1) & free) {
      const v = t[fixed | sub];
      if (v !== 255) { count++; if (v < turns) turns = v; }
      if (sub === 0) break;
    }
    return { count, turns: turns === 255 ? Infinity : turns };
  }
  return { T, query, N };
}
