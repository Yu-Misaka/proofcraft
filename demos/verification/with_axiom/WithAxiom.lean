/-!
# Section 7 (Case 3): Non-Permitted Custom Axiom

`lake build` succeeds with ZERO warnings, while `lake check` rejects it because
`derived` relies on the custom axiom `VerificationWithAxiom.cheating`.
-/

namespace VerificationWithAxiom

axiom cheating : 1 = 2

theorem derived : 0 = 1 := by
  have h := cheating
  omega

end VerificationWithAxiom
