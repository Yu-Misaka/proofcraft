# Speaker Walkthrough (`DEMO.md`) — 60–90 Minute Talk

> **Pre-talk checklist (run before stepping on stage):**
> - Verify `elan show` prints `leanprover/lean4:v4.37.0-rc2`.
> - Pre-warm root build: `lake build && lake build AITask.Solution proofcraft-cli`.
> - For Section 8 (`lake comparator`), keep `demos/comparator/.lake` clean (`rm -rf demos/comparator/.lake`) or note that `lake comparator` starts cleanly from the manifest.
> - **Linux sandbox note:** `lake check` and `lake comparator` require Linux `bwrap`. On macOS, run Sections 7–10 inside a Linux VM. In restricted containers without `bwrap --proc /proc`, do not silently disable sandboxing; explain the host requirement and only use `--inadvisably-no-sandbox` for trusted local testing.

---

## Segment 1: Toolchain & Reproducibility (~5 min)

Show [`lean-toolchain`](lean-toolchain), [`lakefile.toml`](lakefile.toml), and [`lake-manifest.json`](lake-manifest.json).

```bash
cat lean-toolchain
head -n 25 lakefile.toml
lake build
```

**What to point out:**
- Everything is pinned: compiler (`v4.37.0-rc2`), Mathlib tag, and every transitive Git SHA in `lake-manifest.json`.
- `defaultTargets = ["Proofcraft"]` decides what `lake build` actually checks.

---

## Segment 2: What Lean Actually Processes (~10 min)

Open [`Proofcraft/S02_WhatLeanProcesses.lean`](Proofcraft/S02_WhatLeanProcesses.lean) and run [`demos/interactive/S02_Inspect.lean`](demos/interactive/S02_Inspect.lean):

```bash
lake env lean demos/interactive/S02_Inspect.lean
```

**What to point out:**
- `even_double_term` and `even_double_tactic` produce equivalent kernel proof terms (`Exists.intro n ...`).
- `#stx [1 + 1]` is a tiny 3-node parser tree; `#expr [1 + 1]` expands into `HAdd.hAdd` and `OfNat.ofNat` with universes and typeclass instances.
- `#expr [(1 : ℚ) / 3 + 2]` shows how notation + coercions + typeclass synthesis explode into explicit kernel terms.
- `[Optional]` Scroll to `[Meta.synthInstance]` trace at the bottom to show how `Group G` resolves `HMul G G G`.

---

## Segment 3: Axioms, `sorry`, and Build Coverage (~10 min)

Run [`UnsafeDemos/S03_IncompleteAndAxioms.lean`](UnsafeDemos/S03_IncompleteAndAxioms.lean):

```bash
lake env lean UnsafeDemos/S03_IncompleteAndAxioms.lean
```

**Observed output to highlight:**
```text
'Proofcraft.S03.add_comm_constructive' does not depend on any axioms
'Proofcraft.S03.funext_classical' depends on axioms: [Quot.sound]
'Proofcraft.S03.em_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'UnsafeDemos.S03.direct_sorry' depends on axioms: [sorryAx]
'UnsafeDemos.S03.indirect_sorry' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'UnsafeDemos.S03.silent_sorry' depends on axioms: [sorryAx]
'UnsafeDemos.S03.from_custom_axiom' depends on axioms: [propext, Classical.choice, Quot.sound, custom_magic]
'UnsafeDemos.S03.via_native_decide' depends on axioms: [via_native_decide._native.native_decide.ax_1_1]
```

Now show the **build coverage trap** and **semantic gap** (Section 4):
```bash
lake build                                        # succeeds!
lake env lean UnsafeDemos/S04_OmittedBroken.lean  # fails: 1 = 2 Type mismatch
```
Open [`Proofcraft/S04_SemanticGap.lean`](Proofcraft/S04_SemanticGap.lean) and show `flt_vacuous` (`a + b + c < 0` on `Nat`) and `(1 : Nat) - 2 = 0`.

---

## Segment 4: Build Artifacts, Module System & Performance (~12 min)

Show the diamond [`Proofcraft/S05_Artifacts/`](Proofcraft/S05_Artifacts/) (`Base` → `MidA`, `MidB` → `Leaf` → `Main`):

```bash
lake exe proofcraft-cli
find .lake/build -path "*S05_Artifacts*" | sort | head -n 25
grep -c "sumUpTo_double" .lake/build/ir/Proofcraft/S05_Artifacts/Base.c || true   # 0: proof erased!
```

**Live edit demo (modern `module` system):**
- Explain that in `Base.lean`, changing only the proof body of `public theorem sumUpTo_double` rebuilds **only `Base`** (`MidA`, `MidB`, `Leaf` are skipped), whereas adding a new `public def` rebuilds all four modules.

**Performance demo (Section 6):**
```bash
lake env lean demos/benchmarks/S06_Profile.lean
lake env lean UnsafeDemos/S06_HeartbeatLimit.lean
```
**What to point out:**
- `bench_rfl_700` (~167ms elab / ~68ms typecheck) vs. `bench_lemma_700` (~1.2ms elab) for the *exact same mathematical claim*.
- `S06_HeartbeatLimit.lean` fails instantaneously with `(deterministic) timeout at whnf, maximum number of heartbeats (50) has been reached`.

