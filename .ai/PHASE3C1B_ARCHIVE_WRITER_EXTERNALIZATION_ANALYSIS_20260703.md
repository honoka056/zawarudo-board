# Phase 3C-1B Archive Writer Externalization Analysis

**Project:** Zawarudo Board archive storage migration  
**Date:** 2026-07-03  
**Status:** ANALYSIS COMPLETE - NO PRODUCTION CHANGE  
**Scope:** Freeze old sync track for now; analyze archive generation logic and writer externalization direction.  

## Decision Boundary

```text
P3C1A-SYNC-v1 status for now:
  FROZEN / HOLD

Reason:
  The sync track treats new archive output as drift. Since archive generation
  continues dynamically, repeated manifest/dry-run cycles do not solve the
  underlying writer-path problem.

New investigation direction:
  Phase 3C-1B - Archive Writer Externalization
```

This document does not authorize real sync, dry-run, production PHP changes,
nginx changes, Docker changes, NAS changes, cleanup, rollback, Freeze,
Phase 3C-2, or Batch03.

## Target External Archive Tree Under Review

Public NAS archive root currently exists:

```text
/srv/ssd-public/archive/virtuelles/archive/
  res/
  src/
  thumb/
```

Observed on NAS:

```text
res   files=3656
src   files=100320
thumb files=112378
```

This is served by `archive.zawarudo.org` through NAS Docker nginx-public:

```text
server_name archive.zawarudo.org
root /srv/ssd-public/archive
URL path /virtuelles/archive/ -> /srv/ssd-public/archive/virtuelles/archive/
```

## Archive Generation Entry Points

### Automatic overflow cleanup

`clean()` archives overflow threads when archive mode is enabled:

```text
/srv/majeur/inc/functions.php:1899 clean()
/srv/majeur/inc/functions.php:1915 Archive::archiveThread($post['id'])
/srv/majeur/inc/functions.php:1916 deletePostPermanent($post['id'], false, false)
```

Early-404 overflow uses the same pattern:

```text
/srv/majeur/inc/functions.php:1942 Archive::archiveThread($post['thread_id'])
/srv/majeur/inc/functions.php:1943 deletePostPermanent($post['thread_id'], false, false)
```

Critical implication:

```text
If archiveThread reports success incorrectly, the live thread can be deleted
after an incomplete archive write.
```

### Manual moderator archive action

Moderator action also calls the same archive function:

```text
/srv/majeur/inc/mod/pages.php:3890 Archive::archiveThread($post)
/srv/majeur/inc/mod/pages.php:3891 mod_delete($board, false, $post)
```

So automatic and manual archive paths share the same writer boundary.

## Current Archive Writer Flow

Core function:

```text
/srv/majeur/inc/archive.php:11 Archive::archiveThread($thread_id)
```

Observed logical order:

```text
1. Check archive enabled.
2. Query OP post and verify it is a thread.
3. Build snippet from subject/body.
4. Query OP + replies.
5. For OP:
   - read live thread HTML from board res
   - rewrite src/href/player links into archive paths
   - strip post forms/report widgets
   - write archived thread HTML to archive/res
6. For each post:
   - read live JSON thread file
   - rewrite res path into archive/res path
   - write archived JSON to archive/res
   - copy each original file from live src to archive/src
   - copy each thumbnail from live thumb to archive/thumb
   - append file metadata to file_list
7. Insert row into archive_<board>.
8. Optionally feature thread by trip.
9. Optionally purge archive.
10. Rebuild archive index.
11. Return true.
```

Concrete write points:

```text
HTML:
  /srv/majeur/inc/archive.php:69
  @file_put_contents($board['dir'] . $config['dir']['archive'] . $config['dir']['res'] . ...)

JSON:
  /srv/majeur/inc/archive.php:79
  @file_put_contents($board['dir'] . $config['dir']['archive'] . $config['dir']['res'] . ...)

Original media:
  /srv/majeur/inc/archive.php:86
  @copy($board['dir'] . $config['dir']['img'] . $f->file,
        $board['dir'] . $config['dir']['archive'] . $config['dir']['img'] . $f->file)

Thumbnail:
  /srv/majeur/inc/archive.php:87
  @copy($board['dir'] . $config['dir']['thumb'] . $f->thumb,
        $board['dir'] . $config['dir']['archive'] . $config['dir']['thumb'] . $f->thumb)

Archive DB insert:
  /srv/majeur/inc/archive.php:99-104

Archive index rebuild:
  /srv/majeur/inc/archive.php:117
  /srv/majeur/inc/archive.php:307 file_write(... archive/index.html ...)
```

## Directory Assumptions

Board open/init creates local archive directories:

```text
/srv/majeur/inc/functions.php:586 archive/
/srv/majeur/inc/functions.php:589 archive/src/
/srv/majeur/inc/functions.php:592 archive/thumb/
/srv/majeur/inc/functions.php:595 archive/res/
```

Config names:

```text
/srv/majeur/inc/config.php:1603 $config['dir']['archive'] = 'archive/'
/srv/majeur/inc/config.php:1659 $config['archive']['threads'] = true
/srv/majeur/inc/config.php:1669 $config['archive']['lifetime'] = false
/srv/majeur/inc/config.php:1676 $config['archive']['cron_job']['archiving'] = false
/srv/majeur/inc/config.php:1678 $config['archive']['cron_job']['purge'] = false
```

Because `archive/lifetime` is false, `purgeArchive()` normally returns early.

## Existing Remote Abstraction Is Insufficient

`file_write()` has a `remote://` hook:

