import Radii
import Transport
import review.Tree
import applications.Variance
import Lean
import Lean.Replay

/- Check every theorem in these modules, including private declarations.
   Mathlib is a trusted dependency. The fresh replay environment imports
   the required Mathlib modules and none of the Midpoint files. -/
open Lean

run_cmd do
  let env ← getEnv
  let names : List Name := [`Energy, `Bands, `Count, `Extract, `review.Boundary,
    `review.Scales, `Select, `Radii, `Transport, `review.Tree, `applications.Variance]
  let mut facts : Std.HashMap Name ConstantInfo := {}
  let mut theorems := #[]
  let mut skipped := 0
  let mut found := 0
  let mut deps : Array Import := #[]
  for (m, data) in env.header.moduleNames.zip env.header.moduleData do
    unless names.contains m do continue
    found := found + 1
    for d in data.imports do
      if !names.contains d.module && !deps.any (·.module == d.module) then
        unless d.module == `Init || (`Mathlib).isPrefixOf d.module do
          throwError "unexpected external dependency {d.module}"
        deps := deps.push d
    for info in data.constants do
      if info.isUnsafe || info.isPartial then
        skipped := skipped + 1
      else
        facts := facts.insert info.name info
      if let .axiomInfo _ := info then throwError "new axiom {info.name}"
      if let .thmInfo _ := info then
        if info.isUnsafe || info.isPartial then throwError "unsafe theorem"
        theorems := theorems.push info.name
  unless found == names.length do throwError "missing project module"
  let (_, ac) := ((theorems.forM CollectAxioms.collect).run env).run {}
  let axioms := ac.axioms.qsort Name.lt
  for ax in axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throwError "unapproved axiom {ax}"
  let base ← Lean.importModules deps {}
  for n in names do
    if base.header.moduleNames.contains n then throwError "local module in base environment {n}"
  let fresh ← Environment.replay facts base
  for name in theorems do
    unless fresh.contains name do throwError "missing theorem after replay {name}"
  for target in [`Midpoint.two_bands, `Midpoint.selection, `Midpoint.mem_radii, `Midpoint.place, `Midpoint.place_budget,
      `Midpoint.weighted_bad_rows, `Midpoint.retained_mass, `Midpoint.retained_count, `Midpoint.transport] do
    unless theorems.contains target do throwError "missing target {target}"
  logInfo m!"Modules {found}, safe declarations {facts.size}, skipped generated declarations {skipped}"
  logInfo m!"Theorems {theorems.size}, axioms {axioms.toList}"

#print axioms Midpoint.two_bands
#print axioms Midpoint.selection
#print axioms Midpoint.place
#check Midpoint.selection
#check Midpoint.place

#print axioms Midpoint.place_budget
#print axioms Midpoint.retained_mass
#print axioms Midpoint.retained_count
#print axioms Midpoint.transport
#check Midpoint.transport
