/-!
# Case B: Incomplete Solution (Indirect `sorry`)

Matches statement and definitions, but `even_add` depends on an incomplete helper.
Expected verdict: REJECTED (`check_axioms`).
-/

def IsEven (n : Nat) : Prop :=
  ∃ k, n = 2 * k

private theorem helper_hole : ∀ a b, IsEven a → IsEven b → IsEven (a + b) := by
  sorry

theorem even_add (a b : Nat) (ha : IsEven a) (hb : IsEven b) : IsEven (a + b) :=
  helper_hole a b ha hb
