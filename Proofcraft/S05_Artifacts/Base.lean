module

/-!
# Section 5 (Base): Diamond Dependency Root & Lean Module System

Uses Lean's `module` system:
- `public def` / `public theorem` are part of the exported module interface (`.olean`).
- Theorem proof bodies and private helpers live in `.olean.private`, so changing a
  theorem's proof without changing its statement does not invalidate downstream `.olean` builds.
-/

namespace Proofcraft.S05

/-- Triangular sum `0 + 1 + ... + n` (compiled into C/native code). -/
@[expose] public def sumUpTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumUpTo n + (n + 1)

private theorem double_succ_helper (s n : Nat) (h : 2 * s = n * (n + 1)) :
    2 * (s + (n + 1)) = (n + 1) * (n + 2) := by
  calc
    2 * (s + (n + 1)) = 2 * s + 2 * (n + 1) := Nat.mul_add 2 s (n + 1)
    _ = n * (n + 1) + 2 * (n + 1) := by rw [h]
    _ = (n + 2) * (n + 1) := (Nat.add_mul n 2 (n + 1)).symm
    _ = (n + 1) * (n + 2) := Nat.mul_comm (n + 2) (n + 1)

/-- Proof erased from runtime code: exists only in the logical environment, not in C/native output. -/
public theorem sumUpTo_double : ∀ n : Nat, 2 * sumUpTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => double_succ_helper (sumUpTo n) n (sumUpTo_double n)

end Proofcraft.S05
