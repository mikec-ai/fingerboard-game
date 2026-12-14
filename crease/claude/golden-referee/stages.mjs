// Direct test of the ownership induction (pages 2, 5, 6) on the emitted program,
// using only world turns: the stage of a carrier phase is read off its last gap
// d = F(i-8); single-fold phases take the stage of the preceding carrier, and the
// trailing run of singles (last edge repairs + base) is tagged iLast+1.
// Checked for every write of every phase:
//   (a) a V write made in stage j lands on a site with ||x|| <= 56 phi^-j   (mistakes stay in W_j)
//   (b) every site x of level l (x in W_l \ W_{l+1}, l>=9) receives an M write with tag >= min(l+1, iLast+1)
// (a)+(b) imply the final all-M result for ANY initial ink.
import {compile} from '/Users/collier/projects/fingerboard-game-codex/crease/strict/compile.mjs'
import {Line} from './sim.mjs'
const F = [0, 1]; while (F.length < 90) F.push(F.at(-1) + F.at(-2))
const PHI = (1 + Math.sqrt(5)) / 2
// frac(x*(phi-1)) to ~1e-15 for x < 2^27: split phi-1 into a 26-bit head and a tail
const HI = Math.floor((PHI - 1) * 2 ** 26) / 2 ** 26, LO = 0.6180339887498948482045868343656381 - HI
const norm = x => { const a = x * HI; let v = (a - Math.floor(a)) + x * LO; v -= Math.round(v); return Math.abs(v) }
const T = []; for (let j = 0; j < 80; j++) T.push(56 * PHI ** -j)
const stageOf = new Map(); for (let k = 2; k < 80; k++) stageOf.set(F[k], k + 8)
let allOk = true
for (const arg of process.argv.slice(2)) {
  const n = Number(eval(arg))
  if (n >= 2 ** 27) throw new Error('float split only valid below 2^27')
  const mtag = new Uint8Array(n + 2), line = new Line(1 << 16)
  let stage = 10, bad = 0, ambiguous = 0, vWrites = 0, mWrites = 0, worst = 0, carriers = 0
  const phases = [...compile(n, 'M', {policy: 'order'})]
  let lastCarrier = -1
  phases.forEach((p, k) => { if (p.length > 1) lastCarrier = k })
  let iLast = 9
  phases.forEach((p, k) => {
    line.reset()
    if (p.length > 1) { const s = stageOf.get(p.at(-1).h - p.at(-2).h); if (!(s >= stage)) throw new Error('stage order'); stage = s; iLast = s; carriers++ }
    const tag = k > lastCarrier ? iLast + 1 : stage
    for (const t of p) {
      const c = line.fold(t.h, t.left, (x, rising) => {
        if (x < 1 || x > n) throw new Error('exterior')
        if ((t.sense === 'M') === rising) { mWrites++; if (tag > mtag[x]) mtag[x] = tag }
        else {
          vWrites++
          const r = norm(x) / T[stage]
          if (r > worst) worst = r
          if (r > 1 + 1e-7) bad++
          else if (r > 1 - 1e-7) ambiguous++
        }
      })
      if (c) throw new Error('contact')
    }
  })
  let uncovered = 0, levels = new Map()
  for (let x = 1; x <= n; x++) {
    const v = norm(x); let l = 9
    while (v <= T[l + 1] * (1 + 1e-9)) l++
    const need = Math.min(l + 1, iLast + 1)
    if (mtag[x] < need) { uncovered++; if (uncovered < 4) console.log(`  site ${x} level ${l} best M tag ${mtag[x]}`) }
  }
  const ok = bad === 0 && uncovered === 0; allOk &&= ok
  console.log(`n=${n}: ${ok ? 'ok' : 'FAIL'}; stages 10..${iLast}, ${carriers} carrier phases; ${vWrites} V writes all inside their stage window (worst ||x||/(56 phi^-j) = ${worst.toFixed(6)}, ${bad} outside, ${ambiguous} within 1e-7 of the edge); ${mWrites} M writes; ${uncovered} sites lack an M write from the owning stage`)
}
process.exit(allOk ? 0 : 1)
