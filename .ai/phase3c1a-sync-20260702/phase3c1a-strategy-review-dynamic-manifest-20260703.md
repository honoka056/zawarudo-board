# Phase 3C-1A Strategy Review - Static vs Dynamic Manifest

**Review ID:** P3C1A-STRATEGY-REVIEW-DYNAMIC-MANIFEST-20260703-001  
**Rule ID:** P3C1A-SYNC-v1  
**Gate ID:** P3C1A-REAL-SYNC-APPROVAL-20260702-001  
**Reviewer:** Codex  
**Timestamp UTC:** 2026-07-03T13:28:57Z  
**Status:** STRATEGY REVIEW COMPLETE - RECOMMEND DYNAMIC MANIFEST  

## Scope

This review evaluates only one strategy question:

```text
Should Phase 3C-1A continue using a Static Manifest fixed to the 2026-07-02
67-file snapshot, or adopt a Dynamic Manifest / Execution-time Snapshot model?
```

This review does not authorize real sync, approval, Freeze, rollback, cleanup,
Phase 3C-2, Batch03, cron/systemd timer creation, or production / PHP / nginx /
Docker / Cloudflare / NAS configuration changes.

## Inputs

```text
Existing strategy: PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md
Existing runbook: phase3c1a-sync-20260702/P3C1A-SYNC-v1_RUNBOOK.md
Approval validity: phase3c1a-sync-20260702/approval-validity-policy.md
Execution checklist: phase3c1a-sync-20260702/execution-time-checklist.md
Kickoff review: phase3c1a-sync-20260702/execution-kickoff-review-20260703.md
```

The 2026-07-03 kickoff review found:

```text
Static baseline expected count: 67
Observed local count: 218

Static baseline expected bytes: 80168019
Observed local bytes: 124526215

Static baseline latest mtime upper bound: 2026-07-01 23:49:52Z
Observed latest mtime: 2026-07-02 17:58:04.115773052Z
```

The NAS read-only check for the original 67-file manifest still passed:

```text
original manifest total: 67
missing: 67
present: 0
mismatch: 0
type_conflict: 0
```

## Option A - Static Manifest

Definition:

```text
Manifest, NAS pre-sync report, dry-run evidence, command review, and approval
anchor remain bound to one fixed file set collected before the execution
session.
```

Strengths:

```text
- Simple evidence chain.
- Strong immutability semantics for a single approved snapshot.
- Easy to detect any change from the approved 67-file scope.
```

Weaknesses:

```text
- Incompatible with an active archive writer that keeps producing new files.
- Any new archive output voids V2/V3/V4 before approval can be issued.
- Encourages repeated HOLD states even when the correct operational response
  is to include the new output in the next reviewed sync scope.
- Treats normal production archive generation as exceptional drift instead of
  as the expected input to the sync rule.
```

Reviewer finding:

```text
Static Manifest is still safe for a one-time frozen snapshot, but it is not a
good Phase 3C-1A operating model while archive generation remains active.
```

## Option B - Dynamic Manifest / Execution-time Snapshot

Definition:

```text
The approved sync scope is collected at the start of the execution session.
Manifest collection, NAS pre-sync report, dry-run, review, approval, and real
sync all occur in the same operational session and are anchored to that fresh
snapshot.
```

Recommended workflow:

```text
1. Execution Session starts.
2. Build a fresh local manifest from current /srv/majeur/virtuelles/archive/src.
3. Build a fresh NAS pre-sync report for exactly that manifest.
4. Run dry-run for exactly that manifest/scope.
5. Review dry-run and command shape.
6. Operator issues approval in the same session.
7. Operator executes real sync in the same session.
8. Post-sync verification is performed against the execution-time manifest.
```

Strengths:

```text
- Models current production reality: archive output may grow between days.
- Avoids binding approval to stale daily snapshots.
- Keeps safety properties at the correct boundary: the execution-time snapshot.
- Preserves no-delete and no-overwrite behavior.
- Allows same-name mismatch/type conflict to remain a hard blocker.
- Fits approval-validity-policy.md §7 same-session and clock model better than
  a long-lived static approval anchor.
```

Risks:

```text
- Evidence generation and review must happen quickly and in order.
- Approval must name the fresh manifest hash/count/bytes, not the old 67-file
  baseline.
- If archive generation occurs between manifest and execution, the run must
  either exclude the new files explicitly or HOLD and rebuild the snapshot.
- The command must be constrained so the real sync cannot silently include files
  outside the reviewed execution-time manifest.
```

Required guardrails:

```text
G1. The execution-time manifest is the only approved file set.
G2. Approval names the manifest SHA256, file count, total bytes, latest mtime,
    NAS missing count, mismatch count, type conflict count, and command hash.
G3. Dry-run itemized filename set must equal the manifest filename set that is
    missing on NAS.
G4. Real sync output filename set must equal the approved dry-run filename set.
G5. Same-name NAS mismatch or type conflict remains NO-GO.
G6. No delete, overwrite, append, inplace, or source removal flags.
G7. Stage 1, review, approval, and execution occur in the same session.
G8. If Clock A exceeds the chosen short freshness window before execution,
    recount and rerun NAS pre-sync/dry-run, or HOLD.
G9. New files created after the execution-time manifest are not part of the
    approved attempt. They become the next Dynamic Manifest scope.
G10. Post-sync verification is keyed to the approved execution-time manifest,
     not to a historical static manifest.
```

Reviewer finding:

```text
Dynamic Manifest is the better Phase 3C-1A strategy if archive generation is
expected to continue during the broader migration window.
```

## Recommendation

```text
Recommendation: adopt Dynamic Manifest / Execution-time Snapshot for the next
Phase 3C-1A sync attempt.
```

This should be treated as a strategy change, not as a direct continuation of
the 2026-07-02 67-file Real Sync Gate.

Recommended next governance action:

```text
Create P3C1A-SYNC-v1.1 or P3C1A-SYNC-v2 artifacts that supersede the static
67-file approval anchor for future execution sessions.
```

Minimum artifact updates:

```text
- Dynamic Manifest runbook or addendum.
- Updated approval validity policy where the anchor is "current execution-time
  manifest" rather than the fixed 67-file baseline.
- Updated execution-time checklist.
- New real-sync execution package keyed to dynamic snapshot semantics.
- New approval gate review after a fresh dry-run.
```

## Decision

```text
Decision: HOLD current static 67-file execution path.

Reason:
  The static baseline has already drifted and is likely to drift repeatedly
  while production archive generation remains active.

Strategy direction:
  GO to Dynamic Manifest artifact revision.

Execution authorization:
  NO. This review does not approve dry-run or real sync.
```

## Safe Resume Point

```text
Next safe resume point:
  Draft Dynamic Manifest / Execution-time Snapshot artifact revision for
  Phase 3C-1A.

Do not resume by rerunning the old 67-file dry-run unless the reviewer
explicitly chooses to preserve the Static Manifest model.
```

## Authorization Boundary

```text
Real Sync executed: NO
Dry Run executed: NO
Operator Approval requested: NO
Freeze / Rollback / Cleanup / Phase 3C-2 / Batch03 entered: NO
Production / PHP / nginx / Docker / Cloudflare / NAS modified: NO
```
