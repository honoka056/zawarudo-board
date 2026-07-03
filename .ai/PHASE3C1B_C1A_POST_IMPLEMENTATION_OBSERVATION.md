# Phase 3C-1B-C1a Post-Implementation Observation Checklist

**Project:** Zawarudo Board archive storage migration
**Phase:** Phase 3C-1B-C1a
**Created UTC:** 2026-07-03
**Status:** OBSERVATION CHECKLIST ONLY - NO IMPLEMENTATION

## Boundary

```text
Do not modify archive.php.
Do not implement staging.
Do not implement manifest.
Do not change NAS paths.
Do not perform dry-run.
Do not perform rsync.
Do not modify nginx.
Do not modify Docker.
Do not modify production behavior.
```

## Archive Success

- [ ] Manual archive of a known test thread returns success.
- [ ] Overflow archive path returns success for an eligible overflow thread.
- [ ] Early-404 archive path returns success for an eligible early-404 thread.
- [ ] Live thread deletion occurs only after `Archive::archiveThread(...) === true`.
- [ ] Success path creates or preserves the expected archive DB row.
- [ ] Success path rebuilds archive index without PHP warning, notice, fatal, or HTTP 500.
- [ ] Success path does not emit unexpected errors to nginx/PHP logs.

## Archive Failure

- [ ] Forced archive failure returns non-true from `Archive::archiveThread()`.
- [ ] Overflow archive failure logs failure and does not call `deletePostPermanent()`.
- [ ] Early-404 archive failure logs failure and does not call `deletePostPermanent()`.
- [ ] Moderator archive failure displays an operator-visible error.
- [ ] Moderator archive failure does not call `mod_delete()`.
- [ ] Failure path preserves the live thread.
- [ ] Failure path does not delete or overwrite existing archive artifacts.
- [ ] Failure path does not create misleading archive DB completion state.

## Archive Overflow

- [ ] `clean()` overflow branch archives the selected thread before deletion.
- [ ] `clean()` overflow branch stops the cleanup loop on archive failure.
- [ ] `clean()` overflow branch logs with `modLog()` when request context is available.
- [ ] `clean()` overflow branch falls back to `error_log()` when request context is unavailable.
- [ ] Non-archive overflow delete behavior remains unchanged when archive is disabled.

## Moderator Archive

- [ ] Permission checks still run before archive attempt.
- [ ] Board open check still runs before archive attempt.
- [ ] Successful manual archive still proceeds to `mod_delete()`.
- [ ] Failed manual archive stops before `mod_delete()`.
- [ ] Failed manual archive message is clear enough for operator action.
- [ ] Redirect after successful manual archive remains unchanged.

## Archive Purge

- [ ] `purgeArchive()` still runs only according to existing config behavior.
- [ ] Archive purge does not affect C1a live-thread deletion safety.
- [ ] Archive purge does not remove unrelated current archive artifacts.
- [ ] Archive purge log behavior remains unchanged.

## Archive Index

- [ ] `buildArchiveIndex()` runs after successful archive.
- [ ] `buildArchiveIndex()` output exists at the expected local archive index path.
- [ ] Archive index includes the newly archived thread after success.
- [ ] Archive index is not treated as verified publish evidence for C1a.
- [ ] Archive index failure behavior is noted for C1b design.

## Featured Thread

- [ ] Auto-feature path is reviewed when OP trip matches configured auto-feature trips.
- [ ] Auto-feature failure is not currently part of the C1a success contract.
- [ ] Featured thread HTML copy behavior is observed separately from archive success.
- [ ] Featured image/thumb copy behavior is observed separately from archive success.
- [ ] `buildFeaturedIndex()` behavior is observed separately from archive success.

## JSON

- [ ] Thread JSON source file exists before archive attempt.
- [ ] Archived JSON file exists after archive success.
- [ ] Archived JSON path references are rewritten as expected.
- [ ] Missing JSON is recorded as a C1b failure-injection case.
- [ ] JSON write result is not currently verified by C1a.

## Images

- [ ] Every non-deleted original media file listed in post `files` exists before archive attempt.
- [ ] Every non-deleted original media file exists under archive `src` after archive success.
- [ ] Image copy failure is recorded as a C1b failure-injection case.
- [ ] Image size/hash verification is not currently performed by C1a.
- [ ] Pre-existing archive image behavior is recorded before C1b cleanup design.

## Thumbs

- [ ] Every non-deleted thumbnail listed in post `files` exists before archive attempt.
- [ ] Every non-deleted thumbnail exists under archive `thumb` after archive success.
- [ ] Thumbnail copy failure is recorded as a C1b failure-injection case.
- [ ] Thumbnail size/hash verification is not currently performed by C1a.
- [ ] Pre-existing archive thumbnail behavior is recorded before C1b cleanup design.

## Source Search Follow-Up

- [ ] Active production PHP call sites for `Archive::archiveThread(...)` remain guarded by `=== true`.
- [ ] Backup files under production tree are not active include targets.
- [ ] Backup files under production tree are reviewed as web-root hardening risk separately.
- [ ] Generated archive/res HTML files are excluded from source-code call-site review.

