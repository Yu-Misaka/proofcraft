module

public import Proofcraft.S05_Artifacts.Base

/-!
# Section 5 (MidB): Right Branch of the Diamond
-/

namespace Proofcraft.S05

@[expose] public def triangleDiff (n : Nat) : Nat :=
  sumUpTo (n + 1) - sumUpTo n

public theorem triangleDiff_eq (n : Nat) : triangleDiff n = n + 1 := by
  simp [triangleDiff, sumUpTo]

end Proofcraft.S05
