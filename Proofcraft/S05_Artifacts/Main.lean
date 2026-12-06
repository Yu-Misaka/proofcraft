import Proofcraft.S05_Artifacts.Leaf

/-!
# Section 5 (Main): Native Executable & Proof Erasure

Imports `Leaf` and executes `sumUpTo` and `triangleDiff` natively.
Proofs such as `sumUpTo_double` and `leaf_summary` are erased before C code generation.
-/

open Proofcraft.S05

def main : IO Unit := do
  IO.println s!"sumUpTo 100 = {sumUpTo 100}, triangleDiff 100 = {triangleDiff 100}"
