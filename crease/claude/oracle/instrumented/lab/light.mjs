// Maximum possible light move at each end while the width is at least
// 2b. The first interval covering a position from the deepest direction
// wins. Its new coverage is a contiguous prefix (suffix on the right).
// Zero means that no light jump is available from this end.
export function lightJumps(radius, b, n, fromLeft=radius, fromRight=radius) {globalThis.__c.n++;
  const left = new Int32Array(n+1), right = new Int32Array(n+1)
  let cut=n
  for (let h=n-1; h>0; h--) {globalThis.__c.n++;if (radius[h]<=b) {
    const start=h-fromLeft[h]
    for (let x=start; x<Math.min(cut,h); x++) {globalThis.__c.n++;left[x]=h-x}
    cut=Math.min(cut,start)
  }}
  cut=0
  for (let h=1; h<n; h++) {globalThis.__c.n++;if (radius[h]<=b) {
    const end=h+fromRight[h]
    for (let y=end; y>Math.max(cut,h); y--) {globalThis.__c.n++;right[y]=y-h}
    cut=Math.max(cut,end)
  }}
  return { left, right }
}
