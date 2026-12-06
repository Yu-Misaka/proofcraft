# Proofcraft: Lean Engineering Companion Demos

Companion repository for a 60–90 minute academic talk introducing Lean 4 from an **engineering and verification perspective** to mathematicians with little or no prior experience in Lean.

> **Core theme:** A green editor checkmark or passing `lake build` is *not* the same as a mathematically faithful, axiom-clean, kernel-rechecked proof. This repository isolates each layer of the Lean toolchain—elaboration, axioms, build coverage, module artifacts, performance, independent kernel checking, `lake comparator`, sandboxing, proof export, and AI-assisted formalization—into small, self-contained demos.

---

## Requirements & Pinned Versions

| Component | Version / Pin |
|---|---|
| Lean toolchain | `leanprover/lean4:v4.37.0-rc2` (`Lean 4.37.0-rc2`, commit `97c12b4b`) |
| Lake | `5.0.0-src+97c12b4` |
| Mathlib | `v4.37.0-rc2` (`0c200c9b54fe785fbaeea52be8f47c60245788bc`, locked in `lake-manifest.json`) |
| Sandboxing | `bubblewrap` (`bwrap`) on Linux for `lake check` and `lake comparator` |
| Automation | Python 3 (standard library only) for `scripts/verify_demos.py` |

### Installation

1. Install **Elan** (the Lean version manager):
   ```bash
   curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh
   ```
2. On Linux, install **Bubblewrap** (`bwrap`) so `lake check` and `lake comparator` can run untrusted builds in a filesystem/network sandbox:
   ```bash
   sudo apt-get install -y bubblewrap   # Debian / Ubuntu
   ```
3. Fetch precompiled Mathlib artifacts (recommended before building the root package):
   ```bash
   lake exe cache get
   lake build
   ```
   *(If you only want the Mathlib modules imported by this repository on a slow connection, you can target them directly: `lake exe cache get Mathlib.Data.Rat.Defs Mathlib.Algebra.Group.Basic Mathlib.Algebra.Field.Rat Mathlib.Data.Nat.Prime.Infinite`.)*

---

## Repository Layout

- **Valid root development (`Proofcraft`)** — included in `defaultTargets` in [`lakefile.toml`](lakefile.toml), builds cleanly with zero `sorry` and zero warnings:
  - [`Proofcraft/S02_WhatLeanProcesses.lean`](Proofcraft/S02_WhatLeanProcesses.lean)
  - [`Proofcraft/S03_CleanAxioms.lean`](Proofcraft/S03_CleanAxioms.lean)
  - [`Proofcraft/S04_SemanticGap.lean`](Proofcraft/S04_SemanticGap.lean)
  - [`Proofcraft/S05_Artifacts/`](Proofcraft/S05_Artifacts/) (`Base.lean`, `MidA.lean`, `MidB.lean`, `Leaf.lean`, `Main.lean`)
  - [`Proofcraft/S06_Performance.lean`](Proofcraft/S06_Performance.lean)
- **Interactive / isolated root demos** (NOT in `defaultTargets`):
  - [`demos/interactive/S02_Inspect.lean`](demos/interactive/S02_Inspect.lean)
  - [`UnsafeDemos/S03_IncompleteAndAxioms.lean`](UnsafeDemos/S03_IncompleteAndAxioms.lean)
  - [`UnsafeDemos/S04_OmittedBroken.lean`](UnsafeDemos/S04_OmittedBroken.lean)
  - [`demos/benchmarks/S06_Profile.lean`](demos/benchmarks/S06_Profile.lean)
  - [`UnsafeDemos/S06_HeartbeatLimit.lean`](UnsafeDemos/S06_HeartbeatLimit.lean)
  - [`AITask/`](AITask/) (`Challenge.lean`, `Attempt1_Broken.lean`, `Solution.lean`)
- **Pure-Lean isolated verification sub-projects** (no Mathlib dependency; each has its own `lean-toolchain`, `lakefile.toml`, and `lake-manifest.json`):
  - [`demos/verification/`](demos/verification/) (`valid/`, `with_sorry/`, `with_axiom/`, `wrong_spec/`)
  - [`demos/comparator/`](demos/comparator/) (Cases A–E plus Case F definition-hole challenge)
  - [`demos/sandbox/`](demos/sandbox/) (harmless elaboration-time IO & disposable `/tmp` fixture demo)
