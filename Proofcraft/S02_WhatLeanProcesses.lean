module

public import Mathlib.Data.Rat.Defs
public import Mathlib.Algebra.Group.Basic
public import Lean.Elab.Command

/-!
# Section 2: What Lean Actually Processes

A concise illustration of what happens between Lean source text and the kernel:
1. Definitions, theorem statements, propositions as types, and proofs as terms.
2. Term-mode proofs vs. tactic-mode proofs (tactics elaborate into proof terms).
3. Implicit arguments, coercions, and typeclass synthesis.
4. Tiny `#stx` / `#expr` inspection helpers (see `demos/interactive/S02_Inspect.lean`).
-/

public section

namespace Proofcraft.S02

/-- A simple recursive function on `Nat`. -/
def double (n : Nat) : Nat := 2 * n

/-- Implicit `{G}`, typeclass `[Group G]`, and explicit `(a b : G)` arguments. -/
def groupMul {G : Type*} [Group G] (a b : G) : G := a * b

/-- Coercion from `Nat` to `Int` inserted automatically during elaboration. -/
def natPlusInt (n : Nat) (z : Int) : Int := (n : Int) + z

/-- Propositions as types, proofs as terms (conjunction symmetry). -/
theorem and_comm_term (P Q : Prop) (h : P ∧ Q) : Q ∧ P :=
  ⟨h.2, h.1⟩

/-- Term-mode proof that `double n` is even. -/
theorem even_double_term (n : Nat) : ∃ k, double n = 2 * k :=
  ⟨n, rfl⟩

/-- Tactic-mode proof of the same theorem; elaborates to an equivalent kernel term. -/
theorem even_double_tactic (n : Nat) : ∃ k, double n = 2 * k := by
  refine ⟨n, ?_⟩
  rfl

/-- Term-mode proof of `(a * b)⁻¹ = b⁻¹ * a⁻¹` in any `Group G`. -/
theorem group_mul_inv_term {G : Type*} [Group G] (a b : G) :
    (a * b)⁻¹ = b⁻¹ * a⁻¹ :=
  mul_inv_rev a b

/-- Tactic-mode proof of the same group identity. -/
theorem group_mul_inv_tactic {G : Type*} [Group G] (a b : G) :
    (a * b)⁻¹ = b⁻¹ * a⁻¹ := by
  rw [mul_inv_rev]

section InspectionHelpers

open Lean Meta Elab

/-- Print the raw `Syntax` tree produced by Lean's parser before elaboration. -/
elab "#stx" "[" t:term "]" : command => do
  logInfo m!"Syntax: {t}\n{repr t}"

/-- Elaborate `t` and print the explicit kernel `Expr` (and its reduced form). -/
elab "#expr" "[" t:term "]" : command =>
  Command.liftTermElabM do
    let e ← Term.elabTerm t none
    let e ← instantiateMVars e
    logInfo m!"Elaborated Expr: {e}\n{repr e}"
    let r ← reduce e
    let r ← instantiateMVars r
    logInfo m!"Reduced Expr: {r}\n{repr r}"

end InspectionHelpers

end Proofcraft.S02
