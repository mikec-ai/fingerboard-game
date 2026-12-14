// Brute-force array simulator on a finite stretch, used only to validate sim.mjs.
// pos[x] for material x in [-L,L]; every rule is applied site by site.
import {Line} from './sim.mjs'
export function brute(L, turns) {
  const off = L, pos = new Int32Array(2 * L + 1), tip = new Uint8Array(2 * L + 1)
  for (let x = -L; x <= L; x++) pos[x + off] = x
  const log = []
  for (const {h, left, sense} of turns) {
    const ev = []
    let contacts = 0
    for (let x = -L + 1; x < L; x++) if (pos[x + off] === h) {
      const a = pos[x - 1 + off], b = pos[x + 1 + off]
      if (a === b) { contacts++; if (!tip[x + off]) throw new Error('untracked tip') }
      else { ev.push([x, (a < b) ? sense : (sense === 'M' ? 'V' : 'M')]); tip[x + off] = 1 }
    }
    for (let x = -L; x <= L; x++) { const w = pos[x + off]; if (left ? w < h : w > h) pos[x + off] = 2 * h - w }
    log.push({ev, contacts})
  }
  return log
}
export function viaLine(turns) {
  const line = new Line(), log = []
  for (const {h, left, sense} of turns) {
    const ev = []
    const contacts = line.fold(h, left, (x, rising) => ev.push([x, rising ? sense : (sense === 'M' ? 'V' : 'M')]))
    ev.sort((a, b) => a[0] - b[0])
    log.push({ev, contacts})
  }
  return log
}
// deterministic rng
let seed = 20261214
const rnd = k => { seed = (Math.imul(seed, 1103515245) + 12345) >>> 0; return (seed >>> 8) % k }
let cases = 0, events = 0, contactCases = 0
for (let it = 0; it < 20000; it++) {
  const k = 1 + rnd(7), turns = []
  for (let j = 0; j < k; j++) turns.push({h: rnd(41) - 20, left: rnd(2) === 0, sense: rnd(2) ? 'M' : 'V'})
  const L = 400
  const a = brute(L, turns), b = viaLine(turns)
  // compare only events inside the trustworthy core |x| <= L-1 (all events are: worlds moved by < 2*20*k)
  const A = JSON.stringify(a), B = JSON.stringify(b)
  if (A !== B) { console.log('MISMATCH', JSON.stringify(turns), A, B); process.exit(1) }
  cases++; for (const s of a) { events += s.ev.length; if (s.contacts) contactCases++ }
}
console.log(`brute-vs-PL: ${cases} random programs (1-7 turns, both sides, hinges in [-20,20]) agree; ${events} crease events; ${contactCases} turns with tip contacts`)
