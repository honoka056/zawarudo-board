# Phase 3C-1B-C2 Archive Transaction Engine Concept

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1B-C2  
**Concept ID:** P3C1B-C2-ARCHIVE-TRANSACTION-ENGINE-CONCEPT-20260703-001  
**Created UTC:** 2026-07-03T15:06:17Z  
**Status:** FUTURE CONCEPT - DO NOT IMPLEMENT YET  

## Boundary

This document captures a future C2 architecture concept.

It does not change the active C1 plan and does not authorize implementation.

```text
Current active planning:
  Phase 3C-1B-C1 - Verified Publish Flow / Patch Scope

Future concept:
  Phase 3C-1B-C2 - Archive Transaction Engine
```

Forbidden by this concept note:

```text
Production PHP edits
Dry-run / rsync
NAS / nginx / Docker operations
Approval / Cutover
Freeze / Rollback / Cleanup
Phase 3C-2 / Batch03
```

## Concept Summary

After C1 establishes a safe local verified publish boundary, C2 may turn archive
generation into an explicit transaction engine.

Current model:

```text
Archive::archiveThread()
  one large function
  generation + publish + DB mutation + success decision mixed together
```

Future C2 model:

```text
ArchiveTransaction
  -> Stage
  -> Publish
  -> Verify
  -> Commit
  -> Finalize
```

Each step has an explicit state, failure state, and resume behavior.

## Proposed State Machine

Nominal path:

```text
PENDING
  -> STAGED
  -> PUBLISHED
  -> VERIFIED
  -> COMMITTED
  -> COMPLETED
```

Failure states:

```text
FAILED_STAGE
FAILED_PUBLISH
FAILED_VERIFY
FAILED_COMMIT
FAILED_FINALIZE
```

Terminal / operator states may include:

```text
ABORTED
SUPERSEDED
ROLLED_BACK_BY_APPROVED_PLAN
```

## Resume Principle

C2 should make archive attempts resumable.

Examples:

```text
If state = STAGED:
  resume at Publish.

If state = PUBLISHED:
  resume at Verify.

If state = VERIFIED:
  resume at Commit.

If state = FAILED_VERIFY:
  inspect manifest and backend state, then either republish, reverify, or hold.
```

Resume must be evidence-driven. It must not blindly re-run destructive steps or
delete existing artifacts without a separate cleanup/rollback decision.

## Backend Boundary

The transaction engine should not know whether publish uses:

```text
local filesystem
NAS
SSHFS
NFS
SFTP / SSH
Amazon S3
object storage
archive.zawarudo.org public archive tree
```

Those should be publish backends.

Core transaction code should depend on an interface such as:

```text
PublishBackend::put($local_path, $target_path)
PublishBackend::putContent($bytes, $target_path)
PublishBackend::stat($target_path)
PublishBackend::sha256($target_path)
PublishBackend::exists($target_path)
PublishBackend::delete($target_path)        // restricted; not automatic
PublishBackend::publicUrl($target_path)
```

The transaction engine owns:

```text
state
manifest
stage ordering
verification requirements
commit boundary
failure evidence
resume rules
```

The backend owns:

```text
transport
remote path semantics
backend-specific verification
public URL mapping
timeout/retry primitives
```

## Relationship To C1

C1 remains the immediate implementation planning target.

C1 should not try to implement the full transaction engine. Instead, C1 should
prepare the ground:

```text
C1a. Make archiveThread failure meaningful to callers.
C1b. Create local staging + per-thread manifest.
C1c. Record failure evidence and conservative cleanup behavior.
```

C1 artifacts that should be designed to evolve into C2:

```text
per-thread manifest
publish boundary
verification functions
failure evidence records
staging directory layout
strict caller success contract
```

Avoid overbuilding C1:

```text
Do not block C1 on persistent transaction state.
Do not introduce queue/worker behavior in C1.
Do not add NAS/backend abstraction before the verified local boundary is proven.
```

## Why C2 Matters

C2 would make future storage changes lower risk:

```text
NAS backend change:
  replace backend, keep transaction flow.

SSHFS/NFS:
  backend behaves like filesystem, transaction still verifies.

S3/object storage:
  backend handles object put/stat/hash/public URL, transaction unchanged.

archive.zawarudo.org:
  backend maps target artifacts to public archive URL, transaction unchanged.
```

This also improves:

```text
Code review
testability
failure diagnosis
rollback planning
operator handoff
evidence collection
```

## Future Planning Requirements

Before C2 implementation, create a full C2 architecture plan covering:

```text
1. Transaction persistence model
2. State machine transitions
3. Resume semantics
4. Backend interface
5. Manifest schema
6. Failure evidence schema
7. Idempotency rules
8. Cleanup / rollback governance
9. Test harness
10. Migration path from C1
```

## Current Recommendation

```text
Do not implement C2 yet.

Use C2 as the design north star while keeping the next concrete work focused on:
  Phase 3C-1B-C1 Patch Scope and Verified Publish Flow.
```

## Authorization Boundary

```text
C2 implementation authorized: NO
C1 implementation authorized by this document: NO
Production change authorized: NO
NAS / nginx / Docker operation authorized: NO
Approval / Cutover authorized: NO
```
