// Lead reviewer's STRICT replay of Codex's all-layer programs (crease/signals/allfold.py,
// compile_word) on random words chosen by the lead. Programs come from a JSON dump:
// [{n, pol, w:"MV..", prog:[[ [axis, 'L'|'R', 'M'|'V'], ...], ...]}]. No Codex checker code used.
// The sign convention of the third field is not assumed: the replay records, for each written
// site, sense XOR rising, and accepts if ONE fixed convention reproduces the whole word.
import { readFileSync } from 'node:fs'
for (const { n, pol, w, prog } of JSON.parse(readFileSync(process.argv[2], 'utf8'))) {
  const a = new Int8Array(n + 2), p = new Float64Array(n + 2)   // a: +1 if sense==M on a rising layer or V on a falling one
  let cost = 0, long = 0, maxLayers = 0
  for (const phase of prog) {
    if (phase.length === 1) { const [H, , s] = phase[0]; if (H < 1 || H > n) throw Error('exterior'); a[H] = s === 'M' ? 1 : -1; cost++; continue }
    long++
    for (let j = 0; j <= n + 1; j++) p[j] = j
    for (const [H, side, s] of phase) {
      if ((H - p[0]) * (p[0] - p[1]) >= 0) throw Error(`exterior crease, left ray, n=${n} ${pol}`)
      if ((H - p[n + 1]) * (p[n + 1] - p[n]) >= 0) throw Error(`exterior crease, right ray, n=${n} ${pol}`)
      let fresh = 0
      for (let j = 1; j <= n; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) throw Error(`old tip ${j} on hinge ${H}, n=${n} ${pol}`)
        a[j] = (s === 'M') === (p[j - 1] < p[j]) ? 1 : -1; fresh++
      }
      if (!fresh) throw Error('turn creases nothing')
      maxLayers = Math.max(maxLayers, fresh)
      const left = side === 'L'
      for (let j = 0; j <= n + 1; j++) if (left ? p[j] < H : p[j] > H) p[j] = 2 * H - p[j]
      cost++
    }
  }
  let same = 0, opp = 0, blank = 0
  for (let j = 1; j <= n; j++) { if (!a[j]) blank++; else if ((a[j] === 1) === (w[j - 1] === 'M')) same++; else opp++ }
  const ok = blank === 0 && (same === n || opp === n)
  console.log(`n=${n} ${pol.padEnd(5)}: ${ok ? 'STRICT-LEGAL AND EXACT' : `MISMATCH same=${same} opp=${opp} blank=${blank}`}; turns=${cost} = ${(cost / n).toFixed(3)} n = ${(cost * Math.log2(n) / n).toFixed(2)} n/lg n; multi-turn phases=${long}; most layers creased by one turn=${maxLayers}`)
}
