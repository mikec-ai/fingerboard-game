// Exact optimum for EVERY partial word of length <= n (unit strips), by plain
// dynamic programming over base-3 codes in the reduced interval model.
// digit 0='?', 1='M', 2='V'; mark i (1-based) is digit i-1 (little endian).
// No pruning, no symmetry, no bounds: this is the reference table.
export const L = '?MV'
export const encode = w => { let c = 0; for (let i = w.length - 1; i >= 0; i--) c = c * 3 + L.indexOf(w[i]); return c }
export const decode = (c, n) => { let s = ''; for (let i = 0; i < n; i++) { s += L[c % 3]; c = (c / 3) | 0 } return s }
export function buildTable(n) {
  const T = [new Uint8Array(1)]
  const pow = [1]; for (let i = 1; i <= n + 1; i++) pow.push(pow[i - 1] * 3)
  const d = new Uint8Array(n), out = new Uint8Array(n)
  for (let m = 1; m <= n; m++) {
    const cur = new Uint8Array(pow[m]), W = m + 1
    for (let code = 0; code < pow[m]; code++) {
      let x = code; for (let i = 0; i < m; i++) { d[i] = x % 3; x = (x / 3) | 0 }
      let best = 255
      for (let h = 1; h <= m; h++) {
        const kl = h, kr = W - h
        if (kl <= kr) { // left side moves; survivor marks h+1..m -> length m-h
          let ok = true, cc = 0
          for (let j = m - h - 1; j >= 0; j--) {
            let v = d[h + j]
            const dd = j + 1
            if (dd < kl) { const c = d[h - 1 - dd]; if (c) { if (v === c) { ok = false; break } v = 3 - c } }
            cc = cc * 3 + v
          }
          if (ok) { const t = 1 + T[m - h][cc]; if (t < best) best = t }
        }
        if (kr <= kl) { // right side moves; survivor marks 1..h-1
          let ok = true, cc = 0
          for (let j = h - 2; j >= 0; j--) {
            let v = d[j]
            const dd = h - 1 - j
            if (dd < kr) { const c = d[h - 1 + dd]; if (c) { if (v === c) { ok = false; break } v = 3 - c } }
            cc = cc * 3 + v
          }
          if (ok) { const t = 1 + T[h - 1][cc]; if (t < best) best = t }
        }
      }
      cur[code] = best
    }
    T.push(cur)
  }
  return T
}
