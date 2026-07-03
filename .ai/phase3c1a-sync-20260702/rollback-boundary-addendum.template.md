# Phase 3C-1A Rollback-Boundary Addendum Template

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1A  
**Status:** TEMPLATE — NOT ADOPTED  

## Purpose

Define rollback boundary after Phase 3C-1A discovered that `/srv/majeur/virtuelles/archive/src` may be non-empty while the original symlink is disabled.

This template does not authorize rollback.

## Background

Freeze Entry blocker:

```text
Production writer / archive generation still writes new archive output to /srv/majeur/virtuelles/archive/src local directory.
```

Existing rollback plan:

```text
P3C1-ROLLBACK-v2
```

Existing `P3C1-ROLLBACK-v2` requires HOLD if:

```text
/srv/majeur/virtuelles/archive/src is non-empty.
```

## Addendum Metadata

```text
Addendum ID:
Related Rollback Plan:
Proposed Rollback Plan Version:
Operator:
Reviewer:
Timestamp UTC:
Result:
```

## Current Local State

```text
/srv/majeur/virtuelles/archive/src state:
file count:
total bytes:
source manifest:
NAS synced state:
```

## Proposed Boundary

Select one in a future review:

```text
Option 1: HOLD until local new-output directory is empty by an explicitly approved process.
Option 2: HOLD until all local new-output files are synced to NAS and verified, then preserve local directory as evidence.
Option 3: Adopt a new rollback plan that preserves non-empty local directory separately before restoring the original symlink.
```

No option is adopted by this template.

## Forbidden Actions

- Do not delete local files.
- Do not delete NAS files.
- Do not overwrite NAS files.
- Do not move or rename local `archive/src`.
- Do not restore symlink.
- Do not rollback without separate approval.
- Do not cleanup.
- Do not enter Phase 3C-2.

## Reviewer Decision

```text
Decision: GO / HOLD / NO-GO
Adopted rollback boundary:
Reason:
Rollback authorized by this addendum: NO
Freeze re-entry authorized by this addendum: NO
```
