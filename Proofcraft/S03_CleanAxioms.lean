module

/-!
# Section 3 (Valid Side): Axiom Hygiene

Lean separates foundational axioms from unproved placeholders and ad-hoc axioms:
- `propext`: propositional extensionality (`(P ↔ Q) → P = Q`).
- `Classical.choice`: non-constructive choice (implies excluded middle `Classical.em`).
- `Quot.sound`: soundness of quotient types (also enables function extensionality `funext`).

All three are standard foundational axioms of Lean's mathematical library.
By contrast, `sorryAx` marks an unproved obligation, custom `axiom` declarations extend
the theory unverified, and `Lean.ofReduceBool` / `Lean.trustCompiler` (`native_decide`)
shift trust from the Lean kernel to Lean's compiler and runtime.
-/

public section

namespace Proofcraft.S03

/-- Proved purely constructively (no axioms at all, not even `propext` or `Classical.choice`). -/
theorem add_comm_constructive : ∀ a b : Nat, a + b = b + a
  | 0, b => (Nat.zero_add b).trans (Nat.add_zero b).symm
  | a + 1, b => by
      have ih := add_comm_constructive a b
      rw [Nat.succ_add, ih, Nat.add_succ]

/-- Classical law of excluded middle (depends on `propext`, `Classical.choice`, `Quot.sound` via `Classical.em`). -/
theorem em_classical (P : Prop) : P ∨ ¬ P :=
  Classical.em P

/-- Function extensionality (depends on `propext` and `Quot.sound`). -/
theorem funext_classical : (fun n : Nat => n + 0) = (fun n : Nat => n) :=
  funext Nat.add_zero

end Proofcraft.S03
