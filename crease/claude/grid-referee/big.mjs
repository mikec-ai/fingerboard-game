// Symbolic verification of large transcripts.  node big.mjs wide|default <a...>   (n = 2^a - 1, or n=<number>)
import { verify, BigSet } from './symbolic.mjs'
// SHIM=1: Codex's planner keeps its singleton repairs in a JS Set, which V8 caps at 2^24 entries; forced-wide
// plans beyond about n = 2^40 exceed that.  The shim replaces the global Set seen by the (unmodified) planner by
// a sharded set.  Only the order of the trailing one-turn phases changes.
if (process.env.SHIM === '1') globalThis.Set = BigSet
const dir = process.env.CODEX_DIR || '/Users/collier/projects/fingerboard-game-codex/crease/construction'
const { grid } = await import(dir + '/grid.mjs')
const wide = process.argv[2] === 'wide'
for (const arg of process.argv.slice(3)) {
  const n = arg.startsWith('n=') ? Number(arg.slice(2)) : 2 ** Number(arg) - 1
  for (const goal of (process.env.GOALS === 'all' ? [{}, { first: 'V', pleat: true }] : [{}])) {
    let t = Date.now()
    const P = grid(n, { wide, ...goal }); const tg = Date.now() - t; t = Date.now()
    const r = verify(n, P, goal)
    console.log(JSON.stringify({ n, lg: Math.log2(n + 1), wide, goal, ok: r.ok, reason: r.reason, ...r.stats, genMs: tg, checkMs: Date.now() - t }))
  }
}
