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

/-- Proof erased from runtime code: exists only in the logical environment, not in C/native output. -/
public theorem sumUpTo_double : ∀ n : Nat, 2 * sumUpTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => by
    change 2 * (sumUpTo n + (n + 1)) = _
    rw [Nat.mul_add, sumUpTo_double, Nat.add_assoc, Nat.mul_add (n + 1), Nat.mul_comm, Nat.mul_comm 2]

public theorem cacheDemo (n : Nat) : n + 0 = n :=
  Nat.add_zero n

end Proofcraft.S05
