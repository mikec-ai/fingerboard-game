import Index

-- Cross-language fixture. Exhaust every 2–7 panel word over gaps 1,2,3.
-- Compute the raw radius directly here, not with the mirrored shortcut.
def main : IO Unit := do
  for n in [2:8] do
    for code in [0:3^n] do
      let gap := fun i => 1 + (code / 3^i) % 3
      let values := Crease.Gap.table gap n
      for h in [1:n] do
        let r := ((List.range (min h (n-h))).takeWhile
          (fun d => gap (h-1-d) == gap (h+d))).length
        if (values[h]?.getD 0) != r then
          throw (IO.userError s!"radius mismatch {n} {code} {h}")
        let mut mask := 0
        for k in [1:n] do
          if k ≤ h && Crease.Gap.query gap h k (n-h) r true then
            mask := mask + 2^(2*k)
          if k ≤ n-h && Crease.Gap.query gap h k h r false then
            mask := mask + 2^(2*k+1)
        IO.println s!"{r},{mask}"
