# Phase 3C-1A Real Sync Execution Approval Review Plan

**Project:** Zawarudo Board archive storage migration
**Phase:** Phase 3C-1A
**Rule ID:** P3C1A-SYNC-v1
**Gate ID:** P3C1A-REAL-SYNC-APPROVAL-20260702-001
**Plan ID:** P3C1A-REAL-SYNC-APPROVAL-REVIEW-PLAN-20260702-001
**Status:** PLAN — REVIEW NOT YET CONVENED — EXECUTION NOT AUTHORIZED
**Created:** 2026-07-02 (Resume Review session)

This document is a plan for conducting the Real Sync Execution Approval Review.
It does not authorize real sync execution, and its acceptance does not by itself
constitute execution approval.

## Resume Review Freshness Snapshot (2026-07-02, read-only)

Collected during this planning session, read-only, no writes performed:

```text
local source file count: 67 (matches gate)
local source total bytes: 80168019 (matches gate)
local latest mtime: 2026-07-01 23:49:52Z (unchanged; no new archive generation observed)
NAS destination dir: EXISTS, reachable via read-only SSH
manifest filenames present on NAS: 0 of 67 (all 67 still MISSING)
evidence files: present and internally consistent (manifest rows = 67, total = 80168019)
```

Evidence baseline SHA256 recorded at this session (previous gate said
"unchanged" without recording baselines — this closes that gap):

```text
c7c98f2877a1b670d9055de04c599a46fefeac573563a1fdbde674a6339fea28  local-new-archive-files-source-manifest.tsv
a10415b6cb62fd342d9d590788d8a1f810fa7e601baf5757554fe929f095112f  nas-pre-sync-missing-report.tsv
44c0c0baa5a600219ce6f9a14341a8943416564a12cbee0491303f0cbeaa8468  dry-run-evidence.md
0b4f9ad02c1d08777d7578e9e04b3dcf4966838f121aaa4121a192b4ed3e9bd5  rsync-dry-run-omit-dir-times-output.raw.txt
9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa  rsync-dry-run-omit-dir-times-exit-code.txt
```

## 1. Review Scope

The Real Sync Execution Approval Review decides exactly one question:

```text
May the reviewed refined P3C1A-SYNC-v1 rsync command be executed once,
manually, against the reviewed 67-file scope?
```

In scope:

- Revalidating the execution-time checklist immediately before approval.
- Confirming evidence freshness (local source, NAS destination, evidence hashes).
- Obtaining the operator's explicit execution approval statement.
- Defining the exact execution record requirements.

Out of scope (each requires its own later gate):

- Real sync execution itself (happens only after this review returns GO
  and the operator issues the execution instruction).
- Post-sync verification, fingerprint addendum, rollback-boundary addendum.
- Freeze re-entry review.
- PHP writer path changes, cleanup, rollback, cron/timer, Phase 3C-2, Batch03.
- Any production/PHP/nginx/Docker/Cloudflare/NAS configuration change.

## 2. Review Checklist

All items must PASS at review time:

```text
[ ] A. Gate record intact: real-sync-execution-approval-gate.md unmodified,
      status still READY — NOT YET APPROVED.
[ ] B. Evidence hashes match the baseline SHA256 list in this plan.
[ ] C. Local source file count = 67 (read-only recount at review time).
[ ] D. Local source total bytes = 80168019 (read-only recount at review time).
[ ] E. Local source latest mtime still within 2026-07-01 23:49:51Z–23:49:52Z
      (no new archive generation).
[ ] F. NAS destination reachable via the reviewed SSH transport (read-only).
[ ] G. All 67 manifest filenames still MISSING on NAS (0 present).
[ ] H. No same-name NAS mismatch / type conflict (re-derived if any filename
      is found present).
[ ] I. Command to be executed is byte-identical to the reviewed refined
      command (with --omit-dir-times, without --dry-run), no flag additions.
[ ] J. Operator explicitly confirms no archive generation has occurred since
      dry-run (operator statement, not inferred).
[ ] K. Operator explicitly approves execution in a separate instruction that
      names the Gate ID P3C1A-REAL-SYNC-APPROVAL-20260702-001.
```

## 3. Review Boundary

- The review may only APPROVE, HOLD, or NO-GO. It may not modify the command,
  scope, paths, or flags. Any desired change forces a restart of the chain
  (manifest → NAS report → dry-run → Real Sync Gate Review → this review).
- Checklist items A–H are verifiable read-only by the reviewer/agent.
  Items J and K are operator-only and cannot be satisfied by inference,
  file reading, or prior conversation.
- Approval covers exactly one execution attempt. If the execution attempt
  fails or is interrupted, approval is consumed; re-execution requires a new
  freshness revalidation (at minimum items C–H) and a new operator approval.
- Approval expires if not executed within the same operational session, or if
  any archive generation occurs before execution.

## 4. Evidence Requirements

Required as review inputs (already collected):

```text
local-new-archive-files-source-manifest.tsv   (67 rows, SHA256 per file)
nas-pre-sync-missing-report.tsv               (67 MISSING, 0 mismatch, 0 type conflict)
dry-run-evidence.md                           (refined dry-run PASS record)
rsync-dry-run-omit-dir-times-output.raw.txt   (67 <f+++++++++ lines)
rsync-dry-run-omit-dir-times-exit-code.txt    (0)
real-sync-execution-approval-gate.md          (gate record)
```

Required as review outputs (to be produced by the review session):

```text
- Review record: checklist A–K results, reviewer identity, timestamp UTC.
- Decision record: GO / HOLD / NO-GO with reason.
- If GO: operator approval statement quoted verbatim, execution window stated.
```

Required post-execution (later, only if executed):

