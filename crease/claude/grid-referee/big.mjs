// Symbolic verification of large transcripts.  node big.mjs wide|default <a...>   (n = 2^a - 1, or n=<number>)
import { verify } from './symbolic.mjs'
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
