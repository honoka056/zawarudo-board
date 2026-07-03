# Milestone — Phase 3C-1 Revised Rollback Plan Adopted

**Project:** Zawarudo Board — `virtuelles/archive/src` dependency validation  
**Phase:** Phase 3C-1 — Volume Dependency Test rollback-plan revision  
**Date:** 2026-07-01  
**Status:** REVISED ROLLBACK PLAN ADOPTED — VERIFICATION MAY CONTINUE AFTER STATE RECHECK

This milestone records document and evidence-package updates only. No rollback, cleanup, verification, rsync, reload, nginx change, PHP change, Docker change, Cloudflare change, NAS service change, Batch03 work, or production modification was performed by Codex.

## Background

During Phase 3C-1 execution verification, `/srv/majeur/virtuelles/archive/src` was observed to be automatically recreated as an empty directory while the original symlink was disabled.

Observed pattern:

```text
/srv/majeur/virtuelles/archive/src
    empty directory, owner nobody:nogroup

/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
    -> /mnt/debian3/virtuelles/archive/src
```

This made the original single-step rollback plan insufficient.

## Adopted Rollback Plan

Rollback Plan Version:

```text
P3C1-ROLLBACK-v2
```

### Case 1: `src` does not exist

If `/srv/majeur/virtuelles/archive/src` does not exist, directly rename:

```text
/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
```

back to:

```text
/srv/majeur/virtuelles/archive/src
```

### Case 2: `src` is an empty directory

If `/srv/majeur/virtuelles/archive/src` is an empty directory, first rename it to an evidence path:

```text
/srv/majeur/virtuelles/archive/src.empty-dir-phase3c-rollback-evidence-{timestamp}
```

Then rename:

```text
/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
```

back to:

```text
/srv/majeur/virtuelles/archive/src
```

### Case 3: `src` is non-empty or unexpected type

If `/srv/majeur/virtuelles/archive/src` is any of the following:

- non-empty directory
- symlink
- regular file
- other filesystem type

then:

```text
HOLD
```

Do not overwrite, delete, or merge.

## Pre-Rollback Checks

- disabled symlink exists.
- disabled symlink resolves to `/mnt/debian3/virtuelles/archive/src`.
- current `src` path is classified as absent, empty directory, non-empty directory, symlink, regular file, or other.
- evidence path does not collide with an existing path.

## Failure Criteria

Rollback must HOLD if:

- disabled symlink missing.
- disabled symlink target mismatch.
- `src` is non-empty.
- `src` is a symlink, regular file, or unexpected type.
- evidence path already exists.
- evidence rename fails.
- symlink restore fails.
- restored `src` is not a symlink.
- restored `src` target mismatch.

## Verification Continuation Decision

Reviewer decision:

```text
GO
```

Scope:

```text
Continue Phase 3C-1 read-only verification after current filesystem state is rechecked under P3C1-ROLLBACK-v2.
```

The revised rollback plan is sufficient to restore Phase 3C-1 verification because it explicitly handles the observed auto-created empty directory while preserving a strict HOLD boundary for non-empty or unexpected paths.

## Explicit Non-Actions

- Rollback was not executed.
- Verification was not resumed during this document update.
- Cleanup was not performed.
- Phase 3C-2 was not started.
- Batch03 was not started.
- No production change was performed by Codex.