- **Verification script & CI**:
  - [`scripts/verify_demos.py`](scripts/verify_demos.py)
  - [`.github/workflows/verify.yml`](.github/workflows/verify.yml)

---

## Section-by-Section Guide

### 1. Toolchain & Project Structure

Key project files:
- [`lean-toolchain`](lean-toolchain): pins `leanprover/lean4:v4.37.0-rc2` so `elan` routes every `lean`/`lake` invocation to the exact compiler binary.
- [`lakefile.toml`](lakefile.toml): declares package name, `defaultTargets = ["Proofcraft"]`, pinned `mathlib` dependency (`rev = "v4.37.0-rc2"`), libraries (`Proofcraft`, `UnsafeDemos`, `AITask`), and executable (`proofcraft-cli`).
- [`lake-manifest.json`](lake-manifest.json): locks exact Git commits of `mathlib` and its transitive dependencies (`batteries`, `Qq`, `aesop`, `proofwidgets`, `importGraph`, `LeanSearchClient`, `plausible`, `Cli`).
- `.lake/packages/` and `.lake/build/`: downloaded package checkouts and compiled outputs (gitignored).

```bash
# Build the entire default target:
lake build

# Build a single module (or non-default target):
lake build Proofcraft.S05_Artifacts.Base
lake build AITask.Solution
```

---

### 2. What Lean Actually Processes

[`Proofcraft/S02_WhatLeanProcesses.lean`](Proofcraft/S02_WhatLeanProcesses.lean) and [`demos/interactive/S02_Inspect.lean`](demos/interactive/S02_Inspect.lean) illustrate:
- Propositions as types and proofs as terms (`and_comm_term`).
- Term-mode vs. tactic-mode proofs elaborating into kernel proof terms (`even_double_term` vs. `even_double_tactic`; `group_mul_inv_term` vs. `group_mul_inv_tactic`).
- Implicit arguments, typeclasses (`Group G`), and coercions (`(n : Int)`).
- Parser `Syntax` (`#stx`) vs. elaborated kernel `Expr` (`#expr`), plus `pp.all` and `trace.Meta.synthInstance`.

```bash
lake env lean demos/interactive/S02_Inspect.lean
```

**Expected outcome:** Exit 0; prints `#check`/`#print`/`#eval` results, raw `Syntax` for `1 + 1` and `(1 : ℚ) / 3 + 2` alongside their expanded `Expr` trees (showing `HAdd.hAdd`, `OfNat.ofNat`, `HDiv.hDiv`, and metavariables/typeclass instances), and the `[Meta.synthInstance]` search trace for `Group G`.

---

### 3. Axioms and Incomplete Proofs

Valid clean proofs live in [`Proofcraft/S03_CleanAxioms.lean`](Proofcraft/S03_CleanAxioms.lean); unsound/incomplete demos are isolated in [`UnsafeDemos/S03_IncompleteAndAxioms.lean`](UnsafeDemos/S03_IncompleteAndAxioms.lean).

```bash
lake env lean UnsafeDemos/S03_IncompleteAndAxioms.lean
```

**Observed `#print axioms` output:**
```text
UnsafeDemos/S03_IncompleteAndAxioms.lean:14:8: warning: declaration uses `sorry`
'Proofcraft.S03.add_comm_constructive' does not depend on any axioms
'Proofcraft.S03.funext_classical' depends on axioms: [Quot.sound]
'Proofcraft.S03.em_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'UnsafeDemos.S03.direct_sorry' depends on axioms: [sorryAx]
'UnsafeDemos.S03.indirect_sorry' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'UnsafeDemos.S03.silent_sorry' depends on axioms: [sorryAx]
'UnsafeDemos.S03.from_custom_axiom' depends on axioms: [propext, Classical.choice, Quot.sound, custom_magic]
'UnsafeDemos.S03.via_native_decide' depends on axioms: [via_native_decide._native.native_decide.ax_1_1]
```

