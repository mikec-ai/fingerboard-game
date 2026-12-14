import Decision
import Directed
import Frontier
import Schedule

-- The frontier specification uses integral coordinates. Report endpoints
-- as original cut indices to make gaps of unequal widths observable.
private def cutRow (word signs : String) : IO Unit := do
  let gaps := word.toList.map (fun c => c.toNat - '0'.toNat)
  let labels := signs.toList.toArray
  let mut xs := #[0]
  for gap in gaps do
    xs := xs.push (xs.back! + gap)
  let idAt := fun x => xs.idxOf x
  let cut := fun x => decide (idAt x < xs.size)
  let m := fun x => decide (0 < idAt x ∧ idAt x < gaps.length)
  let pins := fun x => match labels[idAt x - 1]? with
    | some 'M' => some true
    | some 'V' => some false
    | _ => none
  let mut row := s!"cuts {word} {signs}"
  for r in [1:xs.size] do
    let endAt := xs[r]!
    let start := Crease.Mixed.frontier m cut pins endAt
    let failed := Crease.Mixed.blocker m cut pins endAt
    let pair := match failed with
      | none => "-"
      | some (a,b) => s!"{idAt a},{idAt b}"
    row := row ++ s!" {idAt start}/{pair}"
  IO.println row

-- The independent reference scans every possible radius. Labels in
-- the input string start at mark 1. Gaps start at panel 0.
private def limitRow (word signs : String) : IO Unit := do
  let gaps := (word.toList.map (fun c => c.toNat - '0'.toNat)).toArray
  let labels := signs.toList.toArray
  let g := fun i => gaps[i]?.getD 0
  let s := fun i => labels[i-1]? == some 'M'
  let mut row := s!"limits {word} {signs}"
  for h in [1:gaps.size] do
    let radius := Crease.Ordinal.extent g s gaps.size h
    row := row ++ s!" {radius true},{radius false}"
  IO.println row

/- Enumerate in lexicographic order, with M < V < ?. One line per
   geometry includes its gap word, script (or X) and acceptance bits. -/
def main : IO Unit := do
  for n in [0:7] do
    let base := if n == 6 then 2 else 3
    for code in [0:base^(n+1)] do
      let mut row := ""
      let mut positions := #[0]
      for i in [0:n+1] do
        let width := 1 + code / base^(n-i) % base
        row := row.push (Char.ofNat (48 + width))
        for _ in [1:width] do
          positions := positions.push 0
        positions := positions.push (if i < n then i+1 else 0)
      let idx := fun j => positions[j]?.getD 0
      let m := fun j => idx j != 0
      let plan := Crease.Mixed.script m 0 (positions.size - 1)
      let text := match plan with
        | none => "X"
        | some steps => String.join (steps.map fun h => toString (idx h))
      row := row ++ " " ++ text ++ " "
      for word in [0:3^n] do
        let p := fun j => match word / 3^(n-idx j) % 3 with
          | 0 => some true
          | 1 => some false
          | _ => none
        let yes := Crease.Mixed.decision m p 0 (positions.size - 1)
        row := row.push (if yes then '1' else '0')
      IO.println row

  -- All 1-4 panel mixed inputs over 1,2,3 plus indirect sign conflicts.
  for n in [1:5] do
    for code in [0:3^n] do
      let widths := String.mk ((List.range n).map fun i =>
        Char.ofNat (49 + (code / 3^i) % 3))
      for label in [0:3^(n-1)] do
        let signs := String.mk ((List.range (n-1)).map fun i =>
          #['M','V','?'][label / 3^i % 3]!)
        cutRow widths signs
  for signs in ["M?M????", "M?V????", "???????", "??M???V"] do
    cutRow "31122113" signs

  -- All fixed labels on up to five ternary panels. Force sign conflicts
  -- across the optimized implementation's 32-bit word boundary as well.
  for n in [1:6] do
    for code in [0:3^n] do
      let widths := String.mk ((List.range n).map fun i =>
        Char.ofNat (49 + (code / 3^i) % 3))
      for label in [0:2^(n-1)] do
        let signs := String.mk ((List.range (n-1)).map fun i =>
          if label / 2^i % 2 == 0 then 'M' else 'V')
        limitRow widths signs
  for d in [0,31,32,33,35] do
    let signs := String.mk ((List.range 73).map fun i =>
      if i < 37 || i == 36+d then 'M' else 'V')
    limitRow (String.mk (List.replicate 74 '1')) signs
