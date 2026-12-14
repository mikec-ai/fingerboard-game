import Alphabet
import Seeds
import Cut
import Rare
import Lean
import Lean.Replay

open Lean

/-! Repeat kernel checking against fresh imports with no local modules.
Trace dependencies for all safe constants, including private helpers. -/
run_cmd do
  let env ← getEnv
  let modules := ["PairCode", "Recognize", "Parameters", "Alphabet", "Delay",
    "Count", "Seeds", "Cut", "Overlap", "Rare"]
  let mut imports : Array Import := #[]
  let mut localDecls : Std.HashMap Name ConstantInfo := {}
  let mut found := 0
  let mut thms := 0
  let mut excluded := 0
  for (name, data) in env.header.moduleNames.zip env.header.moduleData do
    unless modules.contains name.toString do continue
    found := found + 1
    for imp in data.imports do
      unless modules.contains imp.module.toString || imports.any (fun j => j.module == imp.module) do
        imports := imports.push imp
    for info in data.constants do
      if let .axiomInfo _ := info then throwError "new axiom {info.name}"
      if info.isPartial || info.isUnsafe then
        if let .thmInfo _ := info then throwError "unsafe theorem {info.name}"
        excluded := excluded+1
        continue
      if let .thmInfo _ := info then thms := thms+1
      localDecls := localDecls.insert info.name info
  unless found == modules.length do throwError "module coverage"
  let names := localDecls.keys
  let (_, deps) := ((names.forM CollectAxioms.collect).run env).run {}
  let allowed := [`propext,`Quot.sound,`Classical.choice]
  for n in deps.axioms do
    unless allowed.contains n do throwError "unapproved dependency {n}"
  let clean ← Lean.importModules imports {}
  for n in names do
    if clean.contains n then throwError "pre-existing declaration {n}"
  let replayed ← Environment.replay localDecls clean
  for n in names do
    unless replayed.contains n do throwError "missing {n}"
  for n in [`Spectral.alphabet,`Spectral.Plan.align,`Spectral.Plan.unique,
      `Spectral.Plan.encode_all,`Spectral.Plan.four,`Spectral.Cut.collision,
      `Spectral.Overlap.translated_hits,`Spectral.Overlap.packing,`Spectral.Overlap.rare,
      `Spectral.Overlap.single_answer,`Spectral.Overlap.countable_shifts] do
    unless localDecls.contains n do throwError "missing principal result {n}"
  logInfo m!"Kernel replay passed for {found} modules, {localDecls.size} safe declarations ({thms} theorem entries). Excluded {excluded} code-generation entries."
  logInfo m!"Axioms {deps.axioms.qsort Name.lt |>.toList}"
