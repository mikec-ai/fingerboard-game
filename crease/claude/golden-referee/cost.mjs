// Turn counts of the emitted program (no replay) versus n single folds.
import {instructions} from '/Users/collier/projects/fingerboard-game-codex/crease/strict/golden.mjs'
const cost = n => { let c = 0; for (const q of instructions(n)) c += q.offsets ? q.t + 2 : 1; return c }
let lastLoss = 0, firstWin = 0, maxRatio = 0, arg = 0
for (let n = 581; n <= 400000; n += (n < 3000 ? 1 : 53)) {
  const c = cost(n)
  if (c >= n) lastLoss = n; else if (!firstWin) firstWin = n
  if (c / n > maxRatio) { maxRatio = c / n; arg = n }
}
console.log(`sampled n in [581,3000] (every n) and (3000,400000] (step 53): first n with turns<n: ${firstWin}; last sampled n with turns>=n: ${lastLoss}; worst turns/n = ${maxRatio.toFixed(2)} at n=${arg}`)
for (const n of [580, 581, 1000, 10000, 50000, 2 ** 16, 2 ** 17, 2 ** 18]) console.log(`  n=${n}: turns=${cost(n)}`)
