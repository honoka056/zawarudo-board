# Next Session Instruction - Phase 3C-1B Architecture Plan

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1B  
**Instruction ID:** P3C1B-NEXT-SESSION-ARCHITECTURE-PLAN-v1  
**Status:** ADOPTED FOR NEXT SESSION  
**Created UTC:** 2026-07-03T13:55:30Z  

## Objective

Produce a full Architecture Plan for:

```text
Phase 3C-1B - Archive Writer Externalization
```

This is not Sync v2.

The goal is to evaluate whether changing the archive writer output boundary can
replace or supersede the frozen Phase 3C-1A sync route.

## Required Reading Order

```text
1. .ai/ARCHITECTURE_PIVOT_NOTICE_PHASE3C1B_20260703.md
2. .ai/PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ANALYSIS_20260703.md
3. .ai/PROJECT_MAP.md
4. .ai/SESSION_LOG.md
5. .ai/handoff_2026-06-27_archive_src_nas_mirror_plan.md
6. .ai/PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md
7. .ai/phase3c1a-sync-20260702/phase3c1a-strategy-review-dynamic-manifest-20260703.md
```

Production source may be inspected read-only as needed, especially:

```text
/srv/majeur/inc/archive.php
/srv/majeur/inc/functions.php
/srv/majeur/inc/mod/pages.php
/srv/majeur/inc/config.php
/srv/majeur/inc/remote.php
```

NAS Docker/nginx may be inspected read-only as needed, especially:

```text
archive.zawarudo.org nginx-public configuration
/srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}
```

## Frozen Route Boundary

Do not continue engineering work on the old sync route in this session.

```text
P3C1A-SYNC-v1:
  FROZEN / SUPERSEDED CANDIDATE
```

Do not:

```text
- rerun the old dry-run
- regenerate the old 67-file manifest
- optimize the old approval validity policy
- request Real Sync approval
- execute rsync
- enter Phase 3C-1A Stage 3+
```

## Required Architecture Plan Sections

Create a new architecture plan document under `.ai/`, tentatively:

```text
.ai/PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ARCHITECTURE_PLAN_<date>.md
```

The plan must include:

```text
1. Current State
2. Target Architecture
3. Gap Analysis
4. Candidate Options
5. Risk Analysis
6. Migration Strategy
7. Rollback Strategy
8. Verification Strategy
9. Cutover Plan
10. Decision Gate / Recommendation
```

## Required Candidate Options

Evaluate at least:

```text
Option A: Direct write to NAS Public Archive Tree
  /srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}

Option B: Archive Storage Backend abstraction
  explicit PHP storage adapter for put/stat/verify/delete/list behavior

Option C: Local Staging + Verified Publish
  build archive bundle locally, publish to NAS, verify, then commit DB/delete live thread

Option D: Additional viable alternative
  e.g. VPS-mounted NAS tree, queue worker, hybrid local+remote publish, or other option discovered during review
```

For each option evaluate:

```text
- modification scope
- reliability
- impact on existing code
- maintenance cost
- future extensibility
- failure behavior
- rollback complexity
- operational burden
```

## Non-Negotiable Safety Questions

The architecture plan must answer:

```text
1. What exactly must pass before Archive::archiveThread() returns success?
2. How is live-thread deletion prevented after incomplete external publish?
3. Where are archived HTML, JSON, original media, and thumbnails written?
4. What is the canonical public URL after externalization?
5. What happens to /srv/majeur/virtuelles/archive/{res,src,thumb}?
6. How are featureThread(), deleteFeatured(), purgeArchive(), and index rebuild handled?
7. What is the rollback path if external publish fails mid-thread?
8. What is the rollback path if the new writer is deployed and then rejected?
9. What evidence proves that a generated archive exists on NAS before deleting the live thread?
10. What old Phase 3C-1A artifacts remain useful as baseline evidence?
```

## Explicitly Forbidden

```text
Real Sync / rsync
Dry-run execution unless separately requested for a read-only architecture audit
Production PHP edits
nginx edits
Docker edits
NAS writes/deletes
Cloudflare changes
cron/systemd timer creation
Freeze / Rollback / Cleanup
Phase 3C-2
Batch03
```

## Required End State

At the end of the next session:

```text
1. Architecture Plan created.
2. PROJECT_MAP updated.
3. SESSION_LOG updated.
4. Single recommendation recorded:
   - Continue Phase 3C-1B with selected option, OR
   - Return to P3C1A-SYNC route, OR
   - HOLD for missing information.
```

No implementation should be performed in the architecture-plan session.
