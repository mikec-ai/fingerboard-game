// When does Grid put an old tip at a later hinge?  Claim (proved in REPORT): in a phase of left
// folds with hinges h_1 < h_2 < ..., turn i >= 3 has an old tip at its hinge iff its step equals
// the previous step, h_i - h_(i-1) = h_(i-1) - h_(i-2)  (a tied gap), and never otherwise.
// Checked here by explicit simulation for every n <= N in default mode.
const dir = process.env.CODEX_DIR || '/Users/collier/projects/fingerboard-game-codex/crease/construction'
const { grid } = await import(dir + '/grid.mjs')
const N = Number(process.argv[2] || 1200)
let firstN = 0, turns = 0, tipTurns = 0, tied = 0, mism = 0, moving = 0, other = 0
for (let n = 1; n <= N; n++) {
  const p = new Int32Array(n + 2)
  for (const ph of grid(n)) {
    if (ph.length < 2) { turns += ph.length; continue }
    for (let j = 0; j <= n + 1; j++) p[j] = j
    for (let k = 0; k < ph.length; k++) {
      const H = ph[k].h; let tip = false
      for (let j = 1; j <= n; j++) if (p[j] === H && p[j - 1] === p[j + 1]) { tip = true; if (p[j - 1] < H) moving++; else other++ }
      const tie = k >= 2 && H - ph[k - 1].h === ph[k - 1].h - ph[k - 2].h
      if (tie !== tip) mism++
      turns++; if (tip) { tipTurns++; if (!firstN) firstN = n } if (tie) tied++
      for (let j = 0; j <= n + 1; j++) if (p[j] < H) p[j] = 2 * H - p[j]
    }
  }
}
console.log(`n = 1..${N} default mode: ${turns} turns, ${tipTurns} with an old tip at the hinge (first at n = ${firstN}); tied gaps ${tied}; mismatches between "tied gap" and "tip at hinge": ${mism}`)
console.log(`tip touches with both panels on the moving side: ${moving}; on the stationary side: ${other}`)
