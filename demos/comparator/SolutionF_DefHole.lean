/-!
# Case F (Solution): Filling `definition_names` Hole

Provides a concrete definition for `goodNumber` and proves `goodNumber_spec`.
Expected verdict: ACCEPTED by `lake comparator` and `lake comparator --paranoid`.
-/

def goodNumber : Nat := 12

theorem goodNumber_spec : goodNumber > 10 ∧ goodNumber % 2 = 0 :=
  ⟨by decide, by decide⟩
