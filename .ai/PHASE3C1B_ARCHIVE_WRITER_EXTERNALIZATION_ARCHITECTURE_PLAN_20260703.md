# Phase 3C-1B Archive Writer Externalization Architecture Plan

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1B  
**Plan ID:** P3C1B-ARCH-WRITER-EXTERNALIZATION-PLAN-20260703-001  
**Created UTC:** 2026-07-03T13:59:37Z  
**Status:** ARCHITECTURE PLAN - NO IMPLEMENTATION  

## 0. Scope And Boundary

This plan evaluates whether Archive Writer Externalization should replace or
supersede the frozen Phase 3C-1A sync route.

```text
P3C1A-SYNC-v1:
  FROZEN / SUPERSEDED CANDIDATE
```

This document is not Sync v2 and does not authorize implementation.

Forbidden in this plan session:

```text
Dry Run / rsync / Real Sync
Production PHP edits
NAS writes/deletes
nginx / Docker edits
Approval / Cutover
Freeze / Rollback / Cleanup
Phase 3C-2 / Batch03
```

## 1. Current State

### 1.1 Archive writer behavior

Archive generation currently happens inside:

```text
/srv/majeur/inc/archive.php
  Archive::archiveThread($thread_id)
```

The function creates archived output by reading live thread artifacts and
writing local archive artifacts:

```text
archive/res/    archived thread HTML and JSON
archive/src/    original uploaded media
archive/thumb/  thumbnails
archive/index   archive listing page
```

Observed write operations:

```text
HTML:
  @file_put_contents(... archive/res/<thread>.html ...)

JSON:
  @file_put_contents(... archive/res/<thread>.json ...)

Original media:
  @copy(live src file, archive/src file)

Thumbnail:
  @copy(live thumb file, archive/thumb file)

Archive index:
  file_write(... archive/index.html ...)
```

### 1.2 Archive entry points

Automatic overflow cleanup:

```text
clean()
  -> Archive::archiveThread(thread_id)
  -> deletePostPermanent(thread_id)
```

Manual moderator archive:

```text
mod_archive_thread()
  -> Archive::archiveThread(post)
  -> mod_delete(...)
```

This means archive writer correctness is safety-critical: a false success can
lead to deletion of the live thread after incomplete archive output.

### 1.3 Current external archive state

NAS already has a public archive tree:

```text
/srv/ssd-public/archive/virtuelles/archive/
  res/
  src/
  thumb/
```

Public URL model already exists:

```text
https://archive.zawarudo.org/virtuelles/archive/
```

The frozen Phase 3C-1A sync route targeted a different operational problem:
copying local new archive output from VPS to NAS after the writer had already
created it locally.

### 1.4 Existing remote abstraction

The codebase has a `remote://` path hook in `file_write()` and a `Remote`
class, but it is insufficient for archive externalization:

```text
Remote supports write/send only.
Archive writer mostly uses direct @file_put_contents(), @copy(), and @unlink().
Remote does not provide stat, verify, list, delete, read, or transactional publish.
```

## 2. Target Architecture

The target architecture should make the NAS public archive tree the canonical
destination for new archive output:

```text
Canonical archive storage:
  /srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}

Canonical public URL:
  https://archive.zawarudo.org/virtuelles/archive/
```

The archive writer must no longer treat successful local file creation under
`/srv/majeur/virtuelles/archive/` as sufficient proof of archive completion.

Required success contract:

```text
Archive::archiveThread() may return success only after:
  - archived HTML is generated and published
  - archived JSON is generated and published
  - every original media file is published
  - every thumbnail is published
  - required remote presence/size/hash verification passes
  - archive DB row is written only after required artifacts are safe
  - caller can safely delete the live thread
```

Required failure contract:

```text
If any required artifact cannot be published or verified:
  - Archive::archiveThread() returns failure or throws a hard error
  - live thread is not deleted
  - archive DB does not claim a completed archive
  - failure evidence is recorded for operator review
```

## 3. Gap Analysis

| Area | Current State | Target Need | Gap |
|---|---|---|---|
| Writer destination | Local VPS archive paths | NAS public archive tree | Output boundary must change |
| Error handling | `@file_put_contents`, `@copy`, `@unlink` suppress failures | Explicit failure handling | Must remove suppressed success assumptions |
| Verification | No required artifact verification before DB insert | Remote presence/size/hash verification | Need verification API or mounted FS check |
| DB ordering | Archive DB insert after local copy attempts | DB insert after verified publish | Need transactional order |
| Live-thread deletion | Caller deletes after `archiveThread()` returns | Delete only after verified archive success | Need hard failure propagation |
| Feature/mod archive | Reads local archive files | Must read canonical archive or explicitly remain local | Needs scope decision |
| Archive index | Local `file_write()` | NAS public archive index or explicit deferred index strategy | Needs target index path |
| Rollback | Local filesystem assumptions | Recover from partial external publish | Need staging/manifest/evidence |

