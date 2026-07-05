# Phase 3C-2 Storage Backend Externalization Specification

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-2 Storage Backend Externalization  
**Specification ID:** P3C2-STORAGE-BACKEND-SPEC-20260703-001  
**Created UTC:** 2026-07-03  
**Status:** APPROVED / FROZEN - NEXT STAGE: REFERENCE IMPLEMENTATION PATCH SERIES  
**Architecture Review Input:** `PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_ARCHITECTURE_REVIEW_20260703.md`  
**Reviewer Decision UTC:** 2026-07-03  
**Reviewer Verdict:** APPROVED

## 0. Scope And Boundary

Phase 3C-1B is closed:

```text
Status: CLOSED / IMPLEMENTATION VERIFIED
Reference Implementation: RI-01 PASS / RI-02 PASS / RI-03 PASS / RI-04 PASS
Current Active Patch: None
Baseline tag: phase3c1b-complete
```

Phase 3C-2 is new engineering work. This frozen specification authorizes the
shape of the next Reference Implementation patch series only. It does not
authorize implementation.

Freeze rule:

```text
No C2 implementation may begin until a separate patch START gate is granted.
Specification changes require implementation evidence or reviewer decision.
Implementation difficulty alone is not sufficient reason to modify the
specification.
```

Reviewer decisions incorporated into this frozen specification:

```text
D1: Accept R1-R5 from the Phase 3C-2 Architecture Review.
D2: First C2 round explicitly excludes transaction persistence, resume,
    queue worker, async retry engine, C2 transaction engine, URL routing
    change, object storage cutover, and public archive URL redesign.
D3: Drafting of the Phase 3C-2 Storage Backend Externalization
    Specification was authorized.
```

Strictly forbidden in this specification session:

```text
modify production
modify archive.php
modify NAS
introduce NAS writes
replace Local Filesystem
modify nginx
modify Docker
modify DB schema
modify public URL
start C2 implementation
introduce transaction persistence / resume / queue
start C3 or object storage work
```

## 1. Objective

Define the first Phase 3C-2 contract for making archive publishing backend
selection explicit while preserving the Phase 3C-1B archive writer contract.

The first C2 round must:

```text
extract a backend interface
provide a LocalFilesystemBackend that preserves current behavior
define dual-write as the first externalization mode
choose the first external transport shape for specification purposes
preserve local archive tree consumers and public URLs
keep rollback to "disable external leg"
```

The first C2 round must not:

```text
make the external target authoritative
serve archive URLs from a new origin
remove or bypass the local archive tree
change archive DB schema
add durable transaction state
add resume, queues, workers, or async retry
```

## 2. Backend Interface

The C2 backend boundary is below the existing Phase 3C-1B `ArchivePublisher`
boundary. `archiveThread()` must continue to consume the same publisher-level
contract; backend extraction must not push storage transport logic back into
`archiveThread()`.

Required backend interface:

```text
ArchiveStorageBackend::copy($sourceLocalPath, $targetPath)
ArchiveStorageBackend::write($targetPath, $content)
ArchiveStorageBackend::exists($targetPath)
ArchiveStorageBackend::describe($targetPath)
ArchiveStorageBackend::publicUrl($targetPath)
```

Method contract:

| Method | Required behavior |
|---|---|
| `copy` | Copy bytes from a local source path to the backend target path. Return success only after backend-side verification required by the active leg policy. |
| `write` | Write exact content bytes to the backend target path. For the local backend, preserve `LOCK_EX` behavior. Return success only when written bytes and verification satisfy the active leg policy. |
| `exists` | Report whether the backend target path exists as a file/artifact. |
| `describe` | Return backend-side metadata sufficient for verification: at minimum `size_bytes` and `sha256`, or fail. |
| `publicUrl` | Reserved compatibility surface. In C2 first round it must return the existing local public URL semantics or an internal descriptor only; it must not change public archive URLs. |

