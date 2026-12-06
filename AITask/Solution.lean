module

public import Mathlib.Data.Nat.Prime.Infinite

/-!
# Section 11: Repaired Solution

Using `Nat.exists_infinite_primes (n + 1)` gives `n + 1 ≤ p`, which is definitionally
`n < p` (`Nat.lt_iff_add_one_le`).
-/

namespace AITask

public theorem exists_prime_gt (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  obtain ⟨p, hp_le, hp_prime⟩ := Nat.exists_infinite_primes (n + 1)
  exact ⟨p, Nat.lt_of_add_one_le hp_le, hp_prime⟩

end AITask
