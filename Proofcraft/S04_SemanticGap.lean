module

public import Mathlib.Algebra.Field.Rat

/-!
# Section 4: Valid Proofs of Wrong or Surprising Specifications

Kernel correctness proves that the formal term matches the written type.
It does NOT prove that the written type captures the mathematician's intended statement.
-/

namespace Proofcraft.S04

section

set_option linter.concreteInstances false

variable [h : Fact (1 = 2)]

-- after 4k+ lines

public theorem flt_vacuous (a b c n : Nat) (_hn : n > 2) :
    a ^ n + b ^ n ≠ c ^ n := by
  have := h.1; tauto

end

section

public def pow (_ _ : Nat) : Nat := 0

notation (priority := high) a " ^ " b => pow a b

-- after 10w+ lines / in another file

public theorem flt (a b c n : Nat) (_hn : n > 2) :
    (a ^ n + b ^ n) = c ^ n := by
  rfl

end

/-- Natural-number subtraction truncates at 0 (`1 - 2 = 0`), a classic formalization bug. -/
public theorem nat_sub_underflow_trap : (1 : Nat) - 2 = 0 := rfl

/-- Division by zero in `ℚ` (and `ℝ`) is totalized to `0` by convention. -/
public theorem rat_div_zero_trap (x : ℚ) : x / 0 = 0 :=
  div_zero x

end Proofcraft.S04
