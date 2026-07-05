# Architecture Pivot Notice - Phase 3C-1B

**Project:** Zawarudo Board archive storage migration  
**Notice ID:** P3C-ARCH-PIVOT-20260703-001  
**Timestamp UTC:** 2026-07-03T13:55:30Z  
**Status:** ADOPTED FOR HANDOFF  

## Summary

During Phase 3C-1A execution preparation, the project re-examined the archive
lifecycle and found that the main complexity is not the sync mechanism itself.
The complexity comes from the current Archive Writer behavior:

```text
Archive generation writes new archive output locally under:
  /srv/majeur/virtuelles/archive/{res,src,thumb}
```

As long as archive generation continues to write locally, any static sync
baseline can drift. A dynamic manifest can reduce approval friction, but it
does not remove the underlying local-output dependency.

Therefore, the project is pausing further engineering investment in the
Phase 3C-1A sync execution path and prioritizing Archive Writer
Externalization feasibility.

## Route Status

```text
Phase 3C / P3C1A-SYNC route:
  FROZEN / SUPERSEDED CANDIDATE

Meaning:
  Existing documents, evidence, reviews, manifests, dry-runs, and gate records
  are preserved as historical baseline. They are not deleted, rewritten, or
  treated as invalid work. They are simply no longer the active engineering
  path until the new architecture review concludes.
```

This is a route freeze, not a production Freeze / Observation Window.

## Frozen Artifacts

The following remain preserved historical artifacts:

```text
.ai/PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md
.ai/PHASE3C1A_PROGRESS_BRIEF_20260702.md
.ai/phase3c1a-sync-20260702/
  P3C1A-SYNC-v1_RUNBOOK.md
  local-new-archive-files-source-manifest.tsv
  nas-pre-sync-missing-report.tsv
  dry-run-evidence.md
  rsync-dry-run-*.txt
  real-sync-execution-approval-gate.md
  approved-real-sync-command.txt
  approval-validity-policy.md
  execution-time-checklist.md
  real-sync-execution-package.md
  execution-kickoff-review-20260703.md
  phase3c1a-strategy-review-dynamic-manifest-20260703.md
```

## Pivot Rationale

```text
1. Phase 3C-1A static baseline drifted from 67 files to 218 files before
   execution approval.
2. That drift is expected behavior while archive generation remains active.
3. Dynamic Manifest / Execution-time Snapshot is safer than Static Manifest,
   but it is still a sync-layer workaround.
4. NAS already hosts a public archive tree at:
   /srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}
5. The more fundamental question is whether Archive::archiveThread() should
   publish directly to the external archive tree or through a verified storage
   backend.
```

## New Active Workstream

```text
Phase 3C-1B:
  Archive Writer Externalization

This is not Sync v2.
This is a new architecture branch focused on changing the archive writer
boundary so new archive output does not first accumulate as unsynced local VPS
state.
```

## Required Next Artifact

The next session should produce a full Architecture Plan for Phase 3C-1B.

Required sections:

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

Candidate options must include at least:

```text
Option A: Direct write to NAS Public Archive Tree
Option B: Archive Storage Backend abstraction
Option C: Local Staging + Verified Publish
Option D: Additional viable alternative, if discovered during review
```

Each option must evaluate:

```text
- modification scope
- reliability
- impact on existing code
- maintenance cost
- future extensibility
- failure behavior
- rollback complexity
```

## Re-entry Rule For Old Sync Route

Do not resume P3C1A-SYNC execution work by default.

Re-entry to the old sync route requires an explicit reviewer decision after
Phase 3C-1B architecture review, for example:

```text
Decision: resume P3C1A-SYNC because Archive Writer Externalization is rejected,
deferred, or too risky for the current migration phase.
```

Without that decision, the active safe resume point is Phase 3C-1B architecture
planning, not the old Real Sync Execution Approval path.

## Authorization Boundary

```text
Real Sync authorized: NO
Dry Run authorized: NO
Production PHP modification authorized: NO
NAS modification authorized: NO
nginx / Docker modification authorized: NO
Freeze / Rollback / Cleanup / Phase 3C-2 / Batch03 authorized: NO
```