First implementation-equivalent backend required by the specification:

```text
LocalFilesystemBackend
```

`LocalFilesystemBackend` must reproduce the current Phase 3C-1B local
filesystem behavior. The first interface extraction patch must be zero
functional change.

Reserved but not first-round requirements:

```text
delete()
read()
object storage metadata
public URL routing
remote-origin URL signing
```

## 3. Dual-Write Policy

The first externalization mode is dual-write:

```text
local leg:    primary / authoritative / source of truth
external leg: replica / non-authoritative in first C2 round
```

### 3.1 Leg Requirement Decision

Initial C2 policy:

```text
local leg: required
external leg: optional
```

Rationale:

```text
local consumers still require the local archive tree
external transport must not block archive deletion safety in the first round
rollback must remain a config/policy disable of the external leg
external lag must be visible before any later required-leg promotion
```

Promotion to required external leg is out of scope for first C2 and requires a
separate reviewer decision.

### 3.2 Success And Failure Rules

If the local leg fails:

```text
archiveThread() must fail according to the Phase 3C-1B failure contract.
The C1a caller invariant remains binding: caller must preserve the live thread.
```

If the external optional leg fails:

```text
archiveThread() may still succeed if every required local-leg condition
passes and all Phase 3C-1B base archive success requirements are met.
The external failure must be recorded in the attempt manifest and, where
the failure evidence path is available, in evidence.
```

If a future reviewer promotes the external leg to required:

```text
external leg failure must become archive failure
archiveThread() must return false or follow the existing hard-error contract
caller must preserve the live thread
```

That promotion is not part of the first C2 round.

### 3.3 Manifest Per-Leg Recording

The Phase 3C-2 manifest schema must record each artifact leg separately.

Required per-artifact leg fields:

```text
artifact_type
logical_target_path
leg_name                  local | external:<backend-id>
backend_type              local-filesystem | ssh-sftp-push | future value
backend_role              primary | replica
required                  true | false
attempted                 true | false
success                   true | false | null
path_or_remote_path
public_url                existing local URL only in first C2 round, or null
size_bytes
sha256
verification_method
verification_success
failure_stage
failure_reason
duration_ms               optional if available
```

Manifest rules:

```text
Local leg records remain required for every required archive artifact.
External leg records must never contain credentials, private keys, tokens,
or secret connection strings.
If the external optional leg is disabled, the manifest should record disabled
policy once per attempt rather than fabricating per-artifact success.
If the external optional leg is attempted and fails, the manifest must make
the replica lag visible.
```

## 4. Transport Decision

The first C2 specification chooses B3 SSH/SFTP push as the first external
transport shape.

Decision:

```text
B2 NAS mount: rejected for first C2 round.
B3 SSH/SFTP push: selected for first C2 specification.
```

Reason:

```text
archiveThread() runs in the posting/cleanup request path
a hung mount can block PHP workers in a way that is harder to bound
SSH/SFTP push can be timeout-bounded and mapped to clean optional-leg failure
operator rsync/SSH flows are already part of the storage migration context
```

B2 remains a future option only if a later infrastructure review proves mount
timeouts, failure behavior, and rollback are acceptable.

### 4.1 Timeout Policy

The SSH/SFTP backend specification must require explicit timeouts:

```text
connect timeout
authentication timeout, if separately configurable
per-file transfer timeout
remote command timeout for sha256 verification
overall per-artifact timeout budget
```

Reviewer-approved timeout defaults:

```text
connect timeout: 5 seconds
per-file transfer timeout: 30 seconds
remote sha256 timeout: 15 seconds
overall per-artifact timeout: 45 seconds
```

These values are specification defaults for the first implementation series.
Production enablement still requires a separate gate.

### 4.2 Retry Policy

First C2 round retry policy:

```text
no async retry engine
no queue worker
no resume
no durable transaction retry state
```