```text
- Real rsync raw output + exit code (itemized, saved verbatim).
- post-sync-verification-evidence (from template): NAS-side count/size/SHA256
  for all 67 files; public URL sample with X-Archive-Origin: nas expectation
  re-tested where applicable.
- fingerprint addendum (from template).
- rollback-boundary addendum (from template).
```

## 5. Execution-Time Checks

To be run immediately before the approved command, in the same session as
approval, all read-only:

```text
1. Recount local source: find .../archive/src -maxdepth 1 -type f | wc -l  → must be 67.
2. Recount local bytes: sum of file sizes → must be 80168019.
3. Latest local mtime → must be ≤ 2026-07-01 23:49:52Z.
4. sha256sum of the five evidence files → must match baseline in this plan.
5. NAS read-only presence check of the 67 filenames → must be 0 present.
6. SSH transport test (BatchMode) → must succeed non-interactively.
7. Operator restates approval after checks 1–6 pass.
```

During execution:

```text
8. Save full itemized output and exit code to the evidence directory.
9. Expected outcome: exit code 0; exactly 67 <f+++++++++ lines; 0 deletes;
   0 directory metadata items; 0 unexpected paths.
```

## 6. Failure Criteria

Any of the following forces HOLD (execution stops or is not started):

```text
- Any execution-time check 1–6 fails or cannot be completed.
- Local file count ≠ 67 or bytes ≠ 80168019 (new archive generation → restart chain).
- Any manifest filename found present on NAS before sync (re-derive mismatch report).
- Any evidence hash differs from baseline.
- SSH fails, NAS unreachable, or destination path missing.
- Real rsync exit code ≠ 0.
- Real rsync transfers ≠ 67 files, lists any delete, any overwrite,
  any directory metadata item, or any src/src nesting.
- Post-sync SHA256 mismatch on any of the 67 files.
- Archive-origin errors appear in reachable logs during verification.
```

NO-GO (not merely HOLD) if:

```text
- Evidence of intentional tampering with evidence files.
- NAS destination contains a same-name file with different content
  (hard blocker per P3C1A-SYNC-v1; never overwrite or merge).
- Operator withdraws approval.
```

HOLD restart path (unchanged from gate):

```text
Manifest → NAS pre-sync report → Dry-run → Real Sync Gate Review
→ Real Sync Execution Approval Review
```

## 7. Exit Criteria

The Real Sync Execution Approval Review is complete when:

```text
- Checklist A–K each has an explicit PASS/FAIL result recorded.
- A single decision GO / HOLD / NO-GO is recorded with reviewer + timestamp.
- If GO: operator approval statement recorded verbatim; execution may proceed
  in the same session under Section 5.
- If HOLD/NO-GO: blocking items listed; restart path stated; no execution.
```

Phase 3C-1A itself is complete only after (all later steps, not this review):

```text
executed sync PASS → post-sync verification PASS → fingerprint addendum
→ rollback-boundary addendum → Freeze re-entry review
```

## 8. GO / HOLD / NO-GO Determination

```text
GO:    All checklist items A–K PASS, including explicit operator approval (K).
       Authorizes exactly one execution of the reviewed refined command.

HOLD:  Any item A–J fails, or freshness cannot be established, or execution-time
       checks fail. Restart per the HOLD restart path. No execution.

NO-GO: Tampering, same-name different-content NAS conflict, or operator
       withdrawal. Phase 3C-1A strategy itself returns to design review.
```

## 9. Improvement Suggestions (non-blocking)

1. **Baseline hashes now recorded.** The gate checklist required "SHA256
   unchanged" but no baseline was ever written down. This plan records them
   (see snapshot section). Suggest future gates always embed baseline hashes
   at gate creation time.
2. **Runbook**: add an explicit "approval consumed on first execution attempt"
   rule (adopted in Section 3 of this plan) to P3C1A-SYNC-v1 v2 if the rule
   is ever reused.
3. **Evidence**: post-sync verification template should require the real rsync
   raw output + exit code files by name, mirroring the dry-run evidence naming
   (`rsync-real-sync-output.raw.txt`, `rsync-real-sync-exit-code.txt`).
4. **Writer path follow-up** remains open technical debt: production archive
   generation still writes to VPS local `archive/src`. P3C1A-SYNC-v1 is a
   containment rule, not a fix. A Phase 3C-2 (or later) design item should
   decide whether the writer path moves to NAS-aware output or a scheduled
   gated sync. Not authorized now.

## Authorization Statement

```text
Real sync authorized by this plan: NO
Freeze re-entry authorized by this plan: NO
Phase 3C-2 authorized by this plan: NO
Batch03 authorized by this plan: NO
```

## Addendum — Execution Engineering Planning (2026-07-02, later session)

The Execution Engineering Planning session formalized and superseded parts of
this plan with dedicated governance artifacts. Where this plan and the newer
artifacts differ, the newer artifacts control:

```text
approval-validity-policy.md        formal validity/invalidation rules (V1–V11, I1–I13);
                                   supersedes §3 Review Boundary validity wording.
execution-time-checklist.md        responsibility-separated 6-stage checklist;
                                   supersedes §2 checklist A–K and §5 checks 1–9.
real-sync-execution-package.md     execution entry document; failure matrix F1–F9
                                   supersedes §6 Failure Criteria.
real-sync-execution-record.template.md   execution evidence template (new chain link).
freeze-reentry-review.template.md        freeze re-entry template (new chain link).
approved-real-sync-command.txt     immutable command reference, SHA256
                                   7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d.
EXECUTION_ENGINEERING_PLAN.md      master plan, sections A–I.
```

Improvement suggestions §9.1–9.3 of this plan are now implemented by the
artifacts above. §9.4 (writer path debt) remains open and deferred.
