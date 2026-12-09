# A very very short intro to type theory behind Lean (an informal first look)

In Lean, terms have types. Numbers have types, and proofs do too: a proposition is a type, and a proof of that proposition is a term of that type. This is the idea of **propositions as types**.

To check whether a term `p` proves a proposition `P`, Lean checks whether `p` has type `P`. To prove `P`, we construct such a term.

A simple example: how do we prove `(A ∧ B) → (B ∧ A)`?

[Lean] Our goal is a term of type `(A ∧ B) → (B ∧ A)`.
[Math] Our goal is to prove `(A ∧ B) → (B ∧ A)`.

          ↓ constructor of funtion type
[Lean] To construct a function of type `P → Q`, take an input of type `P` and construct an output of type `Q`.
[Math] To prove `P → Q`, assume `P` and derive `Q`.

             ↓ eliminator of function type
[Lean] Here, take an input `h : A ∧ B`.
[Math] Assume `A ∧ B`, with proof `h`.

       ↓ eliminator of product type
[Lean] Extract `h.1 : A` and `h.2 : B` from `h`.
[Math] From `A ∧ B`, obtain a proof of `A` and a proof of `B`.

       ↓ constructor of product type
[Lean] Put them together in reverse order: `⟨h.2, h.1⟩ : B ∧ A`.
[Math] Combine the proof of `B` with the proof of `A` to prove `B ∧ A`.

[Lean] The whole function is `fun h ↦ ⟨h.2, h.1⟩`.
[Math] This proves the implication `(A ∧ B) → (B ∧ A)`.

# After installation

- `elan`: toolchain & version control

```bash
  elan self update
  elan show
  elan toolchain install leanprover/lean4:v4.33.1
```

- `lean`: compilation & execution

```bash
  lean demos/main.lean ← will not automatically rebuild outdated cache
  lean --run demos/main.lean <args>
  lean -j 1 demos/main.lean
  lean -M 8192 demos/main.lean
          ↑ the unit is MB
  
  lean --server       ← useful when developing skills / mcp
```

- `lake`: project management & dependency control

```bash
  lake new <name> <template>
                  ↑ math
  lake init <name> <template>

  lake build Proofcraft/Main.lean            ← file path
  lake build lake build Proofcraft.Main      ← module name
  lake build demos/main.lean                 ← error: unknown package `demos`
        ↑ automatically rebuild outdated cache

  lake lean demos/main.lean      ← automatically rebuild outdated cache, no `.olean`
  lake env lean demos/main.lean  ← will not automatically rebuild outdated cache, no `.olean`

  lake exe Proofcraft Proofcraft/S05_Artifacts/Main.lean  ← error: unknown executable Proofcraft
  lake exe proofcraft-cli Proofcraft.S05_Artifacts.Main   ← useful for putting some tools in Tools/ and register

  lake exe cache get
  lake exe mk_all

  lake serve      ← lean --server but with project settings

  lake shake

  lake update --keep-toolchain
```

# File structure

- `lakefile.toml` / `lakefile.lean`   : identify a lean project
- `lean-toolchain`                    : version control for lean
- `lake-manifest.json`                : version control for all dependency
- `.lake/*`                           : build artifacts & cache
