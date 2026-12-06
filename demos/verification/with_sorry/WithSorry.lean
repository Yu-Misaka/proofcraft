/-!
# Section 7 (Case 2): Contains `sorry`

`lake build` succeeds (with a warning), while `lake check` rejects it because
`derived` transitively depends on `sorryAx`.
-/

namespace VerificationWithSorry

theorem hole : 1 = 2 := by
  sorry

theorem derived : 0 = 1 := by
  have h := hole
  omega

end VerificationWithSorry
