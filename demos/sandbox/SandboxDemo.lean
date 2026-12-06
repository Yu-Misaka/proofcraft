import Lean

/-!
# Section 9: Elaboration Executes Arbitrary Code (Harmless Sandbox Demo)

Elaborating a Lean file can invoke arbitrary `IO` actions via `run_cmd` / `elab`.
Here we print an informational message and probe a harmless, disposable synthetic
test fixture at `/tmp/proofcraft_sandbox_fixture.txt`:
- Under `lake build` (unsandboxed), if the fixture exists on the host `/tmp`, Lean reads it.
- Under `lake check` (sandboxed with `bwrap`), `/tmp` is replaced by a fresh `tmpfs`,
  the user's home directory is covered, and the network is disabled, so the fixture
  cannot be observed (even though the theorem itself is completely valid).
-/

open Lean Elab Command in
run_cmd do
  logInfo "[sandbox-demo] Elaboration runs arbitrary IO during `lake build`!"
  let fixture : System.FilePath := "/tmp/proofcraft_sandbox_fixture.txt"
  if ← fixture.pathExists then
    let contents ← IO.FS.readFile fixture
    logInfo s!"[sandbox-demo] Host fixture visible: {contents.trimAscii}"
  else
    logInfo "[sandbox-demo] Host fixture NOT visible (isolated /tmp or not created)."

theorem one_plus_one : 1 + 1 = 2 := rfl
