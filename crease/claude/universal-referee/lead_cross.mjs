// Runs the lead reviewer's carried replay (crease/claude/lead/grid-replay.mjs, function replay, text
// extracted unchanged) and strict replay (golden-replay.mjs) on programs dumped by dump_programs.py.
import { readFileSync } from 'node:fs'
const grab = (file, end) => { const s = readFileSync(file, 'utf8'); const a = s.indexOf('function replay('); return s.slice(a, s.indexOf(end, a)) }
const carried = new Function(grab('../lead/grid-replay.mjs', '\nconst targets') + '; return replay')()
const strict = new Function(grab('../lead/golden-replay.mjs', '\nconst motifs') + '; return replay')()
const items = JSON.parse(readFileSync(process.argv[2], 'utf8'))
let ok = 0, strictRejected = 0, turns = 0
for (const { n, name, w, prog } of items) {
  const phases = prog.map(ph => ph.map(([h, s]) => ({ h, left: true, sense: s === 1 ? 'M' : 'V' })))
  let r
  try { r = carried(n, phases, j => w[j - 1] === 1) }
  catch (e) { if (!/pairing lemma/.test(e.message)) throw Error(`${name} n=${n}: ${e.message}`); r = null }
  if (r) { ok++; turns += r.cost }
  try { strict(n, phases, j => w[j - 1] === 1) } catch (e) { strictRejected++ }
}
console.log(`lead's carried replay: ${ok} of ${items.length} programs legal and exact (${turns} turns); lead's strict replay rejects ${strictRejected} of ${items.length}`)
