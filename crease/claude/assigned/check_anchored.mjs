// Tests of anchored.mjs.  usage: node check_anchored.mjs exhaustive <maxN> | mid <trials> <seed> | large <lgmax>
import { cubic, words, rng } from './ref.mjs'
import { anchored } from './anchored.mjs'
import { families, block, theta, flip } from './families.mjs'
import { quadratic, verify } from '../../lab/quadratic.mjs'
import { sparse } from '../../lab/sparse.mjs'
import { dyadic } from '../../lab/dyadic.mjs'
const [mode, a, b] = process.argv.slice(2)
if (mode === 'exhaustive') {
  let c = 0
  for (let n = 1; n <= +a; n++) for (const s of words(n)) {
    const { opt } = cubic(s), r = anchored(s)
    if (r.cost !== opt) throw Error(`cost ${r.cost} != ${opt} on ${s}`)
    verify(s, r.moves); c++
  }
  console.log(JSON.stringify({ mode, maxMarks: +a, words: c, result: 'all optimal, all witnesses replayed' }))
} else if (mode === 'mid') {
  // structured + random words of 20..600 marks against my cubic DP (<=160) and the lab quadratic
  const r = rng(+b); let c = 0, cub = 0
  const gens = [n => families.random(n, 1 + Math.floor(r() * 1e9)), n => families.genfold(n, 1 + Math.floor(r() * 1e9)),
    n => block(n, 2 + Math.floor(r() * Math.sqrt(n) * 2), 1 + Math.floor(r() * 1e9)), n => families.nestedBlocks(n, 1 + Math.floor(r() * 1e9)),
    n => families.paperfold(n + 40).slice(Math.floor(r() * 40)).slice(0, n), n => families.fibhinge(n), n => families.multiBlock(n, 1 + Math.floor(r() * 1e9)),
    n => { const u = families.random(n >> 1, 1 + Math.floor(r() * 1e9)); return (u + (r() < .5 ? 'M' : 'V') + theta(u)).slice(0, n) }]
  for (let t = 0; t < +a; t++) {
    const n = 20 + Math.floor(r() * 580)
    let s = gens[t % gens.length](n)
    for (let k = Math.floor(r() * 4); k > 0; k--) s = flip(s, Math.floor(r() * s.length))
    const res = anchored(s), q = quadratic(s).length
    if (res.cost !== q) throw Error(`cost ${res.cost} != quadratic ${q} on ${s}`)
    if (s.length <= 160) { if (cubic(s).opt !== q) throw Error('cubic != quadratic on ' + s); cub++ }
    verify(s, res.moves); c++
  }
  console.log(JSON.stringify({ mode, trials: c, seed: +b, alsoCubic: cub, result: 'all equal, witnesses replayed' }))
} else if (mode === 'large') {
  const out = []
  for (const fam of Object.keys(families)) for (let lg = 10; lg <= +a; lg += 2) for (const d of [-1, 0, 37]) {
    const n = 2 ** lg + d, s = families[fam](n)
    const res = anchored(s); verify(s, res.moves)
    const sp = sparse(s).moves.length
    if (res.cost !== sp) throw Error(`anchored ${res.cost} != sparse ${sp} on ${fam} n=${n}`)
    let dy = null, qu = null
    if (lg <= 16) { dy = dyadic(s).moves.length; if (dy !== res.cost) throw Error(`dyadic ${dy} on ${fam} n=${n}`) }
    if (lg <= 14) { qu = quadratic(s).length; if (qu !== res.cost) throw Error(`quadratic ${qu} on ${fam} n=${n}`) }
    out.push(`${fam} n=${n} turns=${res.cost}${dy === null ? '' : ' =dyadic'}${qu === null ? '' : ' =quadratic'} =sparse`)
  }
  console.log(out.join('\n')); console.log(JSON.stringify({ mode, cases: out.length, result: 'all equal, witnesses replayed' }))
}
