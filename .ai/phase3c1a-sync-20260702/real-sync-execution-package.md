# P3C1A Real Sync Execution Package

**Project:** Zawarudo Board archive storage migration
**Phase:** Phase 3C-1A
**Rule ID:** P3C1A-SYNC-v1
**Package ID:** P3C1A-EXEC-PACKAGE-v1
**Gate ID:** P3C1A-REAL-SYNC-APPROVAL-20260702-001
**Status:** PACKAGE PREPARED — EXECUTION NOT AUTHORIZED
**Created:** 2026-07-02 (Execution Engineering Planning session)

Self-contained package for the future approved execution. With this package,
the next session needs only: Execution Approval → Operator 執行 → Post
Verification.

## 1. Execution Metadata (to be filled at execution)

```text
Execution ID: P3C1A-REAL-SYNC-EXEC-<YYYYMMDD>-<NNN>
Command file: approved-real-sync-command.txt
Command SHA256: 7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d
Source: /srv/majeur/virtuelles/archive/src/
Destination: linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
Executor: Operator
Record template: real-sync-execution-record.template.md
```

## 2. Execution Checklist

Use `execution-time-checklist.md` (P3C1A-EXEC-CHECKLIST-v1), Stages 1–6,
responsibility-separated. No stage may be skipped.

Window and consumption constraints (approval-validity-policy.md §7–§8):

```text
- Approval is session-bound (W1) and hard-expires 24h after issuance (W3).
- If > 6h passed since the Stage 1 baseline check, re-run E1–E7 before
  invocation even if nothing changed (W2).
- Approval state: UNUSED → CONSUMED at command invocation (success or
  failure alike) → ARCHIVED after evidence is filed. One approval, one
  attempt. "Approved yesterday, executed today" is forbidden.
```

## 3. Expected Outcome (hard expectations, all must hold)

```text
Expected exit code:                0
Expected transfer count:           exactly 67 files
Expected transfer file bytes:      80168019 (sum of file sizes;
                                   verify via post-sync NAS sizes, NOT via
                                   rsync protocol "sent" bytes)
Expected itemized line form:       <f+++++++++\t<filename>\t<size>
Expected delete items:             0
Expected directory metadata items: 0
Expected overwrite items:          0
Expected unexpected-path items:    0
Expected filename set:             byte-identical to manifest column 1
Expected duration:                 minutes-scale for ~77 MiB; if transfer
                                   stalls > 10 minutes with no output, treat
                                   as F4 (SSH interruption) and abort once.
```

## 4. Expected Evidence (files to exist after the attempt)

```text
rsync-real-sync-output.raw.txt        (full stdout/stderr, tee'd)
rsync-real-sync-exit-code.txt         (single line)
real-sync-execution-record (filled from template)
post-sync-verification-evidence (filled from template)   [on SUCCESS]
failure post-state assessment          [on non-SUCCESS, see §6]
```

## 5. Abort Criteria (during execution)

Abort = single SIGINT (Ctrl-C once), then hands off keyboard. Never kill -9
first; never re-run immediately. Abort when:

```text
- Any itemized line shows a delete, a non-<f+++++++++ change on an existing
  file, or a path outside archive/src scope.
- Any src/src nested path appears.
- Output stalls > 10 minutes.
- Operator becomes aware of concurrent archive generation or any production
  change touching archive paths.
- Any credential/host-key warning appears.
```

After abort: approval is CONSUMED (Validity I9). Go to Failure Matrix F4.

## 6. Failure Matrix

Each scenario defines Stop Point / Required Evidence / Restart Point.
"HOLD" alone is never a complete response.

### F1. Pre-check drift (count ≠ 67, bytes ≠ 80168019, mtime beyond window)

```text
Stop Point:    before Stage 4 approval; execution never starts.
Evidence:      recount output (count/bytes/latest mtime), timestamp UTC,
               saved as failure-postcheck-<date>.txt.
Restart Point: Manifest collection → NAS pre-sync report → Dry-run →
               Real Sync Gate Review → Execution Approval Review.
Note:          new archive generation is the expected cause; the new files
               join the next manifest. Nothing is deleted.
```

### F2. Evidence hash mismatch (baseline files or command file)

```text
Stop Point:    immediately; no approval may be issued.
Evidence:      sha256sum output vs baseline table, file mtimes, `git`/backup
               copies if available.
Restart Point: tamper investigation first. If benign (e.g. accidental edit):
               restore/re-collect the artifact, restart from Dry-run.
               If not explainable: NO-GO posture; Phase 3C-1A strategy
               returns to design review.
```

### F3. SSH failure before execution (E7 fails)

```text
Stop Point:    before Stage 4; execution never starts.
Evidence:      full ssh stderr, timestamp, network context if known.
Restart Point: operator restores connectivity; re-run Stage 1 E3–E7 only
               (no chain restart if no drift); then Stage 2–4 continue.
```

