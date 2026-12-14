import FibCarrier

/-! Export the actual two Lean phases with the full signed material word.
    Use tight guards on both sides of the longer phase. -/
open Crease.Reset Crease.Strict.Fib

private def encode (t : Turn) :=
  (if t.moveLeft then "L" else "R") ++ (if t.sense then "M" else "V") ++ toString t.h

private def simulate (i m : Nat) (half w : Bool) : IO Unit := do
  let d := F (i-8)
  let H := 1 + distance i m + d
  let n := (2*H-1).toNat
  let ds := if half then halfGaps i m else fullGaps i m
  let ts := stage (fun _ => true) H ds d w
  let frame := phase ts
  let word := String.mk ((sites n).map fun x => match frame.ink x with
    | some true => 'M'
    | some false => 'V'
    | none => '?')
  IO.println s!"{i} {m} {n} {word} {String.intercalate " " (ts.map encode)}"

def main : IO Unit := do
  for i in [10:14] do
    for m in [0:3] do
      for half in [true, false] do
        for w in [true, false] do
          simulate i m half w
