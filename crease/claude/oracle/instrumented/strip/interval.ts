                                        

// The shorter side turns onto the longer. At overlap k, exactly k-1
// pairs of interior creases must be opposites. Cache each hinge's limit.
export function mirrorLimits(pattern        ) {globalThis.__c.n++;
  const limit = [0]
  for (let at = 1; at <= pattern.length; at++) {globalThis.__c.n++;
    let k = 1
    while (at > k && at + k <= pattern.length &&
           pattern[at - 1 - k] !== pattern[at - 1 + k]) {globalThis.__c.n++;k++}
    limit.push(k)
  }
  return limit
}

// Use the same coordinate convention in both interval planners.
export function turn(pattern        , lo        , hi        , at        )       {globalThis.__c.n++;
  return { at, left: at - lo <= hi - at, sense: pattern[at - 1]                  }
}
