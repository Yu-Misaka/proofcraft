import Proofcraft.S03_CleanAxioms

/-!
# Section 3 (Unsafe / Incomplete Demos): Axioms vs. `sorry` vs. `native_decide`

Isolated in `UnsafeDemos` (not part of `defaultTargets` in `lakefile.toml`).
Run interactively with:
  `lake env lean UnsafeDemos/S03_IncompleteAndAxioms.lean`
-/

namespace UnsafeDemos.S03

#print sorryAx

/-- Direct `sorry`: emits a warning and inserts `sorryAx`. -/
theorem direct_sorry : 1 = 2 := by
  sorry

/-- Indirect `sorry`: no `sorry` appears in this body, yet it transitively depends on `sorryAx`. -/
theorem indirect_sorry : 0 = 1 := by
  have h := direct_sorry
  omega

set_option warn.sorry false in
/-- Suppressing the `sorry` warning hides the IDE/CLI warning, NOT the kernel axiom dependency. -/
theorem silent_sorry : 1 = 2 :=
  sorry

/--
error: Not a definitional equality: the left-hand side
  1
is not definitionally equal to the right-hand side
  2
---
error: Type mismatch
  rfl
has type
  ?m.8 = ?m.8
but is expected to have type
  1 = 2
-/
#guard_msgs in
theorem guard_broken : 1 = 2 := rfl

/-- An arbitrary custom axiom compiles with zero warnings, silently making the logic inconsistent. -/
axiom custom_magic : 1 = 2

theorem from_custom_axiom : 0 = 1 := by
  have h := custom_magic
  omega

/-- `native_decide` compiles the decision procedure and trusts the native runtime (`Lean.ofReduceBool`). -/
theorem via_native_decide : 2 + 2 = 4 := by
  native_decide

#print axioms direct_sorry
#print axioms indirect_sorry
#print axioms silent_sorry
#print axioms from_custom_axiom
#print axioms via_native_decide

theorem broken_claim : 1 = 2 := rfl

end UnsafeDemos.S03
