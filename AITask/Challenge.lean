module

public import Mathlib.Data.Nat.Prime.Infinite

/-!
# Section 11: AI-Assisted Formalization Task (Challenge)

Goal for a coding agent:
1. Read this theorem statement.
2. Search Mathlib for a theorem about infinitely many primes.
3. Replace `sorry` with a complete proof.
4. Observe Lean diagnostics if the first attempt fails and iterate.
5. Independently verify the final proof (`lake build AITask.Solution`, `#print axioms`,
   and `lake env leanchecker AITask.Solution`).
-/

namespace AITask

public theorem exists_prime_gt (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  sorry

end AITask