## 4. Candidate Options

### Option A - Direct Write To NAS Public Archive Tree

Model:

```text
Archive::archiveThread() writes directly to:
  /srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}
```

This requires the VPS to see that path, usually through a NAS mount.

Assessment:

```text
Modification scope:
  Medium. Path layer and error handling must change; storage operations can
  remain filesystem-oriented.

Reliability:
  Medium-low unless mount behavior is very well controlled. NAS/network
  problems become archive/posting path problems.

Impact on existing code:
  Moderate. Existing `file_put_contents`/`copy` style can remain, but all
  suppressed errors must be removed and checked.

Maintenance cost:
  Medium. Operational mount reliability becomes part of application health.

Future extensibility:
  Low-medium. Tied to POSIX-like mounted storage.

Failure behavior:
  Risky unless all writes are staged and verified before DB insert.

Rollback complexity:
  Medium. Reverting code is easy; cleaning partial NAS files requires evidence
  and explicit delete approval.
```

Main concern:

```text
This is attractive as the smallest implementation, but it couples the live
archive path to network filesystem availability.
```

### Option B - Archive Storage Backend Abstraction

Model:

Introduce an explicit storage adapter used by archive code:

```text
putContent(path, bytes)
putFile(localPath, remotePath)
exists(path)
stat(path)
sha256(path)
delete(path)
read(path)
list(prefix)
```

The backend may use SFTP/SCP/SSH or another transport.

Assessment:

```text
Modification scope:
  High. Requires new PHP abstraction and refactor of archive, featured,
  mod_archive, purge, and index operations.

Reliability:
  High if verification and timeout behavior are implemented correctly.

Impact on existing code:
  High but contained around archive lifecycle if designed carefully.

Maintenance cost:
  Medium-high. More code, but explicit contracts are easier to reason about
  than implicit mounted filesystem behavior.

Future extensibility:
  High. Can later support NAS, object storage, queue worker, or alternate
  archive origins.

Failure behavior:
  Strong if DB insert and live deletion are gated on verified publish.

Rollback complexity:
  Medium. Feature flag can restore old local writer; partial remote artifacts
  still need explicit evidence before deletion.
```

Main concern:

```text
This is the clean architectural shape but is too broad to implement casually
inside the current Phase 3C evidence chain.
```

### Option C - Local Staging + Verified Publish

Model:

```text
1. Generate a complete archive bundle in a local staging directory.
2. Build a manifest for the bundle.
3. Publish the bundle to NAS public archive tree.
4. Verify remote size/hash for every required artifact.
5. Insert archive DB row.
6. Rebuild/publish archive index.
7. Return success so caller may delete the live thread.
```

Assessment:

```text
Modification scope:
  Medium-high. Requires new staging/publish flow, but can wrap current
  generation logic instead of rewriting every concern at once.

Reliability:
  High. Separates generation from external publish and creates a clean failure
  boundary.

Impact on existing code:
  Moderate-high. `archiveThread()` flow must be reorganized, but the current
  HTML rewrite and file selection logic can be reused.

Maintenance cost:
  Medium. Adds staging cleanup and publish evidence, but improves operational
  clarity.

Future extensibility:
  High. The publish step can later become a storage backend or queue worker.

Failure behavior:
  Strong. Failed publish leaves live thread intact and staging evidence
  available.

Rollback complexity:
  Low-medium before DB insert; medium after deployment if partial remote files
  exist. Delete still requires separate approval.
```

Main concern:

```text
This is the safest transition model because it makes incomplete archives
observable before live-thread deletion.
```

### Option D - Queue Worker / Asynchronous Publish

Model:

Archive generation records a job. A worker publishes archive bundles to NAS and
marks completion. Live-thread deletion is delayed until the job reaches a
verified-success state.

Assessment:

```text
Modification scope:
  High. Requires queue state, worker process, retry model, observability, and
  operational supervision.

Reliability:
  Potentially high, but only after worker operations are mature.

Impact on existing code:
  High. Archive lifecycle changes from synchronous to stateful asynchronous.

Maintenance cost:
  High. Adds worker deployment, retry policy, dead-letter handling, and alerting.

Future extensibility:
  Very high. Best long-term model for remote storage and large archives.

Failure behavior:
  Strong if live deletion is explicitly blocked until verified completion.

Rollback complexity:
  High. Must unwind queue state, worker behavior, and partially completed jobs.
```

