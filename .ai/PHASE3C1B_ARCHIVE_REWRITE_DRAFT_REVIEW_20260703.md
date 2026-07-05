# Phase 3C-1B Archive Rewrite Draft Review

**Project:** Zawarudo Board archive storage migration  
**Review ID:** P3C1B-ARCHIVE-REWRITE-DRAFT-REVIEW-20260703-001  
**Reviewed file:** `/home/linne056/codex-test/archive_rewrite_phase3c1b_draft.php`  
**Reviewed UTC:** 2026-07-03T14:14:04Z  
**Status:** REVIEWED - INCLUDE IN PLANNING AFTER REQUIRED FIXES  

## Scope

This review evaluates whether the draft rewrite can be incorporated into the
Phase 3C-1B construction plan.

This review did not modify production, run dry-run/rsync, touch NAS/nginx/Docker,
enter approval, or perform cutover.

## Basic Checks

```text
File length: 785 lines
php -l: PASS
```

## Fit With Phase 3C-1B

The draft is directionally aligned with the Phase 3C-1B C1 milestone:

```text
C1. Verified Publish Flow on the existing/local writer boundary.
```

Positive alignment:

```text
- Keeps existing public Archive method names.
- Moves archive artifact build into a descriptor-like flow.
- Separates artifact build, publish, verify, cleanup, and DB insert.
- Removes silent @file_put_contents / @copy from the main archiveThread path.
- Inserts archive DB row only after publish + verify pass.
- Keeps filesystem backend for now, which matches the "Verified Publish Flow
  first, NAS backend later" strategy.
```

## Key Improvements In Draft

### 1. Archive row is delayed until after artifact publish and verify

```text
archiveThread()
  buildArchiveArtifact()
  publishArchiveArtifact()
  verifyArchiveArtifact()
  insertArchiveRow()
```

This directly addresses the original flaw where DB insertion could happen after
silent best-effort archive writes.

### 2. Publish boundary exists

```text
publishArchiveArtifact($artifact)
```

This is a useful future insertion point for staging or NAS publish logic.

### 3. Strict local helpers replace suppressed writes

```text
readFileStrict()
writeFileStrict()
copyFileStrict()
```

These are suitable seeds for C1, provided their verification and error behavior
are tightened before implementation.

## Blocking Issues Before Construction

### B1. Callers still ignore `archiveThread()` failure

The draft makes `archiveThread()` return `false` on publish/verify failure.
However, existing callers delete the live thread after calling archiveThread():

```text
clean():
  Archive::archiveThread(...)
  deletePostPermanent(...)

mod_archive_thread():
  Archive::archiveThread(...)
  mod_delete(...)
```

If callers are not changed, returning `false` does not prevent live-thread
deletion. This is the main blocker.

Required fix:

```text
All callers that delete or move the live thread must require strict success:

if (Archive::archiveThread($id) !== true) {
    stop; do not delete live thread;
}
```

### B2. This is direct publish, not staging yet

The draft writes to final archive paths through temp files and rename. That is
better than the original code, but it is not yet local staging + verified
publish.

Required fix:

```text
Add explicit staging bundle concept or rename this milestone as C1a:
  Strict direct local publish boundary

Then follow with C1b:
  Local staging + verified publish
```

### B3. Cleanup may delete pre-existing destination artifacts

`cleanupPartialArchiveArtifact()` deletes intended destination paths. If a
destination file existed before the attempt, cleanup could remove existing
valid archive artifacts.

Required fix:

```text
Track created files vs pre-existing files.
Only clean files created by the current attempt.
Never delete pre-existing archive artifacts during failure cleanup.
```

### B4. Verification is v0 and too weak for final C1

Current verification checks readability and size for copied files. It does not
confirm content hash for writes/copies, does not verify expected artifact count,
and does not produce evidence.

Required fix:

```text
Add per-thread manifest:
  path, type, size, sha256, source path, destination path

Verify:
  all expected artifacts exist
  all sizes match
  sha256 matches for generated and copied artifacts
  no unexpected partial temp files remain
```

### B5. `writeFileStrict()` does not check byte count

`file_put_contents()` return value is checked for `false`, but not compared
with expected content length.

Required fix:

```text
Require written bytes === strlen(content) before rename.
```

### B6. Failed auto-feature remains ambiguous

`archiveThread()` calls `featureThread()` after inserting the archive row, but
does not check whether featureThread succeeded. This preserves a pre-existing
weakness.

Required decision:

```text
Either:
  auto-feature failure does not invalidate archive success,
or:
  auto-feature is part of the success contract and must be verified/rolled back.
```

For C1, recommended scope:

```text
Archive success should not depend on auto-feature success.
Log or surface auto-feature failure separately.
```

### B7. `deleteFeatured()` query remains unsafe / legacy-shaped

The draft preserves the broad query:

```text
SELECT `id`, `files`, `lifetime`
FROM archive_<board>
WHERE `featured` = 1 OR `mod_archived` = 1
```

It does not filter by requested thread id before selecting the row.

Required decision:

```text
Fix in a separate featured/mod_archive hardening task, or explicitly scope
feature/mod_archive out of C1 implementation.
```

## Construction Planning Decision

```text
Decision:
  INCLUDE AS C1 PLANNING INPUT, NOT AS A DROP-IN IMPLEMENTATION.
```

Recommended incorporation:

```text
1. Use this draft as the starting shape for archiveThread decomposition.
2. Keep the publish/verify/insert ordering.
3. Add caller-side hard stop before live-thread deletion.
4. Add per-thread manifest + stronger verification.
5. Add created-vs-existing cleanup guard.
6. Keep backend local for C1.
7. Defer NAS Public Archive Tree backend to C2.
```

## Revised C1 Milestones

```text
C1a. Strict local archive publish boundary
  - remove silent writes from archiveThread
  - strict success/failure return
  - caller hard-stop on failure
  - no NAS path change

C1b. Local staging + per-thread manifest
  - build full artifact set in staging
  - verify staging manifest
  - publish to current local archive tree
  - verify published manifest
  - then DB insert / caller deletion

C1c. Failure evidence and cleanup policy
  - record failure reason
  - record created files
  - do not delete pre-existing archive artifacts
```

## Authorization Boundary

```text
Production PHP modified: NO
Draft script modified: NO
Dry Run / rsync executed: NO
NAS / nginx / Docker touched: NO
Approval / Cutover entered: NO
```
