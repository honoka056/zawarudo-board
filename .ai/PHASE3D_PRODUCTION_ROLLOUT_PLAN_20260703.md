# Phase 3D Production Rollout Plan

Status: DRAFT
Date: 2026-07-03
Phase: Phase 3D Production Rollout
Previous phase: Phase 3C-2 Storage Backend Externalization Reference
Implementation

## 1. Governance

Phase 3C-2 is CLOSED / IMPLEMENTATION VERIFIED.

Reference Implementation decisions:

```text
C2-RI-01 Backend Interface: PASS
C2-RI-02 Backend Selection: PASS
C2-RI-03 Manifest vNext: PASS
C2-RI-04 SSH/SFTP Harness: PASS
C2-RI-05 Optional Dual-write: PASS
C2-RI-06 Rehearsal: PASS
```

Phase 3D is deployment engineering, not Reference Implementation.

This document is planning only. It does not authorize:

```text
production external backend activation
NAS write
SSH/SFTP production write
nginx change
Docker change
DB schema change
public URL change
C3 / object storage work
transaction persistence / resume / queue / async retry
cleanup or deletion of existing local archive files
```

## 2. Objective

Define a controlled path from the verified Phase 3C-2 RI to production
rollout.

The rollout must prove that production archive writes can keep the local
archive tree primary while optionally writing an external replica and recording
manifest/evidence suitable for rollback and review.

## 3. Current Production Baseline

Current verified production code:

```text
/srv/majeur/inc/archive.php
sha256: 5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
```

Current local source-of-truth rule:

```text
Local archive tree remains primary and authoritative.
purgeArchive(), featureThread(), deleteFeatured(), buildArchiveIndex(), and
nginx public reads continue to consume local archive files.
Public archive URLs do not change in Phase 3D planning.
```

Important readiness finding:

```text
C2-RI-04 implemented a disabled SSH/SFTP harness only.
It is fail-closed and not a production-capable transport implementation.
If production enables external_dual_write_enabled with only the current
harness, local publish can still succeed, but the external leg will fail and
the manifest will record external failure.

Therefore, true production external PASS requires a separate reviewed
deployment patch/gate for production-capable transport activation.
```

## 4. Rollout Principles

Phase 3D must preserve these invariants:

```text
local leg is primary
external leg is optional until separately promoted
external failure must not delete live threads when local archive succeeds
external failure must be visible in manifest/evidence
rollback is disabling the external leg
local archive behavior must remain valid after rollback
secrets never enter git, docs, manifest, or evidence
```

Rollout is gated one step at a time. Each step must be:

```text
small
reviewable
rollbackable
independently verifiable
```

## 5. Proposed Phase 3D Gates

### 3D-G0 Planning Review

Goal:

```text
Approve or adjust this rollout plan.
```

Exit criteria:

```text
Reviewer verdict: APPROVED / ADJUST / REJECT.
No implementation before approval.
```

### 3D-G1 Readiness Audit

Goal:

```text
Audit current production config, board archive paths, archive permissions,
existing local archive tree, existing .stage/.evidence retention, current
external backend readiness, and secret-handling location.
```

Allowed:

```text
read-only filesystem checks
read-only config shape checks with secrets redacted
read-only archive manifest/evidence inventory
read-only production hash verification
```

Forbidden:

```text
config write
archive.php change
NAS write
external backend activation
nginx/Docker/DB/public URL change
```

Exit criteria:

```text
readiness report written
production hash recorded
secret storage path policy documented without secrets
blockers listed
```

### 3D-G2 Production Transport Patch Plan

Goal:

```text
Decide whether Phase 3D will implement a production-capable SSH/SFTP transport
or defer true external PASS to a later phase.
```

Required decision:

```text
Option A: planning-only, no production external activation.
Option B: implement production-capable SSH/SFTP backend as a separately
          authorized deployment-engineering patch.
Option C: reject SSH/SFTP for rollout and return to architecture review.
```

Exit criteria:

```text
Reviewer selects A, B, or C.
No code change unless a later patch-specific START gate is granted.
```

### 3D-G3 Non-Production Production-Like Pilot

Goal:

```text
Run a production-like pilot outside the real production archive tree.
```

Requirements:

