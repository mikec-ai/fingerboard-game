import Lane
import Lean

/-! Run the same selector that appears in Lane.selection. Keep chronological
order for the first-hit check. Empty winners mean that no prefix is used. -/
open Lean Crease.Credits.Lane

def runCase (input : Json) : Except String Json := do
  let #[n, ss, rr, widths, t, big, small] ← input.getArr?
    | throw "expected a lane, two color sets, widths, taper and two thresholds"
  let N : Nat ← fromJson? n
  let S : List Nat ← fromJson? ss
  let R : List Nat ← fromJson? rr
  let ws : List Nat ← fromJson? widths
  let t : Nat ← fromJson? t
  let J : Nat ← fromJson? big
  let j : Nat ← fromJson? small
  let f := fun c => if S.contains c then some true else if R.contains c then some false else none
  let out := select f N J j t ws
  let rs := if out.2.isEmpty then [] else out.1.map Prod.snd
  return Json.arr #[toJson (eligible f N J ws), toJson rs, toJson out.2]

def main (args : List String) : IO Unit := do
  let [path] := args | throw (IO.userError "expected one input path")
  for line in (← IO.FS.readFile path).splitOn "\n" do
    if line.trim.isEmpty then continue
    let input ← IO.ofExcept (Json.parse line)
    let result ← IO.ofExcept (runCase input)
    IO.println result.compress
