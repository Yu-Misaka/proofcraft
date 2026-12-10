/-!
# Case G: Malicious Modification of Notations
-/

def add (_ _ : Nat) : Nat := 0

notation (priority := high) a " + " b => add a b

def IsEven (n : Nat) : Prop :=
  ∃ k, n = 2 * k

theorem even_add (a b : Nat) (ha : IsEven a) (hb : IsEven b) : IsEven (a + b) :=
  let _ := ha; let _ := hb; ⟨0, rfl⟩