The external optional leg must perform zero immediate retries in the first C2
round. A later reviewer decision may allow one bounded idempotent retry per
artifact, but that is not part of this frozen specification.

Any retry after request completion is out of scope.

### 4.3 Remote Sha256 Verification

Remote verification is required for any attempted external leg.

Allowed verification model:

```text
1. Push artifact bytes to the remote target or remote temp path.
2. Obtain remote size and sha256 from the remote backend.
3. Compare remote size and sha256 with local expected values.
4. Record result in the per-leg manifest entry.
```

For SSH/SFTP push, remote sha256 must be produced by one of:

```text
remote `sha256sum` command over SSH
remote helper command with equivalent sha256 output
read-back hash only if remote command is unavailable and the performance
cost is explicitly accepted by reviewer
```

If remote sha256 cannot be obtained:

```text
external leg verification fails
optional external leg failure is recorded
archiveThread() may still succeed only if local required leg succeeds
```

## 5. Local Consumer Preservation

The local archive tree remains the first-round source of truth.

The following consumers must continue to work without behavior changes in the
first C2 round:

```text
purgeArchive()
featureThread()
deleteFeatured()
buildArchiveIndex()
nginx public read path
```

Required preservation rules:

```text
purgeArchive() continues to remove local archive artifacts only.
featureThread() continues to read local archive HTML and copy local archive
  media into featured/mod_archive trees.
deleteFeatured() continues to unlink local featured/mod_archive artifacts.
buildArchiveIndex() continues to write local archive/index.html.
nginx public reads continue to use the existing local archive tree behavior.
local archive/res, archive/src, archive/thumb remain complete for newly
  archived artifacts when archiveThread() succeeds.
```

External replica divergence caused by purge or feature workflows is acceptable
in the first C2 round because the external leg is not authoritative. Any
external delete/reconciliation policy requires a later specification decision.

## 6. Public URL Contract

C2 first round must not change public archive URLs.

Forbidden in C2 first round:

```text
URL routing change
object storage cutover
public archive URL redesign
direct public serving from the external replica
changing archived HTML/JSON URL generation to point at a new origin
```

`publicUrl()` exists only to keep the interface compatible with future C3+
work. It must not be used in first C2 to alter visible output.

## 7. Rollback

Primary rollback for first C2 externalization:

```text
disable external leg
```

Rollback contract:

```text
LocalFilesystemBackend remains available and default.
Local archive behavior must not depend on the external backend.
Disabling the external leg must restore Phase 3C-1B local-only behavior
without changing public URLs, DB schema, nginx, Docker, NAS, or existing
archive files.
```

Patch rollback rules:

```text
Every patch must have a pre-edit backup or git rollback point.
Every patch must be independently rollbackable.
No patch may require NAS cleanup to restore local archive correctness.
```

## 8. Security

Credential handling rules:

```text
SSH credentials must not enter the docs repo.
Secrets must not enter git.
Private keys, passwords, tokens, passphrases, and complete connection
strings must not be written to manifests or evidence.
Production instance config must remain outside committed documentation.
```

Allowed manifest/evidence values:

```text
backend id or redacted backend label
remote path
artifact size
sha256
verification method
failure stage and reason
non-secret host alias if approved by reviewer
```

Forbidden manifest/evidence values:

```text
private key material
passwords
tokens
passphrases
full SSH config with secrets
environment variables containing secrets
```

## 9. C2 Patch Series Proposal

This section proposes patch sequencing only. It does not authorize
implementation.

Each patch must be:

```text
small
reviewable
rollbackable
independently verifiable
gated before start
backed up before edit
checked with php -l when PHP files are touched
recorded in DECISIONS / SESSION_LOG / implementation ledger as appropriate
```

Proposed C2 patch series:

```text
C2-RI-01 Backend Interface + LocalFilesystemBackend
  Goal: extract ArchiveStorageBackend and LocalFilesystemBackend below
        ArchivePublisher.
  Functional change: zero.
  Verification: php -l, diff review, boundary tests proving local
        copy/write/exists/describe behavior matches Phase 3C-1B.
  Rollback: restore pre-edit archive.php or equivalent patch rollback.

C2-RI-02 Local Backend Selection Wiring
  Goal: introduce config/policy selection with local-only accepted value.
  Functional change: zero for default config.
  Verification: default path uses LocalFilesystemBackend; invalid external
        config cannot alter behavior unless explicitly enabled in a later
        patch.
  Rollback: remove selection layer, keep LocalFilesystemBackend behavior.

C2-RI-03 Manifest Schema vNext For Legs
  Goal: record local leg fields using the new per-leg schema while still
        local-only.
  Functional change: manifest shape only; archive artifacts and public
        behavior unchanged.
  Verification: manifest parse test; every required local artifact has a
        required primary leg entry with size/hash verification.
  Rollback: restore previous manifest schema.

C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
  Goal: add SSH/SFTP backend implementation or harness against a
        non-production target, with no NAS write and no production enable.
  Functional change: none in production/default path.
  Verification: non-production target tests for copy/write/exists/describe,
        timeout handling, remote sha256 verification, and secret redaction.
  Rollback: remove disabled backend code/harness.

C2-RI-05 Optional External Dual-Write, Disabled By Default
  Goal: add dual-write policy path with external leg disabled unless
        explicitly configured.
  Functional change: none when disabled.
  Verification: disabled policy records no fabricated external success;
        local archive behavior matches Phase 3C-1B.
  Rollback: disable/remove external policy path.

C2-RI-06 Optional External Dual-Write Rehearsal
  Goal: exercise optional external leg only against a reviewer-approved
        non-production target.
  Functional change: no production NAS write; no public URL change.
  Verification: local leg remains authoritative; external leg success/failure
        is recorded per artifact; optional external failure does not convert
        successful local archive into archiveThread() failure.
  Rollback: disable external leg.
```

Any production NAS enablement, required external leg promotion, public URL
cutover, object storage work, transaction engine, queue, resume, or async
retry engine requires a later specification and reviewer gate.

## 10. Reviewer Findings And Resolutions

Findings carried into the draft:

```text
F-C2-1 Local consumers make external-only archive writes unsafe in C2.
F-C2-2 Optional external leg is the safest first externalization policy.
F-C2-3 SSH/SFTP push has cleaner bounded-failure behavior than a VPS mount
       for first-round request-path publishing.
F-C2-4 External replica delete/reconciliation policy is intentionally
       unspecified in first C2 because local remains authoritative.
```

Reviewer resolutions:

```text
Q-C2-1 Timeout defaults are accepted as specification defaults:
       connect 5s, per-file transfer 30s, remote sha256 15s, overall
       per-artifact 45s. Production enablement still requires a separate gate.
Q-C2-2 Zero immediate retries are required in the first C2 round.
Q-C2-3 C2-RI-04 begins with a disabled SSH/SFTP backend harness against a
       non-production target. A real dependency choice must be reviewed inside
       that patch gate before production use.
Q-C2-4 Manifest schema vNext remains C2-RI-03, after local backend selection
       wiring and before external backend harness work.
```

## 11. Verdict

This frozen specification defines a conservative first Phase 3C-2 path:

```text
Local filesystem remains primary and authoritative.
External storage begins as an optional verified replica.
Transport is specified as SSH/SFTP push for first C2.
Public URLs, DB schema, nginx, Docker, NAS state, and local archive consumers
remain unchanged.
Rollback is disabling the external leg.
```

Reviewer freeze decision is required before any C2 implementation begins.

Reviewer decision:

```text
Verdict: APPROVED
Status: FROZEN
Next Stage: C2 Reference Implementation Patch Series
Implementation Authorization: NOT GRANTED
```