**Takeaways:**
- `propext`, `Classical.choice`, and `Quot.sound` are Lean's standard mathematical axioms.
- `sorryAx` marks an unproved obligation and propagates transitively (`indirect_sorry`). `set_option warn.sorry false` suppresses the compiler warning on `silent_sorry` *without* removing `sorryAx`.
- A custom `axiom` compiles with zero warnings, silently assuming an arbitrary claim.
- `native_decide` introduces a native evaluation axiom (`..._native.native_decide.ax_1_1`), shifting trust from the Lean kernel to Lean's compiler and runtime.

---

### 4. Build Coverage and False Confidence

1. **Omitted broken file** ([`UnsafeDemos/S04_OmittedBroken.lean`](UnsafeDemos/S04_OmittedBroken.lean)):
   - `lake build` succeeds (exit 0) because `UnsafeDemos` is neither in `defaultTargets` nor imported by `Proofcraft.lean`.
   - Checking or building it explicitly fails with `Type mismatch` (`1` is not defeq to `2`):
     ```bash
     lake env lean UnsafeDemos/S04_OmittedBroken.lean     # exit 1
     lake build UnsafeDemos.S04_OmittedBroken            # exit 1
     ```
   - Distinguish: **source files** (on disk) vs. **module dependencies** (`import` graph) vs. **package dependencies** (`lakefile.toml` / `lake-manifest.json`) vs. **declaration dependencies** (`#print axioms` / kernel environment).
2. **Semantic gap** ([`Proofcraft/S04_SemanticGap.lean`](Proofcraft/S04_SemanticGap.lean)):
   - `flt_vacuous` proves `a ^ n + b ^ n ≠ c ^ n` on `Nat` with **zero axioms**, because `(hpos : a + b + c < 0)` is vacuous on `Nat`.
   - `nat_sub_underflow_trap` (`(1 : Nat) - 2 = 0`) and `rat_div_zero_trap` (`x / 0 = 0`) show totalized operations that surprise newcomers.

---

### 5. Compilation, Modern Module System & Build Artifacts

[`Proofcraft/S05_Artifacts/`](Proofcraft/S05_Artifacts/) forms a 4-module diamond (`Base` → `MidA`, `MidB` → `Leaf`) using Lean's `module` system (`module`, `public import`, `@[expose] public def`, `public theorem`), plus a native executable [`Main.lean`](Proofcraft/S05_Artifacts/Main.lean).

```bash
lake build Proofcraft.S05_Artifacts.Leaf proofcraft-cli
lake exe proofcraft-cli
# Output: sumUpTo 100 = 5050, triangleDiff 100 = 101
```

**Artifacts generated under `.lake/build/`:**
- `.olean` — public environment (exported signatures, `@[expose]` bodies, theorem types) used by downstream imports.
- `.olean.private` — private helpers and theorem proof bodies under `module` (not exported downstream).
- `.olean.server` — IDE/LSP metadata (hover info, source locations), not needed by batch compilation.
- `.ilean` — editor index metadata (definitions, references for go-to-definition).
- `.ir` & `.ir.sig` — Lean compiler IR and its interface signature.
- `.c`, `.c.o.export`, `.setup.json` — generated C code, compiled object artifacts, and module setup metadata.
- `.trace` & `.hash` — content hashes and build trace stamps for incremental caching.
- `.lake/build/bin/proofcraft-cli` — native executable.
- `.ltar` — compressed artifact archive created by `lake pack <file.ltar>` (and inspected/unpacked via `leantar` or `lake unpack`).

**Proof erasure:** In `.lake/build/ir/Proofcraft/S05_Artifacts/Base.c`, `lp_proofcraft_Proofcraft_S05_sumUpTo` is compiled to C functions, while `sumUpTo_double` and `double_succ_helper` appear **0 times** in both `Base.c` and `Base.ir`.

**Observed incremental rebuilds on `lake build Proofcraft.S05_Artifacts.Leaf`:**