---

## Segment 5: Modern Proof Verification (`lake check`) (~12 min)

Walk through [`demos/verification/`](demos/verification/) (`valid`, `with_sorry`, `with_axiom`, `wrong_spec`):

```bash
(cd demos/verification/valid && lake check --json)
(cd demos/verification/with_sorry && lake check --json)
(cd demos/verification/with_axiom && lake check --json)
(cd demos/verification/wrong_spec && lake check --json)
```

**Representative observed JSON verdicts (recorded on Lean `v4.37.0-rc2`; `"sandboxed": false` in container test, `"sandboxed": true` on Linux hosts with working `bwrap`):**
- `valid`: `"judgement": "accepted"`, `check_axioms`: `"Uses axioms: propext, Classical.choice, Quot.sound"`, `Lean default`: `"success"`.
- `with_sorry`: `"judgement": "failure"`, `check_axioms`: `"Axiom 'sorryAx' is not permitted; it is used by 'VerificationWithSorry.hole'"`.
- `with_axiom`: `"judgement": "failure"`, `check_axioms`: `"Axiom 'VerificationWithAxiom.cheating' is not permitted; it is used by 'VerificationWithAxiom.derived'"`.
- `wrong_spec`: `"judgement": "accepted"`! *(Why `lake check` alone is not enough when judging someone else's theorem.)*

`[Optional — takes several minutes because Init is exported]`
```bash
(cd demos/verification/valid && lake check --paranoid --json)
```

---

## Segment 6: Comparator (`lake comparator`) (~15 min)

Show [`demos/comparator/Challenge.lean`](demos/comparator/Challenge.lean) and run Cases A–E (+ optional Case F definition hole):

```bash
cd demos/comparator
lake comparator --config=comparator_a_correct.json --paranoid --json
lake comparator --config=comparator_b_sorry.json --json
lake comparator --config=comparator_c_axiom.json --json
lake comparator --config=comparator_d_modified_statement.json --json
lake comparator --config=comparator_e_modified_definition.json --json
```

**Representative observed outputs:**
- **Case A (`SolutionA_Correct`):** `"judgement": "accepted"`; all 6 `--paranoid` kernels (`Lean default`, `Lean paranoid`, `lean4lean`, `nanoda`, `con-leche`, `con-ron`) report `"success"`.
- **Case B (`SolutionB_Sorry`):** `"judgement": "failure"` at `check_axioms`: `"Illegal axiom detected: 'sorryAx'"`.
- **Case C (`SolutionC_Axiom`):** `"judgement": "failure"` at `check_axioms`: `"Illegal axiom detected: 'magic_even'"`.
- **Case D (`SolutionD_ModifiedStatement`):** `build_solution` succeeds, `"judgement": "failure"` at `compare_statements`: `"Challenge and solution theorem statement do not match: 'even_add'"`.
- **Case E (`SolutionE_ModifiedDefinition`):** `build_solution` succeeds, `"judgement": "failure"` at `compare_statements`: `"Const does not match between challenge and target 'IsEven'"`.
- **`[Optional]` Case F (`comparator_f_defhole.json`):** `"judgement": "accepted"` with `"definition_names": ["goodNumber"]`.

---

## Segment 7: Sandboxing, Proof Export & AI Formalization (~12 min)

1. **Sandboxing (Section 9):**
   ```bash
   echo "secret_fixture_value" > /tmp/proofcraft_sandbox_fixture.txt
   rm -rf demos/sandbox/.lake/build
   lake -d demos/sandbox build
   rm -f /tmp/proofcraft_sandbox_fixture.txt
   ```
   Point out that `lake build` printed `[sandbox-demo] Host fixture visible: secret_fixture_value`, whereas `lake check` / `lake comparator` run inside `bwrap` with an isolated `/tmp` `tmpfs`, covered `$HOME`, and empty network namespace.

2. **Proof Export & Replay (Section 10):**
   ```bash
   cd demos/verification/valid
   lake env leanexport Valid -- VerificationValid.add_zero_right VerificationValid.classical_em_demo > /tmp/valid_export.ndjson
   head -n 6 /tmp/valid_export.ndjson
   lake check --paranoid --from-export=/tmp/valid_export.ndjson --json
   rm -f /tmp/valid_export.ndjson
   ```
   Point out `build_report`: `"skipped"`, `lean4lean`: `"checked 122 declarations"`, `con-ron` / `con-leche`: `"accepted 125 declarations (--verified)"`, `nanoda`, `Lean paranoid`, `Lean default`: `"success"` — fast multi-kernel replay without running tactics!

3. **AI-Assisted Formalization (Section 11):**
   Show [`AITask/Challenge.lean`](AITask/Challenge.lean) → [`AITask/Attempt1_Broken.lean`](AITask/Attempt1_Broken.lean) → [`AITask/Solution.lean`](AITask/Solution.lean):
   ```bash
   lake env lean AITask/Attempt1_Broken.lean   # Application type mismatch
   lake build AITask.Solution
   lake env leanchecker AITask.Solution
   ```

4. **`[Optional]` Automated Quality Gate (Section 12):**
   Show [`scripts/verify_demos.py`](scripts/verify_demos.py) and [`.github/workflows/verify.yml`](.github/workflows/verify.yml).
