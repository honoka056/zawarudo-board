# P3C1A Approval Validity Policy

**Project:** Zawarudo Board archive storage migration
**Phase:** Phase 3C-1A
**Rule ID:** P3C1A-SYNC-v1
**Policy ID:** P3C1A-APPROVAL-VALIDITY-v1
**Revision:** 1.1 (adds §7 Execution Window Validity, §8 Approval Consumption)
**Applies to Gate:** P3C1A-REAL-SYNC-APPROVAL-20260702-001
**Status:** ADOPTED FOR PLANNING — EXECUTION NOT AUTHORIZED
**Created:** 2026-07-02 (Execution Engineering Planning session)
**Revised:** 2026-07-02 (reviewer feedback: time-based validity + consumption state machine)

This policy defines when a Real Sync Execution Approval remains valid and when
it is invalidated. It does not grant approval.

## 1. Approval Anchor

An Execution Approval is anchored to ALL of the following baseline values.
The approval is a statement about exactly this state, nothing else:

```text
source_file_count            = 67
source_total_bytes           = 80168019
source_mtime_window_utc      = 2026-07-01 23:49:51Z .. 23:49:52Z
nas_missing_count            = 67
nas_mismatch_count           = 0
nas_type_conflict_count      = 0
command_shape_sha256         = 7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d
                               (approved-real-sync-command.txt)
evidence_baseline_sha256:
  c7c98f2877a1b670d9055de04c599a46fefeac573563a1fdbde674a6339fea28  local-new-archive-files-source-manifest.tsv
  a10415b6cb62fd342d9d590788d8a1f810fa7e601baf5757554fe929f095112f  nas-pre-sync-missing-report.tsv
  44c0c0baa5a600219ce6f9a14341a8943416564a12cbee0491303f0cbeaa8468  dry-run-evidence.md
  0b4f9ad02c1d08777d7578e9e04b3dcf4966838f121aaa4121a192b4ed3e9bd5  rsync-dry-run-omit-dir-times-output.raw.txt
  9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa  rsync-dry-run-omit-dir-times-exit-code.txt
```

## 2. Validity Conditions

An issued Execution Approval REMAINS VALID only while all of the following hold:

```text
V1. Source manifest SHA256 unchanged (file-level baseline above).
V2. Source file count still exactly 67.
V3. Source total bytes still exactly 80168019.
V4. Source latest mtime still <= 2026-07-01 23:49:52Z
    (no new archive generation).
V5. All 67 manifest filenames still MISSING on NAS destination.
V6. NAS mismatch count still 0 and type conflict count still 0.
V7. Dry-run evidence files unchanged (baseline hashes above).
V8. Command to be executed is byte-identical to
    approved-real-sync-command.txt (SHA256 above).
V9. Approval has not been consumed (zero prior execution attempts).
V10. Approval was given in the current operational session, OR was explicitly
     re-stated by the operator in the current session after re-running the
     execution-time checks.
V11. Operator has not withdrawn approval.
```

## 3. Invalidation Events → Required Re-entry Point

Any single event below invalidates the approval immediately. The table defines
the minimum restart point (later stages implicitly included):

| # | Event | Approval | Re-entry point |
|---|---|---|---|
| I1 | Source manifest content/SHA256 changes | VOID | Manifest collection |
| I2 | Source file count ≠ 67 | VOID | Manifest collection |
| I3 | Source total bytes ≠ 80168019 | VOID | Manifest collection |
| I4 | New archive generation observed (mtime beyond window, or operator reports generation) | VOID | Manifest collection |
| I5 | Any manifest filename found present on NAS | VOID | NAS pre-sync report |
| I6 | NAS mismatch or type conflict count > 0 | VOID (NO-GO posture) | Strategy review (never overwrite) |
| I7 | Dry-run baseline evidence changed / hash mismatch | VOID | Dry-run (after tamper investigation) |
| I8 | Command shape changes in any byte (flags, paths, SSH options) | VOID | Real Sync Gate Review |
| I9 | Execution attempt started (success OR failure) | CONSUMED | Per failure matrix in Execution Package; success → Post Verification |
| I10 | SSH transport identity/host/key change | VOID | Real Sync Gate Review |
| I11 | NAS destination path absent, replaced, or type-changed | VOID | NAS pre-sync report |
| I12 | Operator withdraws approval | VOID | Real Sync Execution Approval Review |
| I13 | Session ends without execution | EXPIRED | Execution-time checks re-run + operator re-statement (V10) |

## 4. Single-Use Rule

