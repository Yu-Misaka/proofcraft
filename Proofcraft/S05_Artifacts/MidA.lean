module

public import Proofcraft.S05_Artifacts.Base

/-!
# Section 5 (MidA): Left Branch of the Diamond
-/

namespace Proofcraft.S05

public theorem sumUpTo_even_double (n : Nat) : (2 * sumUpTo n) % 2 = 0 := by
  omega

public theorem sumUpTo_step (n : Nat) : sumUpTo (n + 1) = sumUpTo n + n + 1 := by
  simp [sumUpTo]
  omega

end Proofcraft.S05