| Experiment | Modules Rebuilt | Elapsed |
|---|---|---|
| 1. Initial build (`S05_Artifacts` clean, deps warm) | `Base`, `MidA`, `MidB`, `Leaf` | 1.76s |
| 2. Repeated no-op build | None | 1.23s |
| 3. Modify leaf (`Leaf.lean`) | `Leaf` | 1.35s |
| 4. Modify only theorem proof body in `Base.lean` (public interface unchanged) | `Base` only (`MidA`, `MidB`, `Leaf` skipped!) | 1.43s |
| 5. Modify public interface in `Base.lean` (add `public def`) | `Base`, `MidA`, `MidB`, `Leaf` | 2.10s |

*Caching mechanisms:* Mathlib's `lake exe cache get` fetches precompiled `.ltar` packages keyed by source/toolchain hashes; `.lake/build/` stores local module artifacts and `.trace`/`.hash` files; Lake also provides `lake pack`/`lake unpack` and `lake cache` (`get`/`put`) for artifact distribution.

---

### 6. Performance and Scalability

- [`Proofcraft/S06_Performance.lean`](Proofcraft/S06_Performance.lean): compares unary kernel reduction (`exp1_by_rfl`) vs. structural proof (`exp1_by_lemma` / `exp1_forall`), and `simp` search (`exp2_by_simp`) vs. explicit congruence (`exp2_by_term`).
- [`demos/benchmarks/S06_Profile.lean`](demos/benchmarks/S06_Profile.lean): deterministic profiler comparison at `n = 700` (`set_option profiler true`, `set_option profiler.threshold 1`).
- [`UnsafeDemos/S06_HeartbeatLimit.lean`](UnsafeDemos/S06_HeartbeatLimit.lean): fast deterministic failure at `maxHeartbeats 50`.

```bash
lake env lean demos/benchmarks/S06_Profile.lean
lake env lean UnsafeDemos/S06_HeartbeatLimit.lean   # fails fast with (deterministic) timeout
du -sh .lake/build .lake/packages
```

**Observed measurements (Lean v4.37.0-rc2 on Linux x86_64):**
- `S06_Profile.lean`: `bench_rfl_700` took **167ms** elaboration and **67.9ms** kernel type checking, whereas `bench_lemma_700` took **1.23ms** elaboration (and `<1ms` type checking). Total `S06_Profile.lean` run: **1.504s**, peak child RSS **681.6 MiB**.
- `S06_HeartbeatLimit.lean`: fails immediately (exit 1) with `(deterministic) timeout at whnf, maximum number of heartbeats (50) has been reached`.
- Disk footprint: `.lake/build` = **8.8 MiB**, `.lake/packages` = **1.3 GiB**.

---

### 7. Modern Proof Verification

Four isolated pure-Lean projects under [`demos/verification/`](demos/verification/):

| Project | `lake build` | `lake check` | `lake check --paranoid` | Why |
|---|---|---|---|---|
| `valid` | Pass | **accepted** | **accepted** | Clean constructive + classical proofs |
| `with_sorry` | Pass (warning) | **failure** (`check_axioms`) | failure | `sorryAx` used by `VerificationWithSorry.hole` |
| `with_axiom` | Pass (0 warnings) | **failure** (`check_axioms`) | failure | `VerificationWithAxiom.cheating` not permitted |
| `wrong_spec` | Pass | **accepted** | **accepted** | Vacuous hypothesis on `Nat`; valid kernel term, wrong informal meaning! |

```bash
cd demos/verification/valid
lake build
lake env leanchecker Valid
lake check --json
lake check --paranoid --json
```

**Bundled checkers in `Lean v4.37.0-rc2` (`$(lean --print-prefix)/bin/`):**
- `leanchecker` (`Lean default`), `leanchecker-paranoid` (`Lean paranoid`), `lean4lean`, `nanoda_bin` (`nanoda`), `con-leche`, and `con-ron`.
- Under `lake check`, Lean exports the default target module closure (`Init` + project) via `leanexport`, verifies permitted axioms, and replays the NDJSON export through the kernel(s) without re-running tactics. The Lean kernel / external checkers and the OS sandbox (`bwrap`) remain trusted; user tactics and Lake build scripts are untrusted.
- *Observed note:* Because a module without `prelude` imports `Init` (~353 MB / ~61k declarations in NDJSON export), `lake check --paranoid` on `valid` / `wrong_spec` verified all 61,001–61,006 declarations across all 6 kernels cleanly.

