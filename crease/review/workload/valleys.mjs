// Post hoc coverage control, outside all timers. If the middle of
// three consecutive panels is strictly narrower than both neighbors,
// the three-panel section fails. Restriction propagates its failure to
// the whole cut. Absence of a valley certifies nothing.
export function valleys(job,summary) {
  let rejected=0,triples=0,longest=0
  const gaps = job.strip.gaps
  for (const [l,r] of job.cuts) {
    let scanned=0
    for (let i=l+1;i<r-1;i++) {
      scanned++
      if (gaps[i]<gaps[i-1] && gaps[i]<gaps[i+1]) {
        if (summary(l,r)!==null) throw Error('Valley inside a feasible cut')
        rejected++
        break
      }
    }
    triples+=scanned
    longest=Math.max(longest,scanned)
  }
  return {rejected,triples,longest}
}