Formalized as the state machine in §8 (Approval Consumption); summary:

```text
One approval authorizes exactly one execution attempt of the approved command.
An interrupted, failed, or partial attempt consumes the approval.
Re-execution after any attempt requires:
  - post-state read-only assessment (see Execution Package failure matrix),
  - a fresh dry-run against the new state,
  - a new Real Sync Gate Review entry (may be lightweight if scope shrank only
    by successfully transferred files),
  - a new explicit operator approval.
```

## 5. Verification Ownership

```text
V1–V8 are mechanically verifiable read-only (Reviewer/Agent responsibility).
V9–V11 are procedural facts (Approval Authority responsibility).
I4 additionally requires an operator statement: mtime observation alone is
necessary but not sufficient to prove "no generation since dry-run".
```

## 7. Execution Window Validity

Content anchoring (§1–§3) is necessary but not sufficient: an approval is also
time-bound. Two clocks run independently:

```text
Clock A (baseline age):  starts at the completed Stage 1 read-only baseline
                         check (E1–E8 timestamp).
Clock B (approval age):  starts at the operator approval statement (A1
                         timestamp).
```

Window tiers:

```text
W1. Same-session rule (restates V10):
    Execution (Stage 5 X1) must start in the same operational session as the
    approval (A1). Session end without execution → approval EXPIRED.

W2. Baseline re-check rule — 6 hours:
    If Clock A exceeds 6 hours before X1 starts, the Stage 1 read-only
    baseline check (E1–E7) MUST be re-run and re-recorded, even if the same
    session is still open and even if no change is suspected. The approval
    then requires operator re-statement (A3 re-confirmation) against the
    fresh baseline. Files being provably unchanged does not waive this.

W3. Hard expiry — 24 hours:
    If Clock B exceeds 24 hours before X1 starts, the approval transitions
    to EXPIRED automatically, regardless of session state, baseline
    freshness, or file immutability. A new Real Sync Execution Approval
    Review must be convened. "Approved yesterday, executed today" is
    categorically forbidden.

W4. In-flight boundary:
    The window covers execution START. An execution that starts inside the
    window runs to its natural end (or abort) under the Failure Matrix; the
    window does not cut a running transfer.
```

Timestamps for both clocks are recorded in the Execution Record. Absent
timestamps = window unverifiable = treat as EXPIRED.

## 8. Approval Consumption (State Machine)

Every Execution Approval carries an explicit state. The state is recorded in
the Execution Record (and, if terminal without execution, in a gate addendum).

```text
                        ┌──────────┐
                        │  UNUSED  │   issued by A1; the only state from
                        └────┬─────┘   which execution may start
        ┌──────────┬─────────┼──────────────┐
        │          │         │              │
        ▼          ▼         ▼              ▼
    EXPIRED      VOID    WITHDRAWN      CONSUMED
   (W1/W3 or   (I1–I11)    (I12)     (X1 command invoked —
    I13)                              success, failure,
        │          │         │        interruption, abort alike)
        │          │         │              │
        ▼          ▼         ▼              ▼
        └──────── terminal ──────┘      ┌──────────┐
                                        │ ARCHIVED │  after Execution Record
                                        └──────────┘  + output evidence filed
                                                      and hashed (P1 or
                                                      failure post-state
                                                      assessment)
```

Transition rules:

```text
S1. UNUSED → CONSUMED occurs at the moment the approved command is invoked
    (Stage 5 X1), not at completion. A command that starts and dies one
    second later has still consumed the approval.
S2. CONSUMED is reached exactly once per approval: one approval = one
    execution attempt, success or failure alike. Re-execution always
    requires a NEW approval (new A1, new state UNUSED), preceded by the
    re-entry point demanded by the Failure Matrix.
S3. CONSUMED → ARCHIVED requires: Execution Record filled, raw output +
    exit code files saved and SHA256-hashed, and (on non-success) the
    failure post-state assessment filed. ARCHIVED is terminal.
S4. EXPIRED / VOID / WITHDRAWN are terminal. No terminal state can return
    to UNUSED. Reissue = new approval document trail, never state rollback.
S5. State transitions are recorded with timestamp UTC and the recording
    role (Evidence Collector for CONSUMED/ARCHIVED; Approval Authority for
    WITHDRAWN; Reviewer for EXPIRED/VOID determinations).
```

## 9. Authorization Statement

```text
Real sync authorized by this policy: NO
This policy defines validity only; approval itself must be issued separately
by the operator, naming Gate ID P3C1A-REAL-SYNC-APPROVAL-20260702-001.
```
