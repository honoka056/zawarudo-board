# P3C1A Execution-Time Checklist (Responsibility-Separated)

**Rule ID:** P3C1A-SYNC-v1
**Checklist ID:** P3C1A-EXEC-CHECKLIST-v1
**Applies to Gate:** P3C1A-REAL-SYNC-APPROVAL-20260702-001
**Status:** ADOPTED FOR PLANNING — EXECUTION NOT AUTHORIZED
**Created:** 2026-07-02

All items must be completed in order. Any FAIL → consult the Failure Matrix in
`real-sync-execution-package.md`. Do not improvise.

## Roles

```text
Operator            = human owner of production; issues approval; runs command.
Reviewer            = validates evidence and gate state; decides GO/HOLD/NO-GO.
Approval Authority  = the Operator acting formally; approval must name the Gate ID.
Evidence Collector  = agent/Codex; read-only collection, hashing, archiving.
Executor            = Operator (per project workflow: Approval → Operator 執行 → Post Verification).
```

One person may hold multiple roles, but each checklist item is signed under
exactly one role.

## Stage 1 — Evidence Responsibility (Evidence Collector, read-only)

```text
[ ] E1. sha256sum of 5 baseline evidence files matches
        approval-validity-policy.md §1.                         (V1, V7)
[ ] E2. sha256sum of approved-real-sync-command.txt =
        7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d. (V8)
[ ] E3. Local recount: file count = 67.                         (V2)
[ ] E4. Local recount: total bytes = 80168019.                  (V3)
[ ] E5. Local latest mtime <= 2026-07-01 23:49:52Z.             (V4)
[ ] E6. NAS read-only presence check: 0 of 67 present.          (V5, V6)
[ ] E7. SSH transport test (BatchMode, reviewed key) succeeds.
[ ] E8. Results E1–E7 recorded with timestamp UTC in the Execution Record.
```

## Stage 2 — Reviewer Responsibility (Reviewer)

```text
[ ] R1. Stage 1 all PASS, evidence readable and internally consistent.
[ ] R2. Gate record real-sync-execution-approval-gate.md unmodified,
        status still READY — NOT YET APPROVED.
[ ] R3. Approval Validity conditions V1–V8 confirmed against Stage 1 output.
[ ] R4. No open HOLD / NO-GO condition exists anywhere in the chain.
[ ] R5. Reviewer records decision: GO / HOLD / NO-GO with reason + timestamp.
        (GO here = "ready to receive operator approval", not execution.)
```

## Stage 3 — Operator Responsibility (Operator, statements)

```text
[ ] O1. Operator states: no archive generation has occurred since dry-run,
        and none is expected during the execution window.           (I4)
[ ] O2. Operator states: no other production change is in flight that could
        touch archive/src (VPS or NAS) during the window.
[ ] O3. Operator confirms execution window (start expectation, who executes).
```

## Stage 4 — Approval Responsibility (Approval Authority)

```text
[ ] A1. Approval statement issued verbatim, naming:
        Gate ID P3C1A-REAL-SYNC-APPROVAL-20260702-001,
        command file approved-real-sync-command.txt,
        single-use scope (one attempt, 67 files, 80168019 bytes).
[ ] A2. Approval statement copied verbatim into the Execution Record.
[ ] A3. Validity re-confirmed: no invalidation event I1–I13 occurred between
        Stage 1 and A1. If time has passed, re-run E3–E6.
[ ] A4. Window clocks recorded: Clock A = Stage 1 timestamp; Clock B = A1
        timestamp (approval-validity-policy.md §7).
[ ] A5. Approval state recorded as UNUSED in the Execution Record
        (approval-validity-policy.md §8).
```

## Stage 5 — Execution Responsibility (Executor = Operator)

```text
[ ] X0. Window check immediately before invocation:
        Clock A <= 6h (else re-run E1–E7 + A3 re-confirmation first);
        Clock B <= 24h (else approval EXPIRED — stop, new Approval Review);
        same session as A1 (else EXPIRED).
        Invoking the command transitions approval UNUSED → CONSUMED.
[ ] X1. Execute the command from approved-real-sync-command.txt byte-identically
        (no --dry-run; no added flags; no shell modifications).
[ ] X2. Capture full stdout/stderr to
        rsync-real-sync-output.raw.txt (tee, no truncation).
[ ] X3. Capture exit code to rsync-real-sync-exit-code.txt.
[ ] X4. Do not re-run, retry, or extend the command on any anomaly.
        On anomaly: stop, preserve output, go to Failure Matrix.
[ ] X5. Expected: exit 0; exactly 67 itemized `<f+++++++++` lines;
        0 deletes; 0 directory metadata items; 0 unexpected paths.
[ ] X6. Immediately after exit: itemized filename set diff vs manifest = empty.
```

## Stage 6 — Post-Execution Evidence (Evidence Collector, read-only)

```text
[ ] P1. Execution Record completed from
        real-sync-execution-record.template.md.
[ ] P2. Post-sync verification evidence collected from
        post-sync-verification-evidence.template.md
        (NAS size/SHA256 for all 67; public URL sample; latency; logs).
[ ] P3. Fingerprint addendum collected.
[ ] P4. Rollback-boundary addendum completed and reviewed.
[ ] P5. All new evidence files hashed and recorded.
```

## Non-Negotiables

```text
- Skipping a stage invalidates the run (treat as failure, preserve evidence).
- Stage 5 must occur in the same session as Stage 4 (Validity V10/I13) and
  within window tiers W1–W3 (approval-validity-policy.md §7).
- Approval state lifecycle UNUSED → CONSUMED → ARCHIVED is mandatory record
  content (approval-validity-policy.md §8); a run without state records is an
  invalid run.
- Any FAIL at any stage: stop at the defined Stop Point; never "fix and continue".
```