### F4. SSH interruption / stall / abort mid-execution (exit ≠ 0, partial)

```text
Stop Point:    at interruption; no retry, no second invocation.
Evidence:      rsync-real-sync-output.raw.txt (as far as written),
               rsync-real-sync-exit-code.txt,
               post-state assessment (read-only):
                 - NAS presence count of the 67 filenames,
                 - NAS temp/partial artifacts: list `.*.??????` style
                   rsync temp files in destination dir,
                 - size+SHA256 of every filename now present on NAS.
Restart Point: approval CONSUMED. Completed files (size+SHA256 match) are
               accepted and left in place; rsync temp files are recorded but
               NOT deleted (deletion needs separate approval).
               Fresh dry-run against remaining state → Real Sync Gate Review
               (scope note: expected count = 67 − verified-complete) →
               new Execution Approval.
```

### F5. Exit code ≠ 0, transfer appeared complete

```text
Stop Point:    after exit; no re-run.
Evidence:      raw output + exit code; rsync man-page meaning of the exit
               code recorded; post-state NAS presence/size/SHA256 for all 67.
Restart Point: if post-state shows 67/67 verified complete → treat as
               SUCCESS-WITH-ANOMALY; reviewer decides whether post-sync
               verification may proceed or a fresh dry-run (expected: 0
               candidates) is required first — default is fresh dry-run.
               Otherwise → F4 path.
```

### F6. Transfer count mismatch (itemized lines ≠ 67 or set ≠ manifest)

```text
Stop Point:    after exit; no re-run.
Evidence:      diff(itemized filename set, manifest filename set), raw output.
Extra lines →  source drifted during execution (generation mid-run):
               extra files now on NAS are recorded as UNPLANNED_SYNCED in the
               post-state assessment; they are NOT deleted (NAS delete is
               forbidden); they must appear in the next manifest chain and be
               verified there.
Missing lines→ F4 partial-transfer path.
Restart Point: Manifest collection (full chain), carrying the post-state
               assessment as input evidence.
```

### F7. NAS same-name different-content discovered (any stage)

```text
Stop Point:    immediately, hard stop; never overwrite, never merge.
Evidence:      filename, local size/SHA256, NAS size/SHA256, discovery stage.
Restart Point: NO-GO. Phase 3C-1A strategy returns to design review with the
               conflict as a new input. --ignore-existing means an execution
               cannot have overwritten it; verify that in post-state.
```

### F8. Destination anomaly (path absent, src/src nesting, type change)

```text
Stop Point:    before execution if found in Stage 1; abort if found mid-run.
Evidence:      NAS read-only listing of destination parent, observed anomaly.
Restart Point: NAS pre-sync report → Dry-run → Real Sync Gate Review →
               Execution Approval. If NAS-side infrastructure changed,
               fingerprint comparison is additionally required.
```

### F9. Source drift discovered post-execution (new local files after run)

```text
Stop Point:    n/a for the completed attempt; blocks the NEXT stage only.
Evidence:      new recount (count/bytes/mtimes), diff vs manifest.
Restart Point: completed attempt's verification continues for its own 67-file
               scope; the new files start a fresh P3C1A-SYNC chain
               (manifest → …). Freeze Re-entry Review cannot convene while
               local files exist that are unverified on NAS.
```

## 7. Rollback Trigger

This package syncs new files to NAS with `--ignore-existing`; it modifies no
production configuration. Therefore:

```text
- There is no configuration rollback for this operation.
- File-level rollback (removing synced files from NAS) is FORBIDDEN without a
  separate approved plan (NAS delete is forbidden by P3C1A-SYNC-v1).
- The only rollback-adjacent trigger: F7 evidence that an existing NAS file
  was somehow altered (should be impossible with --ignore-existing) →
  immediate NO-GO + incident review; restore-from-NAS-backup decision is
  operator-level and out of P3C1A scope.
- P3C1-ROLLBACK-v2 (symlink restore) is unaffected by this package and
  remains governed by its own plan + the rollback-boundary addendum.
```

## 8. Post Verification Checklist (summary; full detail in template)

```text
[ ] 67/67 NAS presence, size match, SHA256 match (vs manifest).
[ ] Public URL sample of ≥1 synced file: HTTP 200 + X-Archive-Origin: nas
    via cache-busting request.
[ ] Latency sample recorded.
[ ] VPS + NAS logs reviewed for the window (MANUAL_REQUIRED path allowed,
    as in Phase 3C-1 precedent).
[ ] Local source untouched: still 67 files, 80168019 bytes.
[ ] Execution Record completed; all evidence hashed.
[ ] Fingerprint addendum + rollback-boundary addendum follow.
```

## 9. Authorization Statement

```text
Real sync authorized by this package: NO
cron/timer authorized: NO
Production/PHP/nginx/Docker/Cloudflare/NAS config change authorized: NO
Rollback / Cleanup / Freeze / Phase 3C-2 / Batch03 authorized: NO
```
