/-!
# Section 4: Omitted Broken File (Build Coverage Gap)

This file intentionally fails typechecking (`1 = 2` is not provable by `rfl`).
Because `UnsafeDemos` is NOT in `defaultTargets` in `lakefile.toml` and is NOT
imported by `Proofcraft.lean`:
- `lake build` succeeds and ignores this file completely.
- `lake env lean UnsafeDemos/S04_OmittedBroken.lean` fails.
- `lake build UnsafeDemos.S04_OmittedBroken` fails.
-/

namespace UnsafeDemos.S04

theorem broken_claim : 1 = 2 := rfl

end UnsafeDemos.S04
