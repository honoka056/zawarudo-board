# Phase 3C-1B-C1 Patch Scope

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1B-C1  
**Scope ID:** P3C1B-C1-PATCH-SCOPE-20260703-001  
**Created UTC:** 2026-07-03T15:16:59Z  
**Status:** PATCH SCOPE COMPLETE - IMPLEMENTATION NOT STARTED  

## 0. Boundary

This document defines the patch scope for C1 only.

It does not authorize implementation.

```text
Production PHP edits: NO
Dry-run / rsync: NO
NAS / nginx / Docker operations: NO
Approval / Cutover: NO
Freeze / Rollback / Cleanup: NO
Phase 3C-2 / Batch03: NO
```

## 1. C1 Safety Rule

The first safety invariant is intentionally simple:

```text
Archive::archiveThread() failure = hard failure.
Hard failure = live thread must not be deleted.
```

All implementation work must preserve this invariant before introducing staging,
manifest verification, NAS publish, or future transaction-state behavior.

## 2. Exact Files To Patch

### Required for C1a

```text
/srv/majeur/inc/functions.php
/srv/majeur/inc/mod/pages.php
/srv/majeur/inc/archive.php
```

### Not patched in C1

```text
nginx config
Docker config
NAS paths
Cloudflare config
cron/systemd timers
database schema
```

## 3. Exact Functions To Patch

### `/srv/majeur/inc/functions.php`

Patch:

```text
clean($pid = false)
```

Call sites:

```text
Line 1915: Archive::archiveThread($post['id'])
Line 1916: deletePostPermanent($post['id'], false, false)

Line 1942: Archive::archiveThread($post['thread_id'])
Line 1943: deletePostPermanent($post['thread_id'], false, false)
```

Required behavior:

```php
$archive_ok = Archive::archiveThread($post['id']);
if ($archive_ok !== true) {
    modLog("Archive failed for thread #{$post['id']}; live thread was not deleted");
    break;
}
deletePostPermanent($post['id'], false, false);
```

For early-404 branch:

```php
$archive_ok = Archive::archiveThread($post['thread_id']);
if ($archive_ok !== true) {
    modLog("Archive failed for thread #{$post['thread_id']}; live thread was not deleted");
    break;
}
deletePostPermanent($post['thread_id'], false, false);
```

Planning decision:

```text
Use break, not continue, for first implementation.
```

Reason:

```text
If one archive attempt fails, continuing the overflow cleanup loop may create
multiple failures and complicate recovery. Stop-loop is safer for C1.
```

### `/srv/majeur/inc/mod/pages.php`

Patch:

```text
mod_archive_thread($board, $post)
```

Call site:

```text
Line 3890: Archive::archiveThread($post)
Line 3891: mod_delete($board, false, $post)
```

Required behavior:

```php
$archive_ok = Archive::archiveThread($post);
if ($archive_ok !== true) {
    error("Archive failed; thread was not deleted.");
}
mod_delete($board, false, $post);
```

Manual moderator flow should be strict and visible. Silent failure is not
acceptable.

### `/srv/majeur/inc/archive.php`

Patch:

```text
Archive::archiveThread($thread_id)
```

Current risk points:

```text
Line 46: @file_get_contents(...)
Line 69: @file_put_contents(... archive/res HTML ...)
Line 75: @file_get_contents(... JSON ...)
Line 79: @file_put_contents(... archive/res JSON ...)
Line 86: @copy(... live src -> archive/src ...)
Line 87: @copy(... live thumb -> archive/thumb ...)
Line 99-104: DB insert
Line 117: buildArchiveIndex()
```

C1 patch must reorganize this into a verified local publish flow before DB
insert.

## 4. Call-Site Failure Behavior

Required behavior matrix:

| Caller | Archive success | Archive failure |
|---|---|---|
| `clean()` overflow | delete live thread, log archived | log archive failure, stop loop, do not delete |
| `clean()` early-404 | delete live thread, log archived | log archive failure, stop loop, do not delete |
| `mod_archive_thread()` | delete/move via `mod_delete`, redirect | show error, do not delete |

Forbidden behavior:

```text
Archive::archiveThread() returns false and caller still deletes live thread.
```

## 5. Archive Function Patch Shape

The draft file `/home/linne056/codex-test/archive_rewrite_phase3c1b_draft.php`
is suitable as structural input, but not as a drop-in patch.

Required C1 shape:

```text
Archive::archiveThread($thread_id)
  loadThreadData($thread_id)
  loadThreadPosts($thread_id)
  buildSnippet($thread_data)
  collectFiles($posts)
  buildArchiveArtifactPlan($thread_id, $posts, $file_list)
  buildStagingBundle($attempt)
  buildArtifactManifest($attempt)
  verifyStagingManifest($manifest)
  promoteStagingBundle($manifest)
  verifyPublishedManifest($manifest)
  insertArchiveRow($thread_id, $snippet, $file_list)
  buildArchiveIndex()
  return true
```

Failure at any stage before DB insert:

```text
recordArchivePublishFailure(...)
cleanupStagingAttempt(...)
return false
```

## 6. New Helper Function List