---

### 8. Comparator (`lake comparator`)

[`demos/comparator/`](demos/comparator/) tests [`Challenge.lean`](demos/comparator/Challenge.lean) (`IsEven`, `even_add`) against independent solutions (none import `Challenge`), plus a `definition_names` challenge ([`ChallengeDefHole.lean`](demos/comparator/ChallengeDefHole.lean)):

```bash
cd demos/comparator
rm -rf .lake
lake comparator --config=comparator_a_correct.json --paranoid --json
lake comparator --config=comparator_b_sorry.json --json
lake comparator --config=comparator_c_axiom.json --json
lake comparator --config=comparator_d_modified_statement.json --json
lake comparator --config=comparator_e_modified_definition.json --json
lake comparator --config=comparator_f_defhole.json --paranoid --json
```

| Config | `lake build` | `lake comparator` Verdict | Observed Failure Step / Reason |
|---|---|---|---|
| `comparator_a_correct.json` | Pass | **accepted** (all 6 `--paranoid` kernels) | — |
| `comparator_b_sorry.json` | Pass (warn) | **failure** | `check_axioms`: `Illegal axiom detected: 'sorryAx'` |
| `comparator_c_axiom.json` | Pass (0 warn) | **failure** | `check_axioms`: `Illegal axiom detected: 'magic_even'` |
| `comparator_d_modified_statement.json` | Pass | **failure** | `compare_statements`: `Challenge and solution theorem statement do not match: 'even_add'` |
| `comparator_e_modified_definition.json` | Pass | **failure** | `compare_statements`: `Const does not match between challenge and target 'IsEven'` |
| `comparator_f_defhole.json` | Pass | **accepted** (all 6 `--paranoid` kernels) | Definition hole `goodNumber` + `goodNumber_spec` verified |

**Guarantees & limits:** Comparator establishes (up to the trusted challenge, `lakefile.toml`, `lake-manifest.json`, clean build environment, OS sandbox, and kernel soundness) that the solution proves the *exact* exported statement and transitive definitions of the challenge using only `permitted_axioms`. It **cannot** verify that `Challenge.lean` faithfully formalizes an informal mathematical statement.

---

### 9. Sandboxing and the Trusted Computing Base

Elaborating Lean code can run arbitrary programs (`run_cmd`, macros, build scripts). [`demos/sandbox/SandboxDemo.lean`](demos/sandbox/SandboxDemo.lean) demonstrates this harmlessly by checking whether a disposable `/tmp/proofcraft_sandbox_fixture.txt` exists during `lake build`:

```bash
echo "secret_fixture_value" > /tmp/proofcraft_sandbox_fixture.txt
rm -rf demos/sandbox/.lake/build
lake -d demos/sandbox build
# Observed: info: SandboxDemo.lean:16:0: [sandbox-demo] Host fixture visible: secret_fixture_value
rm -f /tmp/proofcraft_sandbox_fixture.txt
```

- **Modern workflow (Bubblewrap / `bwrap`):** `lake check` and `lake comparator` bind `/` read-only, cover `/home`, `/root`, `/tmp` with `tmpfs`, grant write access only to `.lake`, and run builds/exports/checkers in an empty network namespace (`--unshare-all`).
- **Historical context:** Standalone `comparator` previously used `landrun` / Linux Landlock LSM (`github.com/leanprover/comparator`).
- **TCB boundary:** The Lean kernel (or `--paranoid` external checkers), `leanexport`, `lake` host binary, `bwrap` + OS kernel, `lakefile.toml`, `lake-manifest.json`, and the trusted `Challenge` module (starting from a clean directory with no pre-existing untrusted `.lake/`) are trusted.
- **Platform limitations:**
  - `bwrap` is Linux-only (requires unprivileged user namespaces or setuid `bwrap`). On **macOS**, run `lake check` / `lake comparator` inside a Linux VM (e.g., OrbStack, Lima, Docker Desktop Linux VM with `/proc` privileges).
  - **Containerized Linux (Kubernetes/Docker) caveat:** Containers with a masked `/proc` reject `bwrap --unshare-all --proc /proc` with:
    ```text
    bwrap: Can't mount proc on /newroot/proc: Operation not permitted
    ```
    In such environments, do **not** treat `--inadvisably-no-sandbox` as safe for untrusted code. All primary commands and CI in this repository keep sandboxing enabled; in our container verification pass, we separately tested `lake check` and `lake comparator` with `--inadvisably-no-sandbox` solely on our own trusted demos to verify the Lean/kernel logic end-to-end (`"sandboxed": false`).

