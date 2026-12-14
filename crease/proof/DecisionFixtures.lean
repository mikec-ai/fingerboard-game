import Decision
import Schedule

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
