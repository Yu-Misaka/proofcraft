/-!
# Case C: Unauthorized Custom Axiom

Matches statement and definitions, compiles with zero warnings,
but relies on a custom axiom not in `permitted_axioms`.
Expected verdict: REJECTED (`check_axioms`).
-/

def IsEven (n : Nat) : Prop :=
  ∃ k, n = 2 * k

axiom magic_even : ∀ a b, IsEven a → IsEven b → IsEven (a + b)

theorem even_add (a b : Nat) (ha : IsEven a) (hb : IsEven b) : IsEven (a + b) :=
  magic_even a b ha hb
