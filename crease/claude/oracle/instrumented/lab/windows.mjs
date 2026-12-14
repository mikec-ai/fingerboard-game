// For each boundary x find the nearest end of an interval with a
// possible opening from x. Sweeping outward only increases the distance
// to each candidate, so a failed reach test discards it permanently.
export function opening(reach,n,dir) {globalThis.__c.n++;
  const stop=dir===1 ? n : 0
  const result=new Int32Array(n+1), stack=new Int32Array(n)
  let size=0
  for (let x=stop-dir; x>=0 && x<=n; x-=dir) {globalThis.__c.n++;
    if (x+dir!==stop) stack[size++]=x+dir
    while (size) {globalThis.__c.n++;
      const h=stack[size-1]
      if ((h-x)*dir<=reach[h]) break
      size--
    }
    result[x]=size ? 2*stack[size-1]-x : stop+dir
  }
  return result
}

// Every impossible interval contains a piece with at least two panels
// and no admissible opening. Record a new piece only when it starts
// strictly later than all previous ones. This removes every nonminimal
// obstruction, including ties with the same left edge and a later end.

export function noOpening(A,B) {globalThis.__c.n++;
  const n=A.length-1
  const start=new Int32Array(n+1).fill(-1), stack=new Int32Array(n)
  let size=0
  for (let r=2; r<=n; r++) {globalThis.__c.n++;
    stack[size++]=r-2
    while (size && A[stack[size-1]]<=r) {globalThis.__c.n++;size--}
    const x=size ? stack[size-1] : -1
    start[r]=x>B[r] ? Math.max(x,start[r-1]) : start[r-1]
  }
  return start
}

// start[r] is the largest impossible left endpoint for this right end,
// or -1 if all starts work. A strict increase is a minimal obstruction.
export function frontier(start) {globalThis.__c.n++;
  const n=start.length-1, end=new Int32Array(n+1)
  let count=0n
  for (let r=1; r<=n; r++) {globalThis.__c.n++;
    end[r]=start[r]>start[r-1] ? r : end[r-1]
    count+=BigInt(r-1-start[r])
  }
  function possible(l=0,r=n) {globalThis.__c.n++;
    if (!Number.isInteger(l) || !Number.isInteger(r) || l<0 || l>=r || r>n)
      throw new RangeError('Expected original panel boundaries 0 ≤ l < r ≤ n')
    return l>start[r]
  }
  function blocker(l=0,r=n) {globalThis.__c.n++;
    return possible(l,r) ? null : {l:start[r],r:end[r]}
  }
  return {possible,blocker,count}
}
