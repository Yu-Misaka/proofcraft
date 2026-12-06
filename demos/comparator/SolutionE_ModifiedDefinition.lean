/-!
# Case E: Modified Definition

Syntactically identical `even_add` signature, but redefines `IsEven` to `True`,
making the theorem trivially provable while altering its mathematical meaning.
Expected verdict: REJECTED (`compare_statements` due to transitive definition mismatch).
-/

def IsEven (_n : Nat) : Prop := True

set_option linter.unusedVariables false in
theorem even_add (a b : Nat) (ha : IsEven a) (hb : IsEven b) : IsEven (a + b) :=
  trivial