```text
local primary leg PASS
external optional leg PASS or explicitly accepted FAIL depending on G2 decision
manifest written
failure evidence path verified
rollback by disabling external leg verified
no public URL change
no production archive tree mutation unless separately approved
```

Exit criteria:

```text
pilot evidence package PASS
rollback evidence PASS
reviewer approval before any production activation
```

### 3D-G4 Limited Production Pilot

Goal:

```text
Enable the smallest possible production pilot for one reviewer-selected archive
attempt or controlled path.
```

Preconditions:

```text
G1 PASS
G2 resolved
G3 PASS
rollback command/procedure approved
observation checklist approved
operator window approved
secret path confirmed outside git/docs
```

Expected verification:

```text
local artifact PASS
external artifact PASS if production transport is enabled
manifest records local and external legs
public local archive URL still works
archive DB and index behavior unchanged
no unintended nginx/Docker/DB/public URL change
rollback disable tested after pilot
```

Stop conditions:

```text
local archive failure
live thread deletion risk
manifest write failure
evidence write failure
external failures above reviewer-approved threshold
secret exposure
unexpected production path mutation
```

### 3D-G5 Observation Window

Goal:

```text
Observe production behavior after limited pilot.
```

Minimum evidence:

```text
archive attempt manifests
failure evidence, if any
production archive.php hash
local artifact checks
external artifact checks, if applicable
public URL checks
PHP error log review
operator notes
rollback readiness statement
```

Promotion rule:

```text
No broader rollout until observation window is reviewer-accepted.
```

### 3D-G6 Rollout Expansion Decision

Goal:

```text
Decide whether to expand, hold, adjust, or reject production rollout.
```

Allowed decisions:

```text
EXPAND: authorize a narrowly scoped next rollout batch.
HOLD: keep local-only or pilot-only state pending more evidence.
ADJUST: modify plan/spec before further activation.
REJECT: disable external leg and keep local-only archive behavior.
```

## 6. Rollback Plan

Primary rollback:

```text
Set external_dual_write_enabled=false.
Confirm new manifests return to local-only legs.
Confirm local archive writes still pass.
```

Code rollback, only if a deployment patch changed code:

```text
restore reviewed pre-patch archive.php backup
run php -l
verify production hash
run local archive behavior verification
record rollback evidence
```

Data rollback:

```text
Do not delete external artifacts automatically.
Do not delete local archive artifacts automatically.
External artifact cleanup requires a separate reviewed cleanup plan.
```

## 7. Evidence Package Shape

Each Phase 3D execution gate must produce an evidence record containing:

```text
gate id
operator
reviewer
timestamp UTC
production archive.php sha256
configuration redaction statement
local path tested
external target descriptor without secrets
manifest path
evidence path, if any
local verification result
external verification result, if applicable
public URL verification result
rollback verification result
stop condition result
verdict
```

Secrets are forbidden in evidence.

## 8. Proposed Patch / Gate Series

This is a proposal only:

```text
3D-G0 Rollout Plan Review
3D-G1 Readiness Audit
3D-G2 Production Transport Patch Plan
3D-G3 Non-Production Production-Like Pilot
3D-G4 Limited Production Pilot
3D-G5 Observation Window
3D-G6 Rollout Expansion Decision
```

No gate implies authorization for the next gate. Each gate requires explicit
reviewer START.

## 9. Open Questions

Q-3D-1:

```text
Will Phase 3D implement production-capable SSH/SFTP transport, or is Phase 3D
limited to planning and readiness only?
```

Q-3D-2:

```text
Which production target is approved for the first external write pilot?
```

Q-3D-3:

```text
Where will SSH/SFTP credentials live, and which operator owns rotation and
revocation?
```

Q-3D-4:

```text
What observation window length is required before rollout expansion?
```

Q-3D-5:

```text
What external failure threshold is acceptable while the external leg remains
optional?
```

## 10. Current Verdict

Phase 3D Production Rollout Planning has started.

This draft does not authorize production activation.

Next required reviewer decision:

```text
Review PHASE3D_PRODUCTION_ROLLOUT_PLAN_20260703.md.
Verdict: APPROVED / ADJUST / REJECT.
If APPROVED, authorize 3D-G1 Readiness Audit separately.
```