---

### 10. Proof Export and Independent Replay

`leanexport` serializes declarations into **NDJSON** (newline-delimited JSON: metadata header, indexed names `in`, universe levels `il`, expressions `ie`, and declarations).

```bash
cd demos/verification/valid
lake env leanexport Valid -- VerificationValid.add_zero_right VerificationValid.classical_em_demo > /tmp/valid_export.ndjson
wc -l /tmp/valid_export.ndjson     # Observed: 3720 lines
head -n 6 /tmp/valid_export.ndjson
lake check --from-export=/tmp/valid_export.ndjson --json
lake check --paranoid --from-export=/tmp/valid_export.ndjson --json
rm -f /tmp/valid_export.ndjson
```

**Comparator export mode:** Export `Challenge` and `SolutionA_Correct` (including `even_add`, `permitted_axioms`, and the kernel primitive targets) and run:
```bash
lake comparator --config=comparator_a_correct.json \
  --challenge-from-export=/tmp/c_small.ndjson \
  --solution-from-export=/tmp/s_small.ndjson --paranoid --json
```
*(Important: `--from-export` only verifies the mathematical artifact inside the `.ndjson` file; establishing provenance—that an export actually came from a given Git commit or source file—requires building/exporting in a trusted, clean, sandboxed pipeline.)*

---

### 11. AI-Assisted Formalization

[`AITask/`](AITask/) provides a minimal live coding-agent exercise (requires **no** API keys or running LLM):
- [`AITask/Challenge.lean`](AITask/Challenge.lean): `theorem exists_prime_gt (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by sorry`
- [`AITask/Attempt1_Broken.lean`](AITask/Attempt1_Broken.lean): realistic off-by-one LLM draft (`Nat.exists_infinite_primes n` gives `n ≤ p`, failing with `Application type mismatch` when passing `p ≠ 0` where `¬n = p` is expected).
- [`AITask/Solution.lean`](AITask/Solution.lean): repaired proof via `Nat.exists_infinite_primes (n + 1)`.

```bash
lake env lean AITask/Attempt1_Broken.lean   # observe structured Lean diagnostic
lake build AITask.Solution
lake env leanchecker AITask.Solution
```

**How the AI formalization stack fits together:**
- **Foundation model & coding agent:** proposes proof strategies and edits files iteratively.
- **Agent harness & CLI:** runs `lake env lean <file>` / `lake build` and feeds exact diagnostics back to the model.
- **Lean Language Server (LSP) & MCP:** expose live proof states, goal types, and diagnostics to agents (e.g., community `lean-lsp-mcp`, or the experimental `lean-beam-mcp` binary bundled in `v4.37.0-rc2/bin/`).
- **Library search:** Lean's `exact?` / `apply?` tactics and external search engines (Loogle, LeanSearch) resolve exact Mathlib lemma names.
- **Git + CI (`lake check` / `lake comparator`):** provides the final untrusted-code quality gate.

---

### 12. Automated Verification & CI

[`scripts/verify_demos.py`](scripts/verify_demos.py) runs the full positive and negative verification suite using `lake check --json` and `lake comparator --json`, distinguishing mathematical rejections (`check_axioms`, `compare_statements`) from startup/sandbox infrastructure failures (exit code `2` or `bwrap` errors).

```bash
# Default (sandboxed — used by .github/workflows/verify.yml):
python3 scripts/verify_demos.py

# Trusted local development ONLY inside containers lacking bwrap `/proc` mount:
python3 scripts/verify_demos.py --unsafe-no-sandbox --skip-paranoid
```
