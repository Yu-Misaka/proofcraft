/-!
# Section 8: Trusted Challenge Specification

Defines `IsEven` and states `even_add` with `sorry`.
Solutions must prove `even_add` independently without importing `Challenge`.
-/

def IsEven (n : Nat) : Prop :=
  ∃ k, n = 2 * k

theorem even_add (a b : Nat) (ha : IsEven a) (hb : IsEven b) : IsEven (a + b) :=
  sorry
