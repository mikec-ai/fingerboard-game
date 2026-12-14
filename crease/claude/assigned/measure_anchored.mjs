// Work counters for anchored.mjs. usage: node measure_anchored.mjs <family> <log2 N>
import { anchored, counters as C } from './anchored.mjs'
import { families } from './families.mjs'
const [fam, lg] = process.argv.slice(2), N = 2 ** +lg, s = families[fam](N - 1)
const t0 = performance.now(), res = anchored(s), ms = Math.round(performance.now() - t0)
const states = C.S + C.T, work = states + C.queries + C.finds + C.unions
console.log(JSON.stringify({ solver: 'anchored', fam, lg: +lg, N, turns: res.cost, S: C.S, T: C.T, states, queries: C.queries, finds: C.finds, unions: C.unions,
  work, allocWords: C.words, statesPerNlog: +(states / (N * lg)).toFixed(4), SperNlog: +(C.S / (N * lg)).toFixed(4), maxLevelStatesPerN: +(Math.max(...C.levelStates) / N).toFixed(3),
  TperNlevels: +(C.T / (N * C.levelStates.length)).toFixed(4), queriesPerState: +(C.queries / C.levelStates.reduce((a, b) => a + b, 0)).toFixed(3),
  workPerNlog: +(work / (N * lg)).toFixed(3), allocPerNlog: +(C.words / (N * lg)).toFixed(3), ms }))
