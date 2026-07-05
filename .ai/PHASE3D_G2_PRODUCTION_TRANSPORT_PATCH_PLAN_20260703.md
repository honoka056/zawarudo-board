# Phase 3D-G2 Production Transport Patch Plan

Status: DRAFT - AWAITING REVIEWER VERDICT
Date: 2026-07-03
Gate: 3D-G2 Production Transport Patch Plan
Scope: deployment-engineering patch plan only

## 1. Authorization

Reviewer decision:

```text
Phase 3D-G1: PASS
Readiness Audit: COMPLETE
Production External Activation: NOT READY
Blockers: Confirmed
Current Active Patch: None
Next Authorized Work: 3D-G2 Production Transport Patch Plan
No rollout authorization granted.
```

This document does not authorize implementation, production activation, or
rollout.

## 2. Problem Statement

Phase 3C-2 proved the backend interface, manifest leg model, optional
dual-write policy, and rehearsal pipeline.

3D-G1 confirmed that production external activation is not ready:

```text
Production-capable SSH/SFTP transport is not implemented/activated.
External backend configuration is absent.
Secret storage path and operator ownership are not approved.
No production pilot target has been selected.
.stage/.evidence creation on first production pilot must be observed.
```

Current production code contains a disabled/fail-closed SSH/SFTP harness. It
is useful for interface validation and rehearsal, but it cannot produce a true
production external PASS.

## 3. Required Decision

The Phase 3D rollout plan required one of three choices:

```text
Option A: planning-only, no production external activation.
Option B: implement production-capable SSH/SFTP backend as a separately
          authorized deployment-engineering patch.
Option C: reject SSH/SFTP for rollout and return to architecture review.
```

## 4. Option Assessment

### Option A - Planning Only

Result:

```text
No production external activation.
Phase 3D can stop after readiness documentation.
External dual-write remains disabled or fail-closed.
```

Pros:

```text
lowest immediate risk
no secret handling needed
no production transport implementation risk
```

Cons:

```text
does not advance to a real external PASS
does not unblock limited production pilot
leaves Phase 3D without deployable external replica capability
```

### Option B - Production-Capable SSH/SFTP Backend

Result:

```text
Add production-capable SSH/SFTP push transport behind explicit configuration,
with external dual-write still disabled by default.
```

Pros:

```text
matches the frozen C2 transport decision
preserves local primary behavior
keeps rollback simple by disabling external_dual_write_enabled
allows a non-production production-like pilot before limited production pilot
```

Cons:

```text
introduces credential and remote-write risk
requires strict timeout and verification handling
requires reviewer-approved secret path and pilot target
```

### Option C - Return To Architecture Review

Result:

```text
Reject SSH/SFTP for rollout and reopen transport architecture.
```

Pros:

```text
appropriate if SSH/SFTP operational risk is unacceptable
allows reconsidering mount, object storage, or a queue-based design
```

Cons:

```text
delays rollout
reopens architecture after C2 was already frozen and verified
likely moves work toward C3 or a new phase
```

## 5. Recommended Decision

Recommended option:

```text
Option B: implement production-capable SSH/SFTP backend as a separately
authorized deployment-engineering patch series.
```

Rationale:

```text
The frozen C2 specification selected SSH/SFTP push as the first transport
shape.
C2-RI already proved optional external leg semantics.
Phase 3D can keep rollout conservative by implementing transport behind
explicit config, keeping external_dual_write_enabled=false by default, and
requiring non-production pilot evidence before any production pilot.
```

This recommendation does not authorize implementation.

## 6. Patch Series Proposal

All patches are proposed only. Each requires separate START and reviewer PASS.

### 3D-T01 Secret Path And Config Contract

Goal:

```text
Define production config keys and secret path policy without writing secrets
to git/docs/manifests/evidence.
```

Allowed:

```text
document config key names
document required secret file permissions
document redaction requirements
add config reader shape if explicitly authorized
```

Forbidden:

```text
real credentials in repo/docs
external write
NAS write
rollout activation
```

Verification:

```text
secret keys are redacted
missing config fails closed
external_dual_write_enabled remains false by default
```

Rollback:

```text
remove/disable config reader path
```

### 3D-T02 Production SSH/SFTP Backend Implementation

Goal:

```text
Implement SSH/SFTP push backend using the existing ArchiveStorageBackend
interface.
```

Requirements:

```text
copy()
write()
exists()
describe()
publicUrl() returns null / no public URL change
timeouts: connect 5s, transfer 30s, remote sha256 15s,
          overall artifact 45s
zero immediate retries in first rollout path
remote sha256 verification
secret redaction
fail closed on missing config or transport error
```

Allowed implementation approaches:

```text
OpenSSH scp/sftp/ssh command invocation with strict arguments and timeouts
PHP SSH/SFTP extension only if already available and reviewed
```

Forbidden:

```text
queue worker
async retry engine
transaction persistence
object storage
URL routing change
nginx/Docker/DB change
```

Verification:

```text
unit-style non-production target PASS
remote size/hash PASS
timeout failure records failure
missing credential path fails closed
secret redaction PASS
```

Rollback:

```text
selection remains local/default
external_dual_write_enabled=false
remove production transport selection
```

### 3D-T03 Backend Selection For External Leg

Goal:

```text
Allow only the external optional leg to use the production SSH/SFTP backend
when explicitly configured.
```

Requirements:

```text
local backend remains LocalFilesystemBackend
storage_backend remains local for primary path
external backend selection is separate from local primary selection
invalid external backend fails closed
external_dual_write_enabled=false by default
```

Verification:

```text
default local-only PASS
external disabled local-only PASS
invalid external backend records external failure without local failure
configured non-production external backend PASS
```

Rollback:

```text
disable external_dual_write_enabled
remove external backend config
```

### 3D-T04 Non-Production Production-Like Transport Pilot

Goal:

```text
Run real transport against a reviewer-approved non-production target.
```

Verification:

```text
Local PASS
External PASS
Manifest records both legs
Failure evidence path verified
Rollback disables external leg and returns manifest to local-only
No production archive tree mutation
```

Rollback:

```text
disable external leg
remove non-production target artifacts only under explicit test cleanup rules
```

### 3D-T05 Limited Production Pilot Preparation

Goal:

```text
Prepare, but do not execute, a limited production pilot package.
```

Package must include:

```text
selected pilot board/thread/path
operator window
config diff with secrets redacted
rollback steps
evidence template
stop conditions
expected manifest path
expected public local URL checks
```

Execution remains blocked until a separate production pilot START.

## 7. Security Requirements

```text
No credential values in repo.
No credential values in .ai documents.
No credential values in manifests or evidence.
Secret path must be outside git-controlled documentation.
Secret file permissions must be audited before any external write.
All diagnostic descriptions must use redactedDescription()-style output.
```

## 8. Reviewer Decisions Needed

D-3D-G2-1:

```text
Select Option A, B, or C.
Recommended: Option B.
```

D-3D-G2-2:

```text
If Option B, approve or adjust the proposed patch series 3D-T01 through
3D-T05.
```

D-3D-G2-3:

```text
If Option B, decide whether 3D-T01 is documentation/config-contract only or
may include a small config-reader implementation patch.
```

## 9. Current Verdict

```text
3D-G2 Production Transport Patch Plan: DRAFTED
Current Active Patch: None
Production rollout authorization: NOT GRANTED
Implementation authorization: NOT GRANTED
Next required action: reviewer decision on Option A / B / C
```

