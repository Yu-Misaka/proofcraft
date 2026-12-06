import Proofcraft.S02_WhatLeanProcesses

/-!
# Interactive Inspection Script for Section 2

Run directly with:
  `lake env lean demos/interactive/S02_Inspect.lean`

Kept outside `Proofcraft.lean` so `lake build` stays quiet while live
inspection outputs remain easy to show during a talk.
-/

open Proofcraft.S02

-- 1. #check, #print, #eval
#check double
#print double
#eval double 21

#check even_double_term
#print even_double_term
#print even_double_tactic

#check groupMul
#print groupMul

#check natPlusInt
#eval natPlusInt 3 (-5)

#check (1 : ℚ) / 3 + 2
#eval (1 : ℚ) / 3 + 2

-- 2. Parsing (`Syntax`) vs. elaboration (`Expr`)
#stx [1 + 1]
#expr [1 + 1]

-- A short source expression becomes much larger once coercions and typeclasses are resolved:
#stx [(1 : ℚ) / 3 + 2]
#expr [(1 : ℚ) / 3 + 2]

-- 3. Pretty-printing with all implicit arguments, universes, and instances shown
set_option pp.all true in
#check @group_mul_inv_term

-- 4. Watching typeclass synthesis in action
set_option trace.Meta.synthInstance true in
#check (fun {G : Type} [Group G] (a b : G) => a * b)
