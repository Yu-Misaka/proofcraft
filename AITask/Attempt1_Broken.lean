import Mathlib.Data.Nat.Prime.Infinite

/-!
# Section 11: Attempt 1 (Broken LLM Draft)

Illustrates two common AI-agent mistakes when generating Lean without checking diagnostics:
1. Off-by-one mismatch between `n ≤ p` (from `Nat.exists_infinite_primes n`) and `n < p`.
2. Hallucinated helper lemma name `Nat.Prime.gt_of_le` (or wrong shape).

Run `lake env lean AITask/Attempt1_Broken.lean` to inspect the exact Lean error feedback.
-/

namespace AITask

theorem exists_prime_gt (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  obtain ⟨p, hp_le, hp_prime⟩ := Nat.exists_infinite_primes n
  exact ⟨p, Nat.lt_of_le_of_ne hp_le (Nat.Prime.ne_zero hp_prime), hp_prime⟩

end AITask