Main concern:

```text
This may be the best long-term design, but it is likely too much for the
immediate migration step.
```

## 5. Risk Analysis

### R1. Data loss by false archive success

Highest risk. Current callers delete the live thread after archive success. Any
externalization must make incomplete publish a hard failure.

Mitigation:

```text
Archive::archiveThread() must return success only after verified publish.
Remove or bypass suppressed archive I/O errors.
```

### R2. Partial remote artifacts

Remote publish can fail after some files are already present.

Mitigation:

```text
Use per-thread manifest, staging state, and post-failure evidence.
Do not delete NAS files automatically.
Treat cleanup as a separate approved action.
```

### R3. URL split-brain

Existing archive URLs may point to VPS paths while new canonical URLs point to
`archive.zawarudo.org`.

Mitigation:

```text
Choose one canonical URL model in design review.
Keep compatibility redirect/proxy rules only after explicit nginx plan.
```

### R4. Feature/mod archive breakage

`featureThread()` and `deleteFeatured()` assume local archive files.

Mitigation:

```text
Either keep feature/mod archive local for Phase 3C-1B and document limitation,
or include them in the storage backend scope.
```

### R5. Index inconsistency

Archive thread artifacts may be published while archive index remains stale.

Mitigation:

```text
Define whether index rebuild is required for archiveThread success or can be
eventually consistent. For initial cutover, prefer verified index publish.
```

### R6. Operational secret / credential risk

SFTP/SSH backend needs credentials from production PHP context.

Mitigation:

```text
Avoid embedding secrets in repo files. Prefer restricted key, forced command or
limited NAS account, and documented rotation.
```

## 6. Migration Strategy

Recommended migration path if Option C is selected:

```text
Stage 0 - Design freeze
  Keep P3C1A-SYNC frozen. No writer changes yet.

Stage 1 - Prototype in non-production harness
  Extract archive bundle generation logic into a testable function using
  fixture thread data or a copied staging board.

Stage 2 - Add verified local staging
  Generate HTML, JSON, src, and thumb outputs into local staging first.
  Validate manifest completeness before any remote publish.

Stage 3 - Add publish abstraction
  Implement publish interface for NAS public archive tree.
  Initial backend can be mounted filesystem or SFTP, but archive code talks to
  the publish interface.

Stage 4 - Add verification gate
  Verify remote size/hash for all required artifacts.
  Only then insert archive DB row and allow live deletion.

Stage 5 - Controlled production trial
  One operator-selected test thread or staging route, with explicit approval.
  Not part of this plan session.

Stage 6 - Broader enablement
  Enable for automatic cleanup only after manual archive path passes.
```

## 7. Rollback Strategy

### Before production deployment

```text
No rollback needed. No production change exists.
```

### After code deployment but before successful external archive

```text
Disable external writer feature flag.
Return Archive::archiveThread() to old local writer path.
Preserve staging failure evidence.
```

### After partial publish failure

```text
Do not delete live thread.
Do not delete NAS artifacts automatically.
Record per-thread manifest and remote present/missing/mismatch state.
Decide separately whether to leave, overwrite in a later verified publish, or
clean up under a separate NAS-delete approval.
```

### After successful external archive but rejected architecture

```text
Stop external writer for future archives.
Keep already-published external artifacts as archive records unless there is a
separate approved migration/cleanup plan.
Restore local writer only after verifying current live/archive DB consistency.
```

## 8. Verification Strategy

Required verification for each archived thread:

```text
1. Thread HTML exists at target archive/res path.
2. Thread JSON exists at target archive/res path.
3. Every original media filename from post files exists at target archive/src.
4. Every thumbnail filename exists at target archive/thumb.
5. Size matches source/staging manifest.
6. SHA256 matches source/staging manifest for binary artifacts.
7. Public URL returns 200 for representative HTML/media.
8. DB archive row exists only after artifact verification.
9. Live thread deletion occurs only after archive success.
10. Archive index includes the new archived thread after rebuild.
```

System-level verification:

```text
- manual archive path
- automatic clean() overflow path
- early-404 path, if enabled for target board
- featureThread(), if included in scope
- deleteFeatured(), if included in scope
- archive index rebuild
- failure injection: remote publish unavailable
- failure injection: one media file missing
```

## 9. Cutover Plan

Cutover is not authorized by this plan, but a future cutover should be shaped
as follows:

```text
1. Pre-cutover read-only audit:
   current local archive state, NAS public archive state, DB archive counts.

2. Deploy code behind feature flag:
   external archive writer disabled by default.

3. Enable manual archive path only:
   one controlled operator-selected archive attempt.

4. Verify per-thread artifacts and public URLs.

5. Enable automatic cleanup path only after manual path passes.

6. Observe for a bounded window.

7. Decide whether old P3C1A sync route remains frozen, is retired, or is kept
   as fallback.
```

