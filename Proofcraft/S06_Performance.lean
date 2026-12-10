module

public import Mathlib.Analysis.SpecialFunctions.Exp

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

set_option profiler true
set_option profiler.threshold 1

-- Experiment 1A (Kernel reduction): `rfl` reduces both `uadd (ofNat 700) (ofNat 700)`
-- and `udouble (ofNat 700)` in the kernel. Scales linearly in `n` and hits recursion limits quickly.
set_option maxRecDepth 8192 in
theorem exp1_by_rfl : uadd (ofNat 700) (ofNat 700) = udouble (ofNat 700) := rfl

-- Experiment 1B (Structural proof): applies `uadd_self_eq_udouble` directly without
-- evaluating `uadd` on the unary representation.
set_option profiler.threshold 0 in
theorem exp1_by_lemma : uadd (ofNat 700) (ofNat 700) = udouble (ofNat 700) :=
  uadd_self_eq_udouble (ofNat 700)

-- Experiment 2A: Recursive simplification
-- ↓ heartbeat: small memory allocations
#count_heartbeats in
theorem exp2_by_simp (f : ℕ → ℝ) (x : ℝ) :
    Real.exp ((∑ i ∈ Finset.range 128, f i) + x) =
      Real.exp (∑ i ∈ Finset.range 128, f i) * Real.exp x := by
  simp [Finset.sum_range_succ, Real.exp_add]

-- Experiment 2B: Direct theorem application
#count_heartbeats in
theorem exp2_by_term (f : ℕ → ℝ) (x : ℝ) :
    Real.exp ((∑ i ∈ Finset.range 128, f i) + x) =
      Real.exp (∑ i ∈ Finset.range 128, f i) * Real.exp x :=
  Real.exp_add _ _

end Proofcraft.S06
