module

public import Proofcraft.S05_Artifacts.MidA
public import Proofcraft.S05_Artifacts.MidB

/-!
# Section 5 (Leaf): Joins MidA and MidB
-/

namespace Proofcraft.S05

public theorem leaf_summary (n : Nat) :
    2 * sumUpTo n + 2 * triangleDiff n = (n + 1) * (n + 2) := by
  have h1 := sumUpTo_double n
  have h2 := triangleDiff_eq n
  calc
    2 * sumUpTo n + 2 * triangleDiff n
        = n * (n + 1) + 2 * (n + 1) := by rw [h1, h2]
    _ = (n + 2) * (n + 1) := (Nat.add_mul n 2 (n + 1)).symm
    _ = (n + 1) * (n + 2) := Nat.mul_comm (n + 2) (n + 1)

end Proofcraft.S05
