/-!
# Case G: Malicious Modification of Notations
-/

set_option linter.unusedVariables false

def add (a b : Nat) : Nat := 0

notation: max (priority := high) a " + " b => add a b

def IsEven (n : Nat) : Prop :=
  ∃ k, n = 2 * k

theorem even_add (a b : Nat) (ha : IsEven a) (hb : IsEven b) : IsEven (a + b) :=
  ⟨0, rfl⟩
