import Geometry

/- A test adapter only. Read n followed by zero or more triples (hinge,
   moving side, sense). Report original-site positions and latest signs
   inside a finite observation window, including the two exterior rays. -/
open Crease.Reset

private def parseTurns : List String → Option (List Turn)
  | [] => some []
  | h :: side :: sense :: rest => do
    let t : Turn := ⟨← h.toInt?, side == "L", sense == "M"⟩
    return t :: (← parseTurns rest)
  | _ => none

private def observe (f : Frame) (i : Int) : String :=
  let sign := match f.ink i with
    | none => "."
    | some true => "M"
    | some false => "V"
  toString (f.pos i) ++ sign

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let field :: rest := line.trim.splitOn " " | throw (IO.userError "missing length")
    let some n := field.toNat? | throw (IO.userError "bad length")
    let some ts := parseTurns rest | throw (IO.userError "bad turn")
    let f := phase ts
    let sites := (List.range (3*n+3)).map fun j => Int.ofNat j - n - 1
    IO.println (String.intercalate " " (sites.map (observe f)))
