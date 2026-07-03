# P3C1A Real Sync Execution Record Template

**Rule ID:** P3C1A-SYNC-v1
**Status:** TEMPLATE — SYNC NOT EXECUTED

This template records a single execution attempt. It is not authorization.
One attempt = one record. Never edit a filled record; corrections via addenda.

## Execution Metadata

```text
Execution ID: P3C1A-REAL-SYNC-EXEC-<YYYYMMDD>-<NNN>
Gate ID: P3C1A-REAL-SYNC-APPROVAL-20260702-001
Approval statement (verbatim quote):
Approval timestamp UTC:
Operator:
Reviewer:
Evidence Collector:
Executor:
Execution start UTC:
Execution end UTC:
Command file: approved-real-sync-command.txt
Command file SHA256 at execution time:
```

## Stage 1 Pre-Check Results (E1–E8)

```text
E1 evidence baseline hashes: PASS/FAIL
E2 command file hash: PASS/FAIL
E3 local file count (= 67): PASS/FAIL, observed:
E4 local total bytes (= 80168019): PASS/FAIL, observed:
E5 latest mtime (<= 2026-07-01 23:49:52Z): PASS/FAIL, observed:
E6 NAS presence (0 of 67): PASS/FAIL, observed:
E7 SSH transport test: PASS/FAIL
Pre-check timestamp UTC:
```

## Stage 2–4 Governance Results

```text
R5 reviewer decision: GO / HOLD / NO-GO, timestamp UTC:
O1 operator no-generation statement: RECORDED / MISSING
O2 operator no-conflicting-change statement: RECORDED / MISSING
A1 approval statement: RECORDED / MISSING
A3 validity re-confirmation: PASS/FAIL
A4 Clock A (Stage 1 baseline check) timestamp UTC:
A4 Clock B (approval A1) timestamp UTC:
A5 approval state at issuance: UNUSED
```

## Execution Window Verification (policy §7)

```text
X0 window check timestamp UTC:
Clock A age at X1 (<= 6h, else E1–E7 re-run required): PASS/FAIL, observed:
E1–E7 re-run performed (if Clock A > 6h): YES/NO/N-A, timestamp UTC:
Clock B age at X1 (<= 24h, else EXPIRED): PASS/FAIL, observed:
Same session as A1: YES/NO
Window verdict: IN-WINDOW / EXPIRED
```

## Approval State Transitions (policy §8)

```text
UNUSED at:      <A1 timestamp UTC>            recorded by: Approval Authority
CONSUMED at:    <X1 invocation timestamp UTC> recorded by: Evidence Collector
ARCHIVED at:    <evidence-filed timestamp UTC> recorded by: Evidence Collector
(if terminal without execution)
EXPIRED / VOID / WITHDRAWN at:                 recorded by: Reviewer / Approval Authority
Terminal state:
```

## Execution Output

```text
Raw output file: rsync-real-sync-output.raw.txt
Raw output SHA256:
Exit code file: rsync-real-sync-exit-code.txt
Exit code:
Itemized <f+++++++++ line count (expected 67):
Delete items (expected 0):
Directory metadata items (expected 0):
Unexpected path items (expected 0):
Filename set diff vs manifest (expected empty):
```

## Attempt Outcome

```text
Outcome: SUCCESS / FAILED / INTERRUPTED / ABORTED
Approval state after attempt: CONSUMED (per policy §8 S1–S2, regardless of outcome)
Approval state after evidence filed: ARCHIVED
Failure Matrix scenario (if not SUCCESS): F<N>
Stop Point reached:
Post-state assessment file (if not SUCCESS):
```

## Immediate Post-Exit Confirmation

```text
No --delete used: YES/NO
No overwrite observed: YES/NO
No cron/timer created: YES/NO
No production/PHP/nginx/Docker/Cloudflare/NAS config change: YES/NO
Local source directory untouched (still 67 files): YES/NO
```

## Handoff

```text
Next required document: post-sync verification evidence (on SUCCESS)
                        or failure post-state assessment (on non-SUCCESS)
Freeze re-entry authorized by this record: NO
```
