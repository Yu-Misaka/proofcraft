module

public import Mathlib.Algebra.Field.Rat

/-!
# Section 4: Valid Proofs of Wrong or Surprising Specifications

Kernel correctness proves that the formal term matches the written type.
It does NOT prove that the written type captures the mathematician's intended statement.
-/

namespace Proofcraft.S04

/--
Looks like Fermat's Last Theorem at a quick glance, and builds cleanly with zero axioms!
Trap: `a b c : Nat` are non-negative, so `a + b + c < 0` is impossible (vacuous hypothesis).
-/
public theorem flt_vacuous (a b c n : Nat) (_hn : n > 2) (hpos : a + b + c < 0) :
    a ^ n + b ^ n ≠ c ^ n := by
  omega

/-- Natural-number subtraction truncates at 0 (`1 - 2 = 0`), a classic formalization bug. -/
public theorem nat_sub_underflow_trap : (1 : Nat) - 2 = 0 := rfl

/-- Division by zero in `ℚ` (and `ℝ`) is totalized to `0` by convention. -/
public theorem rat_div_zero_trap (x : ℚ) : x / 0 = 0 :=
  div_zero x

end Proofcraft.S04
