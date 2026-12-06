/-!
# Section 7 (Case 4): Valid Proof of an Incorrectly Specified Theorem

`lake build`, `lake check`, and `lake check --paranoid` ALL accept this file:
there is no `sorry` and no custom axiom, only a vacuous hypothesis (`a + b + c < 0`
on `Nat`). Proving conformance to an intended specification requires `lake comparator`
against a trusted Challenge module.
-/

namespace VerificationWrongSpec

theorem flt_wrong (a b c n : Nat) (_hn : n > 2) (hpos : a + b + c < 0) :
    a ^ n + b ^ n ≠ c ^ n := by
  omega

end VerificationWrongSpec
