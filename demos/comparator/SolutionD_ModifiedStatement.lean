/-!
# Case D: Modified Statement

Valid Lean development using zero extra axioms, but strengthens the hypotheses
by requiring `a = 0` (making the theorem weaker than the challenge).
Expected verdict: REJECTED (`compare_statements`).
-/

def IsEven (n : Nat) : Prop :=
  ∃ k, n = 2 * k

theorem even_add (a b : Nat) (_hzero : a = 0) (_ha : IsEven a) (hb : IsEven b) :
    IsEven (a + b) := by
  subst _hzero
  simpa using hb
