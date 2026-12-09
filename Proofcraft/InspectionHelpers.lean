module

public import Lean.Elab.Command
public import Mathlib.Data.Rat.Defs
public import Mathlib.Algebra.Group.Basic

public section InspectionHelpers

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
