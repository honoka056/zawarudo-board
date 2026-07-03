# Next Session Instruction - Phase 3C-1B-C1 Patch Scope

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1B-C1  
**Instruction ID:** P3C1B-C1-NEXT-SESSION-PATCH-SCOPE-v1  
**Status:** ADOPTED FOR NEXT SESSION  
**Created UTC:** 2026-07-03T14:38:33Z  

## Objective

Prepare C1 patch scope for:

```text
Verified Publish Flow on the existing/local archive writer boundary.
```

This is still not NAS path replacement.

## Required Reading Order

```text
1. .ai/PHASE3C1B_C1_IMPLEMENTATION_PLAN_20260703.md
2. .ai/PHASE3C1B_ARCHIVE_REWRITE_DRAFT_REVIEW_20260703.md
3. .ai/PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ARCHITECTURE_PLAN_20260703.md
4. .ai/ARCHITECTURE_PIVOT_NOTICE_PHASE3C1B_20260703.md
5. .ai/PROJECT_MAP.md
6. .ai/SESSION_LOG.md
```

Reference draft:

```text
/home/linne056/codex-test/archive_rewrite_phase3c1b_draft.php
```

Reference production files, read-only unless implementation is explicitly
requested:

```text
/srv/majeur/inc/archive.php
/srv/majeur/inc/functions.php
/srv/majeur/inc/mod/pages.php
```

## Scope

Patch scope must prioritize:

```text
Priority 1:
  clean() / mod_archive_thread() must treat archiveThread() false as hard
  failure. No deletePostPermanent() or mod_delete() after failed archive.

Priority 2:
  Before final path publish, write per-thread staging dir, verify manifest /
  sha256 / file count, then atomic-ish promote.

Priority 3:
  Cleanup policy may clean only current staging/temp artifacts and must not
  delete pre-existing final archive artifacts.
```

## Required Output

Create or update a planning artifact that defines:

```text
- exact files to patch
- exact functions to patch
- call-site failure behavior
- new helper function list
- staging directory shape
- manifest schema
- failure evidence shape
- verification checklist
- rollback plan for code patch
```

## Explicitly Forbidden Unless User Gives New Instruction

```text
Production PHP edits
Dry-run / rsync
NAS / nginx / Docker operations
Approval / Cutover
Freeze / Rollback / Cleanup
Phase 3C-2 / Batch03
```

## Stop Point

Stop after patch scope is complete.

Do not implement unless the user explicitly asks for implementation in the next
turn.