```text
/srv/majeur/inc/functions.php:728-734
```

It calls `Remote::write()`:

```text
/srv/majeur/inc/remote.php:44-58
```

But the current archive writer does not mostly use `file_write()` for thread
artifacts. It uses direct `@file_put_contents()`, `@copy()`, and `@unlink()`.

Also, `Remote` only provides write/send. It does not provide:

```text
- copy local file to remote with verification
- stat remote file
- sha256 remote file
- read remote file for feature/mod archive flows
- unlink remote file
- list remote directory
- transactional staging/promotion
```

Therefore, the existing `remote://` mechanism is not enough for full archive
writer externalization.

## Related Feature / Mod Archive Paths

Feature and mod archive flows read from archive and copy to another local tree:

```text
/srv/majeur/inc/archive.php:173 featureThread()
/srv/majeur/inc/archive.php:188 read archive/res HTML
/srv/majeur/inc/archive.php:196 write featured/mod_archive res HTML
/srv/majeur/inc/archive.php:199 copy archive/src -> featured/mod_archive/src
/srv/majeur/inc/archive.php:200 copy archive/thumb -> featured/mod_archive/thumb
```

Deletion uses local unlink:

```text
/srv/majeur/inc/archive.php:224 deleteFeatured()
/srv/majeur/inc/archive.php:234-239 unlink featured/mod_archive files
```

If only `archive/` is externalized and `featured/` / `mod_archive/` remain
local, these paths need explicit handling because they currently read local
archive files.

## Current Safety Problems In Writer Logic

The current archive generation code is tolerant of filesystem failure in the
wrong places:

```text
- @file_get_contents suppresses read errors.
- @file_put_contents suppresses write errors.
- @copy suppresses copy errors.
- return values are not checked.
- DB insert can happen after missing/incomplete archive artifacts.
- clean() deletes the original live thread immediately after archiveThread().
```

This is acceptable only when local filesystem writes are assumed reliable. It
is not acceptable for network or remote storage without a stronger success
contract.

## Externalization Design Requirement

Changing the destination to NAS public archive should be treated as a writer
contract change:

```text
archiveThread success must mean:
  - archived HTML written
  - archived JSON written
  - every original media file published
  - every thumbnail published
  - archive index published or explicitly deferred
  - remote presence/size/SHA256 verification passed for media
  - archive DB insert completed only after required artifacts are safe
```

Failure must mean:

```text
  - do not delete the live thread
  - do not leave an archive DB row that claims success for missing artifacts
  - record actionable failure evidence
```

## Candidate Architecture

### Option A - Mount NAS public archive tree on VPS

Model:

```text
VPS mounts NAS /srv/ssd-public/archive/virtuelles/archive
Archive::archiveThread writes filesystem paths into the mounted tree.
```

Pros:

```text
- Smallest code diff.
- Existing file_put_contents/copy semantics mostly continue.
```

Cons:

```text
- Network filesystem availability directly affects posting/cleanup.
- Current suppressed write errors still need fixing.
- Harder to make success atomic.
```

### Option B - PHP ArchiveStorage backend over SFTP/SCP/SSH

Model:

```text
Archive::archiveThread writes through a storage adapter:
  putContent()
  putFile()
  exists()
  stat()
  sha256()
  delete()
```

Pros:

```text
- Explicit storage boundary.
- Can verify remote artifacts before DB insert and live-thread deletion.
- Does not require a network mount.
```

Cons:

```text
- Larger PHP change.
- Needs careful credential and timeout handling.
- Existing Remote class is not enough.
```

### Option C - Local staging + verified publish

Model:

```text
1. Build complete archive bundle locally in staging.
2. Publish bundle to NAS public archive tree.
3. Verify NAS result.
4. Insert archive DB row.
5. Allow caller to delete original live thread.
```

Pros:

```text
- Best failure behavior.
- Keeps generation separate from publish.
- Natural place to produce evidence/logging.
```

Cons:

```text
- More design work.
- Needs cleanup policy for failed staging bundles.
```

Reviewer preference:

```text
Option C as the safest design target, possibly implemented with an
ArchiveStorage backend internally.
```

## Direct Path Replacement Risk

A direct patch such as:

```text
$board['dir'] . 'archive/src/'
->
/srv/ssd-public/archive/virtuelles/archive/src/
```

is not enough by itself. It would not address:

```text
- suppressed copy/write failures
- remote verification
- DB row ordering
- live-thread deletion after partial archive
- archive index location and URL behavior
- feature/mod archive reads from local archive
- rollback from partial external publish
```

## Recommended Next Step

Do not resume the old P3C1A sync track first.

Next recommended governance artifact:

```text
Phase 3C-1B Archive Writer Externalization Design Review
```

It should decide:

```text
1. Canonical destination:
   /srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}

2. Access method:
   NAS mount vs PHP storage backend vs local staging + publish.

3. URL model:
   Keep existing /virtuelles/archive/... on VPS, redirect to archive.zawarudo.org,
   or make archive.zawarudo.org the canonical archive host.

4. Success contract:
   What must be verified before archiveThread returns success.

5. Failure behavior:
   How to prevent live thread deletion on incomplete external archive.

6. Scope boundary:
   archive only, or archive + featured + mod_archive.
```

## Authorization Boundary

```text
Real Sync executed: NO
Dry Run executed: NO
Production PHP modified: NO
NAS modified: NO
nginx/Docker modified: NO
Freeze / Rollback / Cleanup / Phase 3C-2 / Batch03 entered: NO
```
