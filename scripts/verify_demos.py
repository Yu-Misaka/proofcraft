#!/usr/bin/env python3
"""
Automated verification runner for the `proofcraft` repository.

Runs `lake check` and `lake comparator` WITH Bubblewrap sandboxing by default.
Never silently disables the sandbox; pass `--unsafe-no-sandbox` explicitly only
for development inside restricted containers where `bwrap --proc /proc` fails.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def run(cmd: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=cwd, text=True, capture_output=True)


def parse_json_report(proc: subprocess.CompletedProcess[str], label: str) -> dict:
    if proc.returncode == 2:
        raise RuntimeError(f"{label}: infrastructure/startup failure (exit 2):\n{proc.stderr}")
    raw = proc.stdout.strip()
    if not raw:
        raise RuntimeError(
            f"{label}: empty stdout (exit {proc.returncode}); stderr:\n{proc.stderr}"
        )
    try:
        return json.loads(raw)
    except json.JSONDecodeError as exc:
        raise RuntimeError(
            f"{label}: failed to parse JSON (exit {proc.returncode}): {exc}\n"
            f"stdout:\n{proc.stdout}\nstderr:\n{proc.stderr}"
        ) from exc


def check_step_verdicts(report: dict, label: str, *, require_sandbox: bool) -> None:
    if report.get("version") != "0.1.0":
        raise AssertionError(f"{label}: unexpected report version {report.get('version')!r}")
    if require_sandbox and not report.get("sandboxed"):
        raise AssertionError(f"{label}: expected sandboxed=true")

    # Detect sandbox/startup failures inside build_report / build_solution / kernel_reports
    rep = report.get("report", {})
    for key in ("build_report", "build_challenge", "build_solution", "resolve_dependencies"):
        step = rep.get(key)
        if step and step.get("judgement") == "failure":
            proc_out = step.get("output", {}).get("proc", {})
            err_txt = (proc_out.get("stderr", "") + proc_out.get("stdout", "")).lower()
            if "bwrap:" in err_txt or "operation not permitted" in err_txt:
                raise RuntimeError(f"{label}: sandbox failure in {key}: {err_txt.strip()}")

    for kname, krep in rep.get("kernel_reports", {}).items():
        if krep.get("judgement") == "failure":
            proc_out = krep.get("output", {}).get("proc", {})
            err_txt = (proc_out.get("stderr", "") + proc_out.get("stdout", "")).lower()
            if "bwrap:" in err_txt or "operation not permitted" in err_txt:
                raise RuntimeError(
                    f"{label}: sandbox failure in kernel {kname}: {err_txt.strip()}"
                )


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify proofcraft positive and negative demos.")
    parser.add_argument(
        "--unsafe-no-sandbox",
        action="store_true",
        help="Pass --inadvisably-no-sandbox to lake check/comparator (NOT for untrusted code).",
    )
    parser.add_argument(
        "--skip-paranoid",
        action="store_true",
        help="Skip --paranoid multi-kernel runs (faster local smoke check).",
    )
    args = parser.parse_args()

    extra_flags = ["--inadvisably-no-sandbox"] if args.unsafe_no_sandbox else []
    require_sandbox = not args.unsafe_no_sandbox
    if args.unsafe_no_sandbox:
        print("WARNING: running with --inadvisably-no-sandbox (for trusted local demos only).")

    failures: list[str] = []

    def expect_pass(label: str, cmd: list[str], cwd: Path, must_contain: str = "") -> None:
        print(f"[RUN] {label}")
        p = run(cmd, cwd)
        if p.returncode != 0:
            failures.append(f"{label}: expected exit 0, got {p.returncode}\n{p.stdout}\n{p.stderr}")
            return
        if must_contain and must_contain not in (p.stdout + p.stderr):
            failures.append(f"{label}: output missing {must_contain!r}\n{p.stdout}\n{p.stderr}")
            return
        print(f"[OK]  {label}")

    def expect_fail(label: str, cmd: list[str], cwd: Path, must_contain: str) -> None:
        print(f"[RUN] {label}")
        p = run(cmd, cwd)
        combined = p.stdout + p.stderr
        if p.returncode == 0:
            failures.append(f"{label}: unexpectedly succeeded")
            return
        if must_contain not in combined:
            failures.append(
                f"{label}: failed (exit {p.returncode}), but missing {must_contain!r}:\n{combined}"
            )
            return
        print(f"[OK]  {label} (failed as intended: {must_contain!r})")

    # 1. Root valid build & native executable
    expect_pass("Root `lake build`", ["lake", "build"], ROOT)
    expect_pass(
        "Native executable `proofcraft-cli`",
        ["lake", "exe", "proofcraft-cli"],
        ROOT,
        must_contain="sumUpTo 100 = 5050, triangleDiff 100 = 101",
    )

    # 2. Isolated negative/broken root demos
    expect_fail(
        "Omitted broken file (`UnsafeDemos/S04_OmittedBroken.lean`)",
        ["lake", "env", "lean", "UnsafeDemos/S04_OmittedBroken.lean"],
        ROOT,
        must_contain="Type mismatch",
    )
    expect_fail(
        "Heartbeat limit demo (`UnsafeDemos/S06_HeartbeatLimit.lean`)",
        ["lake", "env", "lean", "UnsafeDemos/S06_HeartbeatLimit.lean"],
        ROOT,
        must_contain="(deterministic) timeout",
    )

    # 3. AI task: broken draft fails, repaired solution succeeds
    expect_fail(
        "AI broken draft (`AITask/Attempt1_Broken.lean`)",
        ["lake", "env", "lean", "AITask/Attempt1_Broken.lean"],
        ROOT,
        must_contain="Application type mismatch",
    )
    expect_pass("AI repaired solution (`AITask.Solution`)", ["lake", "build", "AITask.Solution"], ROOT)

    # 4. Section 7: `lake check --json`
    ver_dir = ROOT / "demos" / "verification"
    ver_cases = [
        ("valid", "accepted", None, None),
        ("with_sorry", "failure", "check_axioms", "sorryAx"),
        ("with_axiom", "failure", "check_axioms", "cheating"),
        ("wrong_spec", "accepted", None, None),
    ]
    for name, expected_judgement, fail_step, err_substr in ver_cases:
        proj = ver_dir / name
        label = f"lake check ({name})"
        print(f"[RUN] {label}")
        try:
            p = run(["lake", "check", "--json", *extra_flags], proj)
            rep = parse_json_report(p, label)
            check_step_verdicts(rep, label, require_sandbox=require_sandbox)
            if rep.get("judgement") != expected_judgement:
                raise AssertionError(
                    f"{label}: expected judgement={expected_judgement!r}, got {rep.get('judgement')!r}"
                )
            if fail_step:
                step = rep["report"][fail_step]
                if step.get("judgement") != "failure":
                    raise AssertionError(f"{label}: expected {fail_step}=failure, got {step}")
                if err_substr and err_substr not in json.dumps(step):
                    raise AssertionError(f"{label}: expected {err_substr!r} in {fail_step}: {step}")
            print(f"[OK]  {label} -> {expected_judgement}")
        except Exception as exc:
            failures.append(str(exc))

    if not args.skip_paranoid:
        proj = ver_dir / "valid"
        label = "lake check --paranoid (valid)"
        print(f"[RUN] {label}")
        try:
            p = run(["lake", "check", "--paranoid", "--json", *extra_flags], proj)
            rep = parse_json_report(p, label)
            check_step_verdicts(rep, label, require_sandbox=require_sandbox)
            if rep.get("judgement") != "accepted":
                raise AssertionError(f"{label}: expected accepted, got {rep}")
            for kname, krep in rep["report"]["kernel_reports"].items():
                if krep.get("judgement") != "success":
                    raise AssertionError(f"{label}: kernel {kname} failed: {krep}")
            print(f"[OK]  {label} -> all kernels accepted")
        except Exception as exc:
            failures.append(str(exc))

    # 4b. Section 10: Targeted export and multi-kernel replay (`--from-export`)
    valid_proj = ver_dir / "valid"
    label = "Export & replay (`lake check --paranoid --from-export`)"
    print(f"[RUN] {label}")
    try:
        with tempfile.NamedTemporaryFile(suffix=".ndjson") as tmp:
            exp = run(
                [
                    "lake",
                    "env",
                    "leanexport",
                    "Valid",
                    "--",
                    "VerificationValid.add_zero_right",
                    "VerificationValid.classical_em_demo",
                ],
                valid_proj,
            )
            if exp.returncode != 0:
                raise RuntimeError(f"leanexport failed:\n{exp.stderr}")
            Path(tmp.name).write_text(exp.stdout)
            p = run(
                ["lake", "check", "--paranoid", f"--from-export={tmp.name}", "--json", *extra_flags],
                valid_proj,
            )
            rep = parse_json_report(p, label)
            check_step_verdicts(rep, label, require_sandbox=require_sandbox)
            if rep.get("judgement") != "accepted":
                raise AssertionError(f"{label}: expected accepted, got {rep}")
            for kname, krep in rep["report"]["kernel_reports"].items():
                if krep.get("judgement") != "success":
                    raise AssertionError(f"{label}: kernel {kname} failed: {krep}")
            print(f"[OK]  {label} -> all kernels accepted")
    except Exception as exc:
        failures.append(str(exc))

    # 5. Section 8: `lake comparator --json` from clean `.lake`
    comp_dir = ROOT / "demos" / "comparator"
    dot_lake = comp_dir / ".lake"
    if dot_lake.exists():
        shutil.rmtree(dot_lake)

    comp_cases = [
        ("comparator_a_correct.json", "accepted", None, None),
        ("comparator_b_sorry.json", "failure", "check_axioms", "sorryAx"),
        ("comparator_c_axiom.json", "failure", "check_axioms", "magic_even"),
        ("comparator_d_modified_statement.json", "failure", "compare_statements", "do not match"),
        ("comparator_e_modified_definition.json", "failure", "compare_statements", "IsEven"),
        ("comparator_f_defhole.json", "accepted", None, None),
    ]
    for cfg, expected_judgement, fail_step, err_substr in comp_cases:
        label = f"lake comparator ({cfg})"
        print(f"[RUN] {label}")
        try:
            p = run(["lake", "comparator", f"--config={cfg}", "--json", *extra_flags], comp_dir)
            rep = parse_json_report(p, label)
            check_step_verdicts(rep, label, require_sandbox=require_sandbox)
            if rep.get("judgement") != expected_judgement:
                raise AssertionError(
                    f"{label}: expected judgement={expected_judgement!r}, got {rep}"
                )
            if fail_step:
                step = rep["report"][fail_step]
                if step.get("judgement") != "failure":
                    raise AssertionError(f"{label}: expected {fail_step}=failure, got {step}")
                if err_substr and err_substr not in json.dumps(step):
                    raise AssertionError(f"{label}: expected {err_substr!r} in {fail_step}: {step}")
            print(f"[OK]  {label} -> {expected_judgement}")
        except Exception as exc:
            failures.append(str(exc))

    if not args.skip_paranoid:
        for cfg in ("comparator_a_correct.json", "comparator_f_defhole.json"):
            label = f"lake comparator --paranoid ({cfg})"
            print(f"[RUN] {label}")
            try:
                p = run(
                    ["lake", "comparator", f"--config={cfg}", "--paranoid", "--json", *extra_flags],
                    comp_dir,
                )
                rep = parse_json_report(p, label)
                check_step_verdicts(rep, label, require_sandbox=require_sandbox)
                if rep.get("judgement") != "accepted":
                    raise AssertionError(f"{label}: expected accepted, got {rep}")
                for kname, krep in rep["report"]["kernel_reports"].items():
                    if krep.get("judgement") != "success":
                        raise AssertionError(f"{label}: kernel {kname} failed: {krep}")
                print(f"[OK]  {label} -> all kernels accepted")
            except Exception as exc:
                failures.append(str(exc))

    if failures:
        print("\n=== FAILURES ===")
        for f in failures:
            print(f"- {f}")
        return 1

    print("\nAll verification checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
