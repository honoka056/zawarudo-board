# Phase 3C-1A Real Sync Execution Engineering Plan

**Project:** Zawarudo Board archive storage migration
**Phase:** Phase 3C-1A
**Rule ID:** P3C1A-SYNC-v1
**Plan ID:** P3C1A-EXEC-ENGINEERING-PLAN-v1
**Gate ID:** P3C1A-REAL-SYNC-APPROVAL-20260702-001
**Status:** PLANNING COMPLETE — EXECUTION NOT AUTHORIZED
**Created:** 2026-07-02 (Execution Engineering Planning session)

Planning-only document. This session executed no rsync, created no cron/timer,
and modified no production/PHP/nginx/Docker/Cloudflare/NAS state. All state
checks referenced here were read-only.

## A. Current Readiness Assessment

Freshness snapshot (read-only, this session):

```text
local source file count:   67          (= baseline)  PASS
local source total bytes:  80168019    (= baseline)  PASS
local latest mtime:        2026-07-01 23:49:52Z (within window)  PASS
evidence baseline hashes:  5/5 match approval-validity-policy.md §1  PASS
NAS destination:           reachable; 67/67 manifest files still MISSING  PASS
command reference:         approved-real-sync-command.txt created, SHA256
                           7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d
```

Gate chain state:

```text
Phase 3C-1A Design/Artifact Gate: PASS
P3C1A Dry Run Evidence:           PASS
Real Sync Gate Review:            PASS
Real Sync Execution Approval:     READY — NOT YET APPROVED
Real Sync Execution:              NOT_STARTED
Freeze Re-entry:                  HOLD
```

## B. Approval Validity

Formalized in `approval-validity-policy.md` (P3C1A-APPROVAL-VALIDITY-v1):

- Approval is anchored to explicit baseline values (count 67, bytes 80168019,
  mtime window, NAS missing 67 / mismatch 0 / conflict 0, five evidence
  hashes, command-file hash).
- 11 validity conditions V1–V11; 13 invalidation events I1–I13, each mapped
  to a required re-entry point (manifest / NAS report / dry-run / gate review
  / approval review / strategy review).
- Single-use rule: one approval = one execution attempt; any attempt
  (success, failure, interruption, abort) consumes it.
- Session-bound: approval expires at session end unless re-stated after
  re-running execution-time checks.
- Command shape drift is now mechanically detectable via the immutable
  command reference file hash.
