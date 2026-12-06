import Proofcraft.S06_Performance

/-!
# Section 6 (Interactive Benchmarks): Profiling and Diagnostics

Run with:
  `lake env lean demos/benchmarks/S06_Profile.lean`

Measures elaboration and kernel checking time locally without modifying `Proofcraft`.
-/

open Proofcraft.S06

set_option profiler true
set_option profiler.threshold 1

section KernelReductionVsLemma
set_option maxRecDepth 8192 in
theorem bench_rfl_700 : uadd (ofNat 700) (ofNat 700) = udouble (ofNat 700) := rfl

set_option maxRecDepth 8192 in
theorem bench_lemma_700 : uadd (ofNat 700) (ofNat 700) = udouble (ofNat 700) :=
  uadd_self_eq_udouble (ofNat 700)
end KernelReductionVsLemma

theorem bench_simp_chain (a b c d e f : Nat)
    (h1 : a = b) (h2 : b = c) (h3 : c = d) (h4 : d = e) (h5 : e = f) :
    a + (b + (c + 0)) = f + (f + (f + 0)) := by
  simp [h1, h2, h3, h4, h5]

theorem bench_term_chain (a b c d e f : Nat)
    (h1 : a = b) (h2 : b = c) (h3 : c = d) (h4 : d = e) (h5 : e = f) :
    a + (b + (c + 0)) = f + (f + (f + 0)) :=
  exp2_by_term a b c d e f h1 h2 h3 h4 h5

-- Diagnostics summary (unification, typeclass instances, kernel):
set_option diagnostics true in
theorem bench_diagnostics (n : Nat) : n + 0 + 0 = n := by
  simp
