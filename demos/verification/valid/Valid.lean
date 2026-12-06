/-!
# Section 7 (Case 1): Valid Development

Passes `lake build`, `lake check`, and `lake check --paranoid`.
-/

namespace VerificationValid

theorem add_zero_right : ∀ n : Nat, n + 0 = n
  | 0 => rfl
  | n + 1 => congrArg Nat.succ (add_zero_right n)

theorem classical_em_demo (P : Prop) : P ∨ ¬ P :=
  Classical.em P

end VerificationValid
