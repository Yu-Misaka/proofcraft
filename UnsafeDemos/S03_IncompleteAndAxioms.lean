import Proofcraft.S03_CleanAxioms

/-!
# Section 3 (Unsafe / Incomplete Demos): Axioms vs. `sorry` vs. `native_decide`

Isolated in `UnsafeDemos` (not part of `defaultTargets` in `lakefile.toml`).
Run interactively with:
  `lake env lean UnsafeDemos/S03_IncompleteAndAxioms.lean`
-/

namespace UnsafeDemos.S03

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

/-- An arbitrary custom axiom compiles with zero warnings, silently making the logic inconsistent. -/
axiom custom_magic : 1 = 2

theorem from_custom_axiom : 0 = 1 := by
  have h := custom_magic
  omega

/-- `native_decide` compiles the decision procedure and trusts the native runtime (`Lean.ofReduceBool`). -/
theorem via_native_decide : 2 + 2 = 4 := by
  native_decide

-- Inspect transitive axiom dependencies:
#print axioms Proofcraft.S03.add_comm_constructive
#print axioms Proofcraft.S03.funext_classical
#print axioms Proofcraft.S03.em_classical
#print axioms direct_sorry
#print axioms indirect_sorry
#print axioms silent_sorry
#print axioms from_custom_axiom
#print axioms via_native_decide

end UnsafeDemos.S03
