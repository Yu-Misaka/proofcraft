module

public import Proofcraft.InspectionHelpers
meta import Mathlib.Algebra.Group.Int.Defs

/-!
# Section 2: What Lean Actually Processes

A concise illustration of what happens between Lean source text and the kernel:
1. Definitions, theorem statements, propositions as types, and proofs as terms.
2. Term-mode proofs vs. tactic-mode proofs (tactics elaborate into proof terms).
3. Implicit arguments, coercions, and typeclass synthesis.
4. Tiny `#stx` / `#expr` inspection helpers.
-/

public section

namespace Proofcraft.S02

def double (n : Nat) : Nat := 2 * n

#check double
#print double
#eval double 21

-- Term-mode proof
theorem even_double_term (n : Nat) : ∃ k, double n = 2 * k :=
  ⟨n, rfl⟩

-- Tactic-mode proof
theorem even_double_tactic (n : Nat) : ∃ k, double n = 2 * k := by
  use n
  rfl

#check even_double_term
#print even_double_term
#print even_double_tactic

def groupMul {G : Type*} [AddGroup G] (a b : G) : G := a + b

-- Term-mode proof
theorem group_neg_add_term {G : Type*} [AddGroup G] (a b : G) :
    - (a + b) = - b + - a :=
  neg_add_rev ..

-- Tactic-mode proof
theorem group_neg_add_tactic {G : Type*} [AddGroup G] (a b : G) :
    - (a + b) = - b + - a := by
  rw [neg_add_rev]

-- Watching typeclass synthesis in action
set_option trace.Meta.synthInstance true in
#eval groupMul (1 : Int) 2

-- Pretty-printing with all implicit arguments, universes, and instances shown
set_option pp.all true in
#check @group_neg_add_term

/-
A little more on what is going on behind the scene

             [ parsing ]
Source code --------> Syntax
             [ macro expension + elaboration ]
            ------------------------------> Expr --> kernel
-/

-- Parsing (`Syntax`) vs. elaboration (`Expr`)
#stx [1 + 1]
#expr [1 + 1]

-- A short source expression becomes much larger once coercions and typeclasses are resolved:
-- (Part of the reason why memory consumption can be large)
#stx [(1 : ℚ) / 3 + 2]
#expr [(1 : ℚ) / 3 + 2]

end Proofcraft.S02
