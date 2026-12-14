import SlackMixed

-- One bit per budget, starting at zero. Every width and sign word is
-- printed, so the checker can reconstruct and verify the order itself.
private def row (word signs : String) (last : Nat) : IO Unit := do
  let gaps := (word.toList.map (fun c => c.toNat - '0'.toNat)).toArray
  let pins := signs.toList.toArray
  let allow := fun i b => match pins[i-1]? with
    | some 'M' => b
    | some 'V' => !b
    | _ => true
  let mut answers := ""
  for k in [0:last+1] do
    let ok := Crease.Slack.mixed (fun i => gaps[i]?.getD 0) 0 gaps.size allow k
    answers := answers.push (if ok then '1' else '0')
  IO.println s!"{word} {signs} {answers}"

def main : IO Unit := do
  -- Exhaust ternary widths and all three pin choices on 1–5 panels.
  -- Extend the unit family to nine panels without repeating small cases.
  for n in [1:10] do
    let count := if n ≤ 5 then 3^n else 1
    for index in [0:count] do
      let word := String.mk ((List.range n).map fun i =>
        Char.ofNat (49 + (index / 3^i) % 3))
      for code in [0:3^(n-1)] do
        let signs := String.mk ((List.range (n-1)).map fun i =>
          #['M','V','?'][code / 3^i % 3]!)
        row word signs n
  -- Tight prefixes, zero slack and both terminal width comparisons.
  for n in [15,16] do
    for gap in ['1','2'] do
      let word := String.mk (gap :: List.replicate (n-1) '1')
      for pins in ['?','M'] do
        row word (String.mk (List.replicate (n-1) pins)) 5
