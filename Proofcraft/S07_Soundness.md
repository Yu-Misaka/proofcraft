The soundness of Lean

1.  Lean's dependent type theory
2.  Lean's implementation of its dependent type theory

"Lean reduces everything to a very small kernel, and it suffices to check the soundness of that kernel"

-- isn't the complete story.

In stead of asking "can we trust Lean?", better ask "what does it cost to trust Lean?"

Highly recommend: https://terrytao.wordpress.com/2026/10/09/what-mathematicians-should-know-about-the-lean-theorem-proverquestions-of-reliability-and-ai/ -- Thomas Hales

- https://leodemoura.github.io/blog/2026-8-24-postmortem-for-the-kernel-soundness-bug-hunt/
- https://cr.yp.to/proofs/falseccp.html <-- "potentially", not actually constructed

# On the type theory

- The Type Theory of Lean -- Mario Carneiro, 2019
- An Extensible Theorem Proving Frontend -- Sebastian Andreas Ullrich, 2023
- Lean4Lean: Verifying a Typechecker for Lean, in Lean -- Mario Carneiro, 2024
- The Type System -- Lean Reference Manual
- The Lean 4 Theorem Prover and Programming Language (System Description) -- Leonardo de Moura & Sebastian Ullrich, 2021

> "As of October, 2026, I know of no complete, public relative-consistency proof covering Lean abstract type theory. " -- Thomas Hales

## con-leche series

- https://github.com/leanprover/con-leche

> "that every declaration environment it accepts in verified mode admits a set-theoretic model, assuming a sufficiently strong set theory."

- https://github.com/leanprover/con-ron -- Rust implementation

- https://github.com/leanprover/con-agua -- x86-64 assembly implementation

# On the implementation

- The kernel is ~8000 lines of C++
- "Bugs in the Lean runtime support for `Nat` can lead to unsoundness here." -- GMP library
- https://arena.lean-lang.org/ <-- Corner cases might be just type theory annoyance
