module

/-!
# Section 5 (Base): Diamond Dependency Root & Lean Module System

Uses Lean's `module` system:
- `public def` / `public theorem` are part of the exported module interface (`.olean`).
- Theorem proof bodies and private helpers live in `.olean.private`, so changing a
  theorem's proof without changing its statement does not invalidate downstream `.olean` builds.
-/

namespace Proofcraft.S05

-- Triangular sum `0 + 1 + ... + n` (compiled into C/native code)
@[expose] public def sumUpTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumUpTo n + (n + 1)

-- Proof erased from runtime code: exists only in the logical environment, not in C/native output
-- See .lake/build/ir/Proofcraft/S05_Artifacts/Base.c
public theorem sumUpTo_double : ∀ n : Nat, 2 * sumUpTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => by
    change 2 * (sumUpTo n + (n + 1)) = _
    rw [Nat.mul_add, sumUpTo_double, Nat.add_assoc, Nat.mul_add (n + 1), Nat.mul_comm, Nat.mul_comm 2]

-- Modify the comment/change proof body (to `by rfl`) will not cause cache update
-- lake -v --no-ansi build Proofcraft/S05_Artifacts/Leaf.lean --log-level=warning
public theorem cacheDemo (n : Nat) : n + 0 = n :=
  Nat.add_zero n

/-
In short, Lean's cache system works by checking hash:
- To determine whether the module itself need rebuild, Lean check its hash (.lean file)
- To determine whether the downstream module need rebuild, Lean check the hash of upstream output (.olean file)
-/

end Proofcraft.S05
