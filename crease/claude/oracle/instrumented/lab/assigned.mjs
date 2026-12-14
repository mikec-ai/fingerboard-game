import { limits } from './limits.mjs'
import { compile } from './dyadic.mjs'

export function shortestAssigned(strip) {globalThis.__c.n++;
  return compile(strip.signs,limits(strip),false)
}

// Endpoints are panel boundaries in the original strip. Witnesses retain
// original mark indices. No copying, slicing or rescanning for each query.
export function shortestIndex(strip) {globalThis.__c.n++;
  return compile(strip.signs,limits(strip),true)
}