Cutover must not combine writer externalization with cleanup of old VPS archive
files. Deleting old VPS archive files remains a separate later phase.

## 10. Decision Gate / Recommendation

Recommendation:

```text
Continue Phase 3C-1B with Option C:
  Local Staging + Verified Publish
```

Rationale:

```text
Option C best matches the safety requirement that live threads must not be
deleted until archive artifacts are complete and verified externally.
It also allows an incremental path toward Option B without immediately taking
on a broad storage-backend refactor.
```

Secondary recommendation:

```text
Design Option C with a small publish interface so it can evolve into Option B.
Do not hard-code direct path replacement as the primary design.
```

Old route decision:

```text
Do not resume P3C1A-SYNC by default.
Keep it frozen as historical baseline and emergency fallback candidate until
Phase 3C-1B feasibility is accepted or rejected.
```

## 11. Non-Negotiable Safety Answers

```text
1. Archive::archiveThread() success requires verified publication of required
   HTML, JSON, src files, thumb files, DB row, and index behavior as defined by
   the selected implementation.

2. Live-thread deletion is prevented by making archive publish failure a hard
   failure before clean()/mod_archive_thread() proceeds.

3. Target write location is the NAS public archive tree:
   /srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}
   reached through the selected publish mechanism.

4. Canonical public URL should be:
   https://archive.zawarudo.org/virtuelles/archive/

5. /srv/majeur/virtuelles/archive/{res,src,thumb} should remain untouched in
   the architecture-plan phase. Its future role must be decided during cutover:
   compatibility cache, fallback, or later cleanup scope.

6. featureThread(), deleteFeatured(), purgeArchive(), and index rebuild cannot
   be ignored. Initial implementation may explicitly scope feature/mod archive
   out, but then moderator UI behavior must be documented as HOLD/legacy.

7. Mid-thread publish failure leaves live thread intact and records staging and
   remote post-state evidence.

8. Deployed writer rollback uses feature-flag disable and old local writer path;
   already-published external artifacts are preserved unless separate delete
   approval exists.

9. Evidence is the per-thread manifest plus remote size/hash verification and
   public URL spot checks.

10. Old Phase 3C-1A artifacts remain useful as baseline evidence for why the
    sync route froze and for comparing local-output drift, but they are no
    longer active execution anchors.
```

## 12. Authorization Boundary

```text
Implementation authorized: NO
Dry Run / rsync authorized: NO
Production PHP modification authorized: NO
NAS modification authorized: NO
nginx / Docker modification authorized: NO
Approval / Cutover authorized: NO
Freeze / Rollback / Cleanup / Phase 3C-2 / Batch03 authorized: NO
```

## 13. Addendum - Verified Publish Flow First

**Added UTC:** 2026-07-03T14:06:14Z

Reviewer clarification:

```text
The first refactoring target is not path replacement.
The first refactoring target is Verified Publish Flow.
```

Rationale:

```text
The current core risk is that Archive::archiveThread() mixes generation,
publication, database mutation, index rebuild, and success determination in one
function without a consistency boundary.

Changing the path first would move the same weak success semantics onto NAS.
That would reduce local disk pressure, but it would not fix the more important
risk: the caller may delete the live thread after an incomplete archive.
```

Required sequencing:

```text
Step 1. Separate archive generation from archive publication.
Step 2. Define an explicit archive artifact set:
        HTML, JSON, original media, thumbnails, index behavior, DB row.
Step 3. Generate into local staging.
Step 4. Verify the staged artifact set.
Step 5. Publish through an interface that initially may still target local
        archive paths.
Step 6. Verify published artifact set.
Step 7. Only after verified publish, commit DB/archive success and allow
        live-thread deletion.
Step 8. After the consistency boundary is proven, switch the publish target to
        NAS Public Archive Tree.
```

Design consequence:

```text
Option C remains the recommended path, but its first milestone is:

  C1 - Verified Publish Flow on the existing/local writer boundary

Only after C1 is reviewed should the project proceed to:

  C2 - NAS Public Archive Tree publish backend
```

Non-goal for the first milestone:

```text
Do not replace /srv/majeur/virtuelles/archive paths with
/srv/ssd-public/archive/virtuelles/archive paths as the first change.
```

Updated recommendation:

```text
Continue Phase 3C-1B with Option C, staged as:
  C1. Verified Publish Flow
  C2. NAS Public Archive Tree backend
  C3. Cutover / compatibility / cleanup planning
```
