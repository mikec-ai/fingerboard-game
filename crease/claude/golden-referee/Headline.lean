import FibCarrier
import StrictGrowth
/-! Referee: statements and axiom dependencies of the headline Lean theorems. -/
open Crease.Reset Crease.Transfer Crease.Strict.Fib
#check @Crease.Strict.Fib.carrier
#print axioms Crease.Strict.Fib.carrier
#check @Crease.Strict.Fib.output
#print axioms Crease.Strict.Fib.output
#check @Crease.Strict.Fib.carrier_net
#print axioms Crease.Strict.Fib.carrier_net
#check @Crease.Strict.Fib.no_contact
#print axioms Crease.Strict.Fib.no_contact
#check @Crease.Strict.Fib.exterior
#print axioms Crease.Strict.Fib.exterior
#check @Crease.Strict.Fib.terminal_signs
#print axioms Crease.Strict.Fib.terminal_signs
#check @Crease.Strict.strict_growth
#print axioms Crease.Strict.strict_growth
#print Crease.Strict.Fib.Output
#print Crease.Strict.Fib.fresh
#print Crease.Strict.Fib.wrote
#print Crease.Transfer.Clear
#print Crease.Reset.Allowed
#print Crease.Reset.turn
#print Crease.Reset.crosses
#print Crease.Reset.bend
