/-!
# Case A: Correct Solution

Matches `Challenge.IsEven` and `Challenge.even_add` using only standard axioms.
Expected verdict: ACCEPTED by `lake comparator` and `lake comparator --paranoid`.
-/

def IsEven (n : Nat) : Prop :=
  ∃ k, n = 2 * k

theorem even_add (a b : Nat) (ha : IsEven a) (hb : IsEven b) : IsEven (a + b) := by
  rcases ha with ⟨k, rfl⟩
  rcases hb with ⟨m, rfl⟩
  exact ⟨k + m, by omega⟩