- **Execution Window Validity** (policy §7, rev 1.1): dual clocks —
  Clock A (baseline check age) and Clock B (approval age). W1 same-session;
  W2 baseline re-check mandatory past 6h even if files unchanged; W3 hard
  expiry at 24h regardless of freshness ("approved yesterday, executed
  today" categorically forbidden); W4 window bounds execution start, not a
  running transfer.
- **Approval Consumption state machine** (policy §8, rev 1.1):
  UNUSED → CONSUMED (at command invocation, outcome-independent) → ARCHIVED
  (after evidence filed + hashed); terminal side-states EXPIRED / VOID /
  WITHDRAWN; no terminal state may return to UNUSED — reissue means a new
  approval document trail. Transitions recorded with timestamp + role.

## C. Execution-time Governance

Formalized in `execution-time-checklist.md` (P3C1A-EXEC-CHECKLIST-v1),
six stages with responsibility separation:

```text
Stage 1  Evidence Responsibility   (Evidence Collector, read-only, E1–E8)
Stage 2  Reviewer Responsibility   (Reviewer, R1–R5)
Stage 3  Operator Responsibility   (Operator statements, O1–O3)
Stage 4  Approval Responsibility   (Approval Authority, A1–A3)
Stage 5  Execution Responsibility  (Executor = Operator, X1–X6)
Stage 6  Post-Execution Evidence   (Evidence Collector, P1–P5)
```

Each item is signed under exactly one role. Skipping a stage invalidates the
run. Stage 5 must occur in the same session as Stage 4.

## D. Execution Workflow

Packaged in `real-sync-execution-package.md` (P3C1A-EXEC-PACKAGE-v1).
The next session's minimal path:

```text
1. Stage 1 read-only checks (E1–E8)                    ~ minutes
2. Stage 2 reviewer confirmation (R1–R5)
3. Stage 3 operator statements (O1–O3)
4. Stage 4 approval, verbatim, naming the Gate ID (A1–A3)
5. Stage 5 operator executes approved-real-sync-command.txt once,
   tee output → rsync-real-sync-output.raw.txt,
   exit code → rsync-real-sync-exit-code.txt
6. Immediate output validation (X5–X6: exit 0, 67 lines, set diff empty)
7. Stage 6 post verification (P1–P5) using the existing templates
```

Hard expectations: exit 0; exactly 67 `<f+++++++++` lines; 0 delete /
0 dir-metadata / 0 unexpected paths; filename set identical to manifest;
transfer bytes verified via post-sync NAS sizes (80168019 total), not via
rsync protocol counters.

## E. Failure Workflow

Failure Matrix F1–F9 in `real-sync-execution-package.md` §6. Every scenario
defines Stop Point / Required Evidence / Restart Point (never bare HOLD):

```text
F1 pre-check drift            → stop pre-approval; recount evidence; restart full chain
F2 evidence hash mismatch     → stop; tamper investigation; dry-run or NO-GO
F3 SSH failure pre-execution  → stop pre-approval; re-run E3–E7 after fix
F4 SSH interruption / abort   → no retry; post-state assessment (presence,
                                temp files, SHA256); approval consumed;
                                fresh dry-run → gate review → new approval
F5 exit ≠ 0, looks complete   → post-state 67/67 check; default fresh dry-run
F6 transfer count mismatch    → set diff; extra files = UNPLANNED_SYNCED
                                (recorded, never deleted); full chain restart
F7 same-name different content→ hard NO-GO; strategy returns to design review
F8 destination anomaly        → NAS report → dry-run → gate review; fingerprint
                                comparison if NAS infra changed
F9 post-execution source drift→ current scope verification continues; new
                                files start a fresh chain; Freeze blocked
```

Abort protocol: single SIGINT, preserve output, hands off; abort criteria
enumerated in package §5. Rollback trigger analysis in package §7 (no config
rollback exists for this operation; NAS delete remains forbidden).

## F. Evidence Chain

Chain audit result — before this session two links had no template; both are
now created:

```text
Pre-execution   manifest.tsv / nas-pre-sync-report.tsv / dry-run evidence
                + baseline hashes (approval-validity-policy.md §1)      COMPLETE
Approval        gate record + review plan + verbatim approval statement
                (recorded into Execution Record)                        COMPLETE
Execution       real-sync-execution-record.template.md  [NEW]
                + rsync-real-sync-output.raw.txt / -exit-code.txt
                naming convention fixed                                 COMPLETE
Post Verify     post-sync-verification-evidence.template.md (existing)  COMPLETE
Fingerprint     fingerprint-addendum.template.md (existing)             COMPLETE
Rollback bound. rollback-boundary-addendum.template.md (existing;
                option selection deferred to its review)                COMPLETE
Freeze Re-entry freeze-reentry-review.template.md  [NEW]
                (chain-input checklist + new-output-during-Freeze rule) COMPLETE
```

The chain is now closed end-to-end: every stage has a defined artifact, a
defined producer role, and hash-based integrity anchoring.

## G. Remaining Risks

```text
R1. Archive generation drift (primary). Any new generation voids approval
    (I4). Mitigated by E3–E5 recheck + O1 operator statement + F1/F6/F9
    handling. Cannot be eliminated while the writer path is unchanged.
R2. Writer path technical debt. P3C1A-SYNC-v1 is containment, not a fix;
    every future generation event re-creates the sync need. Deferred to a
    Phase 3C-2-or-later design item (not authorized).
R3. Mid-transfer interruption leaves rsync temp files on NAS; they cannot be
    deleted under current rules (F4 records them; deletion needs separate
    approval). Accepted as evidence-preserving posture.
R4. VPS/NAS log access may again be MANUAL_REQUIRED for post verification
    (Phase 3C-1 precedent). Accepted; operator manual evidence path exists.
R5. Freeze-window new-output handling rule is defined as a template choice,
    not yet selected. Must be decided at Freeze Re-entry Review.
R6. Operator single-point availability: Stages 3–5 are operator-only.
```

## H. Execution Readiness Score

Scoring model: 10 weighted components, engineering-side vs operator-side.

```text
Component                              Weight  State                    Score
1. Evidence freshness                    10    verified this session      10
2. Evidence integrity (hash anchoring)   10    baselines + command hash   10
3. Command shape immutability            10    reference file + SHA256    10
4. Approval validity governance          10    policy adopted             10
5. Responsibility-separated checklist    10    adopted                    10
6. Execution package completeness        10    package prepared           10
7. Failure workflow depth                10    F1–F9 with stop/evidence/
                                               restart                    10
8. Evidence chain closure                10    2 gaps filled, end-to-end  10
9. Operator statements (O1–O3)            5    obtainable only at
                                               execution time              0
10. Execution approval (A1–A3)            5    not yet issued              0

Engineering readiness:  90 / 90  (100% of engineering-side items)
Overall readiness:      90 / 100 (remaining 10 = operator-only, by design)
```

## I. READY_FOR_EXECUTION Determination

```text
READY_FOR_EXECUTION: NO — by definition, not by deficiency.

Achieved state:      READY_FOR_EXECUTION_APPROVAL (confirmed, strengthened)
Engineering side:    COMPLETE — no further engineering work is required
                     before approval.
Missing items:       exclusively operator-side and intentionally so:
                     O1–O3 statements, A1–A3 approval, X1–X6 execution.

The next session can therefore run exactly the intended minimal path:
    Execution Approval → Operator 執行 → Post Verification
using real-sync-execution-package.md as the single entry document.
```

## Artifact Index (this session's outputs)

```text
approved-real-sync-command.txt              immutable command reference (hashed)
approval-validity-policy.md                 P3C1A-APPROVAL-VALIDITY-v1
execution-time-checklist.md                 P3C1A-EXEC-CHECKLIST-v1
real-sync-execution-package.md              P3C1A-EXEC-PACKAGE-v1 (entry document)
real-sync-execution-record.template.md      execution evidence template [chain gap 1]
freeze-reentry-review.template.md           freeze re-entry template   [chain gap 2]
EXECUTION_ENGINEERING_PLAN.md               this document
```

Reviewed artifacts (gate, runbook, dry-run evidence) were intentionally NOT
modified, to preserve the immutability of already-reviewed evidence. New
governance layers reference them instead of editing them.

## Authorization Statement

```text
Real sync authorized by this plan: NO
Freeze re-entry authorized: NO
Phase 3C-2 authorized: NO
Batch03 authorized: NO
```
