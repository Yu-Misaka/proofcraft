module

/-!
# Section 6: Performance and Scalability

Small, deterministic examples illustrating why simple mathematics can vary by
orders of magnitude in checking time and proof-term size:
1. Kernel reduction (`rfl` unfolding a recursive computation) vs. a structural lemma.
2. Automation/search (`simp`) vs. an explicit direct proof term.

See `demos/benchmarks/S06_Profile.lean` to inspect profiler timings.
-/

public section

namespace Proofcraft.S06

/-- Peano-style unary natural numbers, forcing the kernel to reduce step by step. -/
inductive UNat : Type where
  | zero : UNat
  | succ : UNat → UNat
  deriving DecidableEq

@[expose] def uadd : UNat → UNat → UNat
  | a, .zero => a
  | a, .succ b => .succ (uadd a b)

@[expose] def udouble : UNat → UNat
  | .zero => .zero
  | .succ n => .succ (.succ (udouble n))

@[expose] def ofNat : Nat → UNat
  | 0 => .zero
  | n + 1 => .succ (ofNat n)

theorem uadd_zero_left : ∀ n : UNat, uadd .zero n = n
  | .zero => rfl
  | .succ n => congrArg UNat.succ (uadd_zero_left n)

theorem uadd_succ_left (a b : UNat) : uadd (.succ a) b = .succ (uadd a b) := by
  induction b with
  | zero => rfl
  | succ b ih => exact congrArg UNat.succ ih

/-- Structural lemma independent of the size of `n`. -/
theorem uadd_self_eq_udouble : ∀ n : UNat, uadd n n = udouble n
  | .zero => rfl
  | .succ n => by
      rw [uadd_succ_left]
      exact congrArg UNat.succ (congrArg UNat.succ (uadd_self_eq_udouble n))

/--
Experiment 1A (Kernel reduction): `rfl` reduces both `uadd (ofNat 60) (ofNat 60)`
and `udouble (ofNat 60)` in the kernel. Scales linearly in `n` and hits recursion limits quickly.
-/
theorem exp1_by_rfl : uadd (ofNat 60) (ofNat 60) = udouble (ofNat 60) := rfl

/--
Experiment 1B (Structural proof): applies `uadd_self_eq_udouble` directly without
evaluating `uadd` on the unary representation.
-/
theorem exp1_by_lemma : uadd (ofNat 60) (ofNat 60) = udouble (ofNat 60) :=
  uadd_self_eq_udouble (ofNat 60)

/-- Universal statement: works for ALL `n : UNat` in constant proof size! -/
theorem exp1_forall (n : UNat) : uadd n n = udouble n :=
  uadd_self_eq_udouble n

/--
Experiment 2A (Search-driven proof): `simp` explores rewrite rules over a chain of equalities.
-/
theorem exp2_by_simp (a b c d e f : Nat)
    (h1 : a = b) (h2 : b = c) (h3 : c = d) (h4 : d = e) (h5 : e = f) :
    a + (b + (c + 0)) = f + (f + (f + 0)) := by
  simp [h1, h2, h3, h4, h5]

/--
Experiment 2B (Explicit proof term): Direct congruence without tactic search.
-/
theorem exp2_by_term (a b c d e f : Nat)
    (h1 : a = b) (h2 : b = c) (h3 : c = d) (h4 : d = e) (h5 : e = f) :
    a + (b + (c + 0)) = f + (f + (f + 0)) :=
  have hcf : c = f := h3.trans (h4.trans h5)
  have hbf : b = f := h2.trans hcf
  have haf : a = f := h1.trans hbf
  congrArg (fun x => x + (b + (c + 0))) haf |>.trans <|
    congrArg (fun x => f + (x + (c + 0))) hbf |>.trans <|
      congrArg (fun x => f + (f + (x + 0))) hcf

end Proofcraft.S06
