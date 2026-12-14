// Exact optima for all unit-spaced patterns of n creases (first letter M; the
// complement has the same value).  usage: node table.mjs NMIN NMAX [threads]
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads'
import { writeFileSync, mkdirSync } from 'node:fs'
import { makeStrip, minFolds } from './sim.mjs'
import { allLayers, crimpAll } from './heur.mjs'
const pat = (n, m) => [...Array(n)].map((_, i) => (m >> i) & 1 ? 'V' : 'M').join('')
if (!isMainThread) {
  const { n, T, t, models } = workerData, rows = []
  for (let m = t; m < (1 << (n - 1)); m += T) {
    const p = pat(n, m), s = makeStrip(p), r = { p, all: allLayers(p), h1: crimpAll(p) }
    for (const model of models) r[model] = minFolds(s, { model }).min
    rows.push(r)
  }
  parentPort.postMessage(rows)
} else {
  const [a, b, T = 16] = process.argv.slice(2).map(Number)
  mkdirSync(new URL('./data/', import.meta.url), { recursive: true })
  for (let n = a; n <= b; n++) {
    const models = n <= 12 ? ['some', 'oneOrAll', 'pos'] : ['some', 'oneOrAll']
    const t0 = Date.now()
    const parts = await Promise.all([...Array(T)].map((_, t) => new Promise((res, rej) => {
      const w = new Worker(new URL(import.meta.url), { workerData: { n, T, t, models } }); w.on('message', res); w.on('error', rej) })))
    const rows = parts.flat().sort((x, y) => (x.p < y.p ? -1 : 1))
    writeFileSync(new URL(`./data/n${n}.json`, import.meta.url), JSON.stringify(rows))
    console.log(`n=${n}: ${rows.length} patterns, ${((Date.now() - t0) / 1000).toFixed(1)}s`)
  }
}
