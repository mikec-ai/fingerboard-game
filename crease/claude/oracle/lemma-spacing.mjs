// The O(N sqrt N) bound of lab/sparse.mjs and the O(N log^2 N) bound of
// lab/dyadic.mjs rest on a spacing fact: among any b consecutive marks at most
// two have mirror radius > b. Exhaustive check over all M/V words (first sign
// fixed by symmetry) through 21 marks (24 with --long), plus the largest total
// radius (the work of strip/interval.ts mirrorLimits) per length.
const LONG = process.argv.includes('--long');
function radii(bits, n) {
  const r = new Int32Array(n + 1);
  for (let h = 1; h <= n; h++) { let k = 1; while (h - k >= 1 && h + k <= n && (((bits >> (h - k - 1)) ^ (bits >> (h + k - 1))) & 1)) k++; r[h] = k; }
  return r;
}
let worst = 0, bad = null;
for (let n = 2; n <= (LONG ? 24 : 21); n++) {
  let maxSum = 0;
  for (let w = 0; w < 2 ** (n - 1); w++) {
    const r = radii(w, n);
    let s = 0; for (let h = 1; h <= n; h++) s += r[h];
    if (s > maxSum) maxSum = s;
    for (let b = 1; b <= n; b++) {
      let c = 0;
      for (let h = 1; h <= n; h++) { if (r[h] > b) c++; if (h > b && r[h - b] > b) c--; if (c > worst) { worst = c; if (c > 2) bad = { n, w, b }; } }
    }
  }
  console.log(`n=${n}: max total radius ${maxSum} (${(maxSum / n).toFixed(2)} n, ${(maxSum / (n * Math.log2(n))).toFixed(2)} n log2 n)`);
}
console.log(`most centres with radius > b in any window of b marks: ${worst}` + (bad ? ' COUNTEREXAMPLE ' + JSON.stringify(bad) : ' (claim: at most 2)'));
process.exitCode = bad ? 1 : 0;
