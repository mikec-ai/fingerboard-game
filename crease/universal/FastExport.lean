import FastPeriodic

/-!
Thin line-oriented interface for an independent replay of the actual Lean
constructor. Each input line contains a nonnegative size and an M/V motif.
Output lists signed world hinges, separating turns by spaces and phases by
a vertical bar. A rejected motif produces a single dash.
-/
open Crease.Reset Crease.Universal.Fast

private def encode (t : Turn) :=
  (if t.moveLeft then "L" else "R") ++ (if t.sense then "M" else "V") ++ toString t.h

private def run (n : Nat) (letters : String) : IO Unit := do
  let w := letters.toList.map (fun ch => ch == 'M')
  if !accepts w then
    IO.println "-"
  else
    let p := compile w n
    let body := String.intercalate "|" (p.map (fun phase => String.intercalate " " (phase.map encode)))
    IO.println (toString (cost p) ++ ":" ++ body)

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    match line.trim.splitOn " " with
    | [len, w] =>
      if let some n := len.toNat? then
        if !w.isEmpty && w.toList.all (fun ch => ch == 'M' || ch == 'V') then
          run n w
          continue
      throw (IO.userError "invalid request")
    | _ => throw (IO.userError "expected size and motif")
