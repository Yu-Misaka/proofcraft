def main (args : List String) : IO Unit := do
  IO.println s!"Arguments: {args}"

#eval 1 + 1

example (A B : Prop) : (A ∧ B) → (B ∧ A) :=
  fun h ↦ ⟨h.2, h.1⟩
