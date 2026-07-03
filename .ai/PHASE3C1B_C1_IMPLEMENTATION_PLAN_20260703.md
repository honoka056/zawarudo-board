# Phase 3C-1B-C1 Implementation Plan

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1B-C1  
**Plan ID:** P3C1B-C1-IMPLEMENTATION-PLAN-20260703-001  
**Created UTC:** 2026-07-03T14:38:33Z  
**Status:** IMPLEMENTATION PLANNING ONLY - NO PATCH APPLIED  

## 0. Scope

This plan turns the Phase 3C-1B "Verified Publish Flow First" architecture into
a patch-scope design.

This is not implementation. It does not authorize production edits.

```text
No production PHP modification
No dry-run / rsync
No NAS / nginx / Docker operation
No approval / cutover
No Freeze / rollback / cleanup
No Phase 3C-2 / Batch03
```

## 1. C1 Goal

Establish a local, verified archive publish boundary before changing any NAS
paths.

```text
C1 target:
  Archive::archiveThread() success means archive artifacts were generated,
  published, and verified on the current local archive boundary.

C1 non-goal:
  Do not publish to /srv/ssd-public/archive/virtuelles/archive yet.
```

## 2. Priority Order

### Priority 1 - Caller hard failure

Highest priority blocker:

```text
clean() / mod_archive_thread() must treat archiveThread() false as hard failure.
No deletePostPermanent() after failed archive.
No mod_delete() after failed archive.
```

Affected call sites:

```text
/srv/majeur/inc/functions.php
  clean()
    Archive::archiveThread($post['id'])
    deletePostPermanent($post['id'], false, false)

  clean() early-404 branch
    Archive::archiveThread($post['thread_id'])
    deletePostPermanent($post['thread_id'], false, false)

/srv/majeur/inc/mod/pages.php
  mod_archive_thread()
    Archive::archiveThread($post)
    mod_delete($board, false, $post)
```

Required behavior:

```text
if (Archive::archiveThread($id) !== true) {
    stop;
    do not delete the live thread;
    record a failure log / error path;
}
```

This must land before or with any archiveThread rewrite. Otherwise, returning
`false` from archiveThread is not a safety boundary.

### Priority 2 - Local staging + per-thread manifest

Before final-path publish, generate an explicit artifact set:

```text
staging root:
  local temporary per-thread directory

manifest entries:
  type
  source path or generated content id
  staging path
  final path
  size bytes
  sha256
```

Required artifacts:

```text
HTML:
  archive/res/<thread>.html

JSON:
  archive/res/<thread>.json

Original media:
  archive/src/<filename>

Thumbnails:
  archive/thumb/<filename>
```

Flow:

```text
1. Build artifact descriptor.
2. Write generated HTML/JSON into staging.
3. Copy media/thumbs into staging.
4. Build manifest from staging.
5. Verify staging manifest:
   - expected artifact count
   - size
   - sha256
6. Promote staging artifacts to current local archive final paths.
7. Verify final paths against manifest.
8. Insert archive DB row.
9. Rebuild archive index according to the selected index policy.
10. Return true.
```

Promotion semantics:

```text
Filesystem local C1 can use temp-file + rename per artifact.
"Atomic-ish" means no claim of whole-thread atomicity, but every final artifact
must be verified before DB commit and live-thread deletion.
```

### Priority 3 - Cleanup policy

Cleanup must be conservative:

```text
Can clean:
  staging directory for this attempt
  temp files created by this attempt

Cannot clean:
  pre-existing final archive artifacts
  NAS artifacts
  unrelated archive files
```

Failure cleanup must record:

```text
thread id
stage failed
created staging paths
created temp/final paths, if any
pre-existing final path conflicts
cleanup actions attempted
cleanup actions skipped
timestamp UTC
```

## 3. Patch Scope Design

### 3.1 `archive.php`

Expected internal decomposition:

```text
Archive::archiveThread($thread_id)
  loadThreadData()
  loadThreadPosts()
  buildSnippet()
  collectFiles()
  buildArchiveArtifactPlan()
  buildStagingBundle()
  verifyStagingManifest()
  promoteStagingBundle()
  verifyPublishedManifest()
  insertArchiveRow()
  buildArchiveIndex()
```

New internal helpers:

```text
archivePath($relative)
stagingRoot($thread_id)
stagingPath($thread_id, $relative)
buildArtifactManifest($artifact)
sha256File($path)
writeFileStrict($path, $content)
copyFileStrict($src, $dst)
promoteFileStrict($staging, $final)
verifyManifestAtRoot($manifest, $root mode)
cleanupStagingAttempt($attempt)
recordArchivePublishFailure($thread_id, $stage, $details)
```

Rules:

```text
- No `@file_put_contents` in archiveThread publish flow.
- No `@copy` in archiveThread publish flow.
- No DB insert before verified publish.
- No NAS path changes in C1.
- Existing public method names remain.
```

### 3.2 `functions.php`

Patch only caller safety at archive call sites.

Expected behavior:

```text
$archive_ok = Archive::archiveThread($post['id']);
if ($archive_ok !== true) {
    modLog(... archive failure ...);
    continue or stop without deletePostPermanent();
}
deletePostPermanent(...);
```

Decision needed during implementation:

```text
For automatic clean(), should failed archive:
  A. continue checking later overflow threads, or
  B. stop the cleanup loop immediately?
```

Planning recommendation:

```text
Stop the current delete action for the failed thread.
Prefer stop-loop for first implementation to avoid cascading failures.
```

### 3.3 `mod/pages.php`

Patch manual archive action:

```text
if (Archive::archiveThread($post) !== true) {
    error("Archive failed; thread was not deleted.");
}
mod_delete(...);
```

Manual moderator flow should be strict and visible. A failed archive should be
operator-visible, not silently ignored.

### 3.4 Out Of Scope For C1

```text
NAS public archive backend
nginx redirect/proxy changes
Docker changes
Cloudflare changes
old VPS archive cleanup
Phase 3C-2
Batch03
full queue worker
async publish
automatic NAS delete cleanup
```

## 4. Implementation Phases

### C1a - Strict local archive publish boundary

Objective:

```text
Make archiveThread failure meaningful and make callers respect it.
```

Required changes:

```text
- archiveThread returns true only on verified local publish.
- archiveThread returns false or hard-errors on publish failure.
- clean() does not delete after archive failure.
- mod_archive_thread() does not delete after archive failure.
```

Exit criteria:

```text
No live-thread deletion path remains after archiveThread() !== true.
```

### C1b - Local staging + per-thread manifest

Objective:

```text
Make artifact completeness verifiable before final local archive publish.
```

Required changes:

```text
- staging directory per archive attempt
- manifest with size + sha256
- staging verification
- final publish verification
- DB insert only after final verification
```

Exit criteria:

```text
For a successful archive, every expected HTML/JSON/src/thumb artifact appears
in the manifest and verifies at final path before DB insert.
```

### C1c - Failure evidence and cleanup policy

Objective:

```text
Make failed archive attempts inspectable and avoid deleting unrelated artifacts.
```

Required changes:

```text
- failure record file or log entry
- cleanup only staging/temp artifacts created by the current attempt
- no deletion of pre-existing final archive artifacts
```

Exit criteria:

```text
Failed archive attempt leaves live thread intact and produces enough evidence
to diagnose failed stage and artifact state.
```

## 5. Test / Verification Plan For Future Implementation

No tests are run in this planning session. Future patch verification should
include:

```text
1. PHP syntax check.
2. Static grep:
   - no deletePostPermanent after unchecked Archive::archiveThread
   - no mod_delete after unchecked Archive::archiveThread
3. Unit-style harness with fixture thread artifacts:
   - successful archive creates manifest and verified outputs
   - missing live HTML fails before DB insert
   - missing live media fails before DB insert
   - final path pre-existing artifact is not deleted on failure
4. Failure injection:
   - unreadable source file
   - unwritable staging directory
   - failed promote
5. Read-only production preflight before any deployment:
   - confirm no NAS path changes
   - confirm current local archive directories exist
```

## 6. Construction Decision

```text
Proceed to C1 implementation design after this plan is reviewed.

Primary blocker to solve first:
  Caller hard-failure handling.

Draft script:
  /home/linne056/codex-test/archive_rewrite_phase3c1b_draft.php

Use it as planning input, not as drop-in code.
```

## 7. Authorization Boundary

```text
Implementation authorized: NO
Production PHP modification authorized: NO
Dry-run / rsync authorized: NO
NAS / nginx / Docker operation authorized: NO
Approval / Cutover authorized: NO
Freeze / Rollback / Cleanup / Phase 3C-2 / Batch03 authorized: NO
```