Minimum helper set:

```text
loadThreadData($thread_id)
loadThreadPosts($thread_id)
buildSnippet($thread_data)
collectFiles($posts)
buildArchiveArtifactPlan($thread_id, $posts, $file_list)
archivePath($relative_path)
archiveStagingRoot($thread_id)
archiveStagingPath($thread_id, $relative_path)
writeFileStrict($path, $content)
copyFileStrict($src, $dst)
sha256File($path)
buildArtifactManifest($attempt)
verifyManifestAtRoot($manifest, $root_key)
promoteStagingBundle($manifest)
verifyPublishedManifest($manifest)
cleanupStagingAttempt($attempt)
recordArchivePublishFailure($thread_id, $stage, $details)
insertArchiveRow($thread_id, $snippet, $file_list)
```

`writeFileStrict()` requirement:

```text
file_put_contents return value must equal strlen($content).
```

`copyFileStrict()` requirement:

```text
source exists/readable
destination temp write succeeds
temp size equals source size
temp sha256 equals source sha256
rename succeeds
```

## 7. Staging Directory Shape

C1 local staging directory:

```text
<board>/archive/.stage/<thread_id>-<timestamp>-<pid>/
  manifest.tsv
  res/<thread>.html
  res/<thread>.json
  src/<filename>
  thumb/<filename>
```

Example for `virtuelles`:

```text
virtuelles/archive/.stage/123456-20260703T151659Z-9999/
```

Rules:

```text
- Stage under the current local archive tree.
- Do not stage under NAS paths.
- Do not expose staging as canonical public archive output.
- Cleanup may remove only this attempt's staging directory.
```

## 8. Manifest Schema

Use TSV for C1.

Required columns:

```text
thread_id
artifact_type
relative_path
source_path
staging_path
final_path
size_bytes
sha256
required
created_by_attempt
```

Artifact types:

```text
html
json
src
thumb
```

Manifest rules:

```text
- Every generated HTML/JSON artifact must appear.
- Every non-deleted source media file must appear.
- Every non-deleted thumbnail must appear.
- `created_by_attempt` is false if a final path already existed before promote.
```

## 9. Failure Evidence Shape

C1 failure evidence can be a local text/JSON/TSV record in a project-controlled
or archive-local evidence path. Exact path may be decided during implementation,
but it must not require NAS.

Minimum fields:

```text
timestamp_utc
thread_id
board
stage
reason
source_paths
staging_root
manifest_path
created_staging_paths
created_temp_paths
pre_existing_final_paths
cleanup_attempted
cleanup_skipped
caller_action
```

Caller action values:

```text
live_thread_preserved
manual_archive_aborted
cleanup_loop_stopped
```

## 10. Cleanup Policy

Allowed cleanup:

```text
current attempt staging directory
current attempt temp files
```

Forbidden cleanup:

```text
pre-existing final archive artifacts
NAS artifacts
unrelated archive files
old Phase 3C-1A evidence
```

If final path pre-exists:

```text
Do not delete it on failure.
Record it as pre_existing_final_path.
```

## 11. Verification Checklist

Before any future production deployment:

```text
[ ] php -l archive.php
[ ] php -l functions.php
[ ] php -l mod/pages.php
[ ] grep confirms no unchecked `Archive::archiveThread(...); deletePostPermanent`
[ ] grep confirms no unchecked `Archive::archiveThread(...); mod_delete`
[ ] fixture success case: manifest has expected HTML/JSON/src/thumb rows
[ ] fixture success case: final files match manifest size + sha256
[ ] fixture failure case: missing HTML returns false before DB insert
[ ] fixture failure case: missing media returns false before DB insert
[ ] fixture failure case: caller does not delete live thread
[ ] fixture failure case: pre-existing final artifact is not deleted
[ ] no NAS path introduced in C1
```

## 12. Rollback Plan For Code Patch

Before deployment:

```text
Keep production file backups for:
  /srv/majeur/inc/archive.php
  /srv/majeur/inc/functions.php
  /srv/majeur/inc/mod/pages.php
```

Rollback action:

```text
Restore the three files from backups.
Run php -l on restored files.
Do not delete staging/failure evidence until reviewed.
Do not delete archive artifacts as part of code rollback.
```

Rollback trigger examples:

```text
PHP syntax failure
manual archive path hard-fails unexpectedly
automatic clean path fails unexpectedly
archive index rebuild failure caused by patch
operator observes live-thread deletion after failed archive
```

## 13. Construction Readiness Decision

```text
C1 patch scope is ready for review.
Implementation is not started.
```

Recommended next action after review:

```text
Create a local staging patch branch/work area that applies C1a first:
  caller hard-failure handling + archiveThread strict return contract.
```

Do not start C1b staging/manifest code until C1a call-site safety is reviewed.

## 14. Authorization Boundary

```text
Implementation authorized by this document: NO
Production PHP modification authorized: NO
Dry-run / rsync authorized: NO
NAS / nginx / Docker operation authorized: NO
Approval / Cutover authorized: NO
Freeze / Rollback / Cleanup / Phase 3C-2 / Batch03 authorized: NO
```
