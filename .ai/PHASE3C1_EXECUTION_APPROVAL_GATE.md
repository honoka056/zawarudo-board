# Phase 3C-1 Execution Approval Gate

**Project:** Zawarudo Board — `virtuelles/archive/src` dependency validation  
**Phase:** Phase 3C-1 — Volume Dependency Test  
**ADVS Version:** ADVS v1.0 Proposed  
**Gate ID:** GATE-P3C1-EXEC-APPROVAL-20260701  
**Execution ID:** P3C1-VOLUME-DEPENDENCY-TEST-20260701  
**Status:** CONDITIONAL GO — EXECUTION METADATA PARTIAL — NOT EXECUTED

This gate package prepares execution approval only. It does not authorize or perform symlink rename, cleanup, cutover, rollback, monitoring, rsync, reload, nginx change, PHP change, Docker change, Cloudflare change, NAS service change, production modification, or Batch03 work.

## Gate Metadata

```text
Gate ID: GATE-P3C1-EXEC-APPROVAL-20260701
Phase: Phase 3C-1 Volume Dependency Test
Execution ID: P3C1-VOLUME-DEPENDENCY-TEST-20260701
Execution Time: PENDING_OPERATOR_START
Operator: linne056
Reviewer: Codex reviewer role
Production Configuration ID: CFG-P3C1-20260701-001
Configuration Fingerprint: CFGFP-P3C1-20260701-001 / 53cde05cbe01816e50b955a80216377d848f3e05624182c52b6d939f40133d91
Rollback Plan Version: P3C1-ROLLBACK-v2
Evidence Package Version: P3C1-EVIDENCE-v1.0-20260701
ADVS Version: ADVS v1.0 Proposed
Result: CONDITIONAL_GO_METADATA_PARTIAL
```

## Objective

Validate whether production archive serving can operate without using the Linode Volume path as the active local archive serving source.

The test targets the production URL prefix:

```text
/virtuelles/archive/src/
```

The engineering question is:

```text
Can production serve archive/src media through the existing NAS fallback path when the VPS local archive/src symlink is temporarily unavailable?
```

This is a serving dependency test, not a space reclamation action.

## Scope

In scope:

- `/virtuelles/archive/src/*` production requests.
- Existing nginx local-first plus NAS fallback routing.
- Images: `jpg`, `jpeg`, `png`, `gif`, `webp`.
- Videos: `mp4`, `webm`.
- Range requests and `206` behavior.
- Cache-busting requests to verify origin behavior.
- VPS access/error log review.
- NAS archive-origin access/error log review.
- Latency and repeated request stability evidence.
- 24h freeze after execution pass.

Out of scope:

- Batch03.
- Space reclamation or deletion.
- Cleanup of Batch01/Batch02 quarantine.
- nginx configuration change or reload.
- PHP change.
- Docker or NAS service change.
- Cloudflare rule change.
- rsync.
- full Linode Volume retirement.

## Preconditions

Required before execution approval:

- ADVS v1.0 Proposed exists and Phase 3C adopts it as reference standard.
- Phase 3B Batch01 is `ACCEPTED`.
- Phase 3B Batch02 is `ACCEPTED`.
- Batch01 + Batch02 pre-delete verification is `SPACE RECLAMATION READY`.
- NAS archive source consistency for Batch01/Batch02 is PASS.
- HTTP fallback sample for Batch01/Batch02 is PASS.
- Operator is available for the entire execution window and immediate rollback.
- Reviewer is available to decide HOLD/GO/ROLLBACK during the test.
- Production Configuration ID is assigned.
- Configuration Fingerprint is collected before execution.
- Rollback plan is reviewed.
- Evidence package template is ready.
- Freeze rules are accepted.

Block execution if any required precondition is incomplete.

## Production Configuration ID

Final ID:

```text
CFG-P3C1-20260701-001
```

This ID was assigned during pre-execution metadata collection.

Configuration components to bind under this ID:

- VPS nginx archive routing config.
- VPS symlink topology for `/srv/majeur/virtuelles/archive/src`.
- NAS archive-origin service revision.
- NAS archive source path.
- Cloudflare archive routing/cache rule revision.
- Rollback plan version.
- ADVS version.

## Configuration Fingerprint Checklist

Collected before execution:

```text
Timestamp: 2026-07-01 19:30:03 UTC
Collector: Codex reviewer role, read-only collection
ADVS Version: ADVS v1.0 Proposed
Production Configuration ID: CFG-P3C1-20260701-001
```

Collected fingerprint items:

```text
VPS nginx site config SHA256: 974957601d17d496f43e1f20d04adee88f17cbb157fe0cd22bc5c01afa8d0810
VPS archive routing excerpt SHA256: 76c3ebb186d97ad268fd7f7cbc2cae559cf136e24d5c5a15ea0bfc575e887d9b
VPS symlink inventory checksum: c6e2f8682dee9354fd64336a4e54fb28a9a907e8d215a6421762006a433635cc
VPS /srv/majeur/virtuelles/archive/src readlink result: /mnt/debian3/virtuelles/archive/src
VPS archive root mount/path observation: /mnt/debian3/virtuelles/archive/src exists
NAS archive-origin docker compose SHA256: 9600aefad9e3ba39386739d8515d3011f8c4303469bde17f3f280a2a643bf46c
NAS archive-origin nginx config SHA256: 0166c156c70b31049d9240036b8790b6ea50251329f7835fe9170462b3b1f7f2
NAS archive source path: /srv/ssd-public/zawarudo/virtuelles/archive/src
NAS archive-origin health result: ok via http://100.64.141.13:8080/healthz
Cloudflare rule revision/export/hash: MANUAL_REQUIRED
Rollback Plan Version: P3C1-ROLLBACK-v2
Evidence Package Version: P3C1-EVIDENCE-v1.0-20260701
```

Composite fingerprint:

```text
CFGFP-P3C1-20260701-001
53cde05cbe01816e50b955a80216377d848f3e05624182c52b6d939f40133d91
```

Cloudflare rule revision/export remains `MANUAL_REQUIRED`. Execution should not begin until the operator either supplies the Cloudflare revision/export or the reviewer explicitly records this gap as accepted.

## Execution Procedure

This section describes the operator procedure. It is not a script.

Recommended method:

```text
Temporarily rename the VPS archive/src symlink so the path is unavailable to nginx try_files.
```

Conceptual target state:

```text
/srv/majeur/virtuelles/archive/src
  -> temporarily unavailable

/srv/majeur/virtuelles/archive/src.disabled-phase3c-test
  -> existing symlink preserved for rollback
```

Expected behavior:

1. nginx receives `/virtuelles/archive/src/{filename}`.
2. `try_files $uri @archive_nas` cannot find local file.
3. nginx proxies to NAS archive-origin.
4. response includes `X-Archive-Origin: nas` on cache-busting fallback samples.

Forbidden execution methods:

- unlinking the symlink without a reversible rename plan.
- modifying nginx configuration.
- reloading nginx.
- stopping or restarting NAS archive-origin.
- changing Cloudflare rules.
- unmounting or detaching the Linode Volume.
- deleting or moving data under `/mnt/debian3/virtuelles/archive/src`.
- cleaning Batch01/Batch02 quarantine.

## Execution Window

Recommended first execution window:

```text
15-30 minutes
```

The window may proceed to Freeze only if immediate verification passes and rollback remains unused.

If any failure criteria are met, stop the test and rollback.

## Verification Sample Classes

Required sample classes:

- Batch01 image sample set.
- Batch02 image sample set.
- non-Batch old archive image sample.
- recent archive image sample.
- `mp4` archive sample.
- `webm` archive sample.
- Range request sample.
- missing object 404 sample.
- cache-busting image sample.
- cache-busting video or Range sample where practical.

For each HTTP sample, record:

```text
URL:
Cache-busting used:
HTTP status:
X-Archive-Origin:
Content-Type:
Content-Length:
SHA256 expected:
SHA256 observed:
Result:
```

For Range samples, record:

```text
URL:
Range header:
HTTP status:
Content-Range:
Content-Length:
X-Archive-Origin:
Result:
```

## Latency and Repeated Request Stability

Each required sample class SHOULD use 10 sequential requests unless reviewer records a reason to reduce or expand the sample count.

Record:

```text
request_count:
min_ms:
median_ms:
p95_ms:
max_ms:
timeout_count:
non_expected_status_count:
```

Pass expectations:

- no repeated timeout;
- no repeated 5xx;
- no repeated pathological long-tail latency;
- any isolated outlier is explained and retry behavior is clean;
- Range samples repeatedly return `206` and valid `Content-Range`;
- cache-busting fallback samples consistently expose `X-Archive-Origin: nas`.

## Log Review Plan

VPS review:

- access log entries for requested samples;
- status distribution for sample paths;
- relevant `4xx`/`5xx`;
- relevant upstream/fallback errors in error log.

NAS review:

- archive-origin access log entries for requested samples;
- `200`/`206` confirmation;
- relevant `4xx`/`5xx`;
- archive-origin error log review.

Request-aware interpretation:

- `REQUESTED_PASS`: expected status observed.
- `REQUESTED_FAIL`: requested asset did not return acceptable status.
- `ERROR`: requested asset could not be classified.
- `NOT_REQUESTED`: allowed only for manifest-style long-tail review, not for required execution samples.

## Rollback Plan

Rollback Plan Version:

```text
P3C1-ROLLBACK-v2
```

Rollback objective:

```text
Restore the original /srv/majeur/virtuelles/archive/src symlink topology.
```

Revised rollback model:

The Phase 3C-1 test showed that `/srv/majeur/virtuelles/archive/src` can be automatically recreated as an empty directory while the original symlink is disabled. Rollback therefore MUST classify the current `src` path before restoring the disabled symlink.

Pre-rollback checks:

- `/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z` MUST exist and MUST be a symlink.
- The disabled symlink MUST resolve to `/mnt/debian3/virtuelles/archive/src`.
- `/srv/majeur/virtuelles/archive/src` MUST be absent or an empty directory.
- If `/srv/majeur/virtuelles/archive/src` is a non-empty directory, symlink, regular file, or other type, rollback MUST immediately HOLD.
- Rollback MUST NOT overwrite, delete, or merge a non-empty path.

Rollback procedure:

1. If `/srv/majeur/virtuelles/archive/src` does not exist, rename `/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z` back to `/srv/majeur/virtuelles/archive/src`.
2. If `/srv/majeur/virtuelles/archive/src` is an empty directory, first rename it to `/srv/majeur/virtuelles/archive/src.empty-dir-phase3c-rollback-evidence-{timestamp}`, then rename `/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z` back to `/srv/majeur/virtuelles/archive/src`.
3. If `/srv/majeur/virtuelles/archive/src` is a non-empty directory, symlink, regular file, or other type, HOLD. Do not overwrite, delete, or merge.

RTO:

```text
Target: under 1 minute after operator starts rollback
Maximum expected: under 5 minutes including verification
```

RPO:

```text
0 expected data loss
```

Rollback verification:

- `/srv/majeur/virtuelles/archive/src` exists again.
- `/srv/majeur/virtuelles/archive/src` is a symlink.
- `readlink` resolves to `/mnt/debian3/virtuelles/archive/src`.
- known archive image returns `200`.
- known archive video or Range sample returns expected status.
- no relevant continuing nginx fallback/upstream errors.

Rollback MUST be used if failure criteria are met.

## Failure Criteria

Immediate rollback required if any occur:

- confirmed HTTP `5xx` for existing archive media;
- confirmed HTTP `404` for existing archive media;
- image sample SHA256 mismatch;
- Content-Length mismatch on known sample;
- video `200` sample failure;
- Range sample does not return expected `206`;
- repeated timeout or repeated severe latency;
- `X-Archive-Origin: nas` missing on cache-busting sample while local source is unavailable;
- NAS archive-origin unreachable;
- relevant VPS upstream/fallback errors;
- relevant NAS archive-origin errors;
- user-visible archive media failure report;
- rollback path becomes ambiguous.

## Immediate Success Criteria

Execution window may pass only if:

- required image samples return `200`;
- required video samples return `200`;
- Range samples return `206`;
- cache-busting fallback samples include `X-Archive-Origin: nas`;
- known sample SHA256 checks pass;
- known Content-Length checks pass;
- latency/repeated request stability evidence is acceptable;
- VPS/NAS log review has no relevant unresolved error;
- rollback remains available and unused;
- evidence package is complete enough for reviewer acceptance.

If immediate success criteria pass, proceed to Freeze. Do not proceed to cleanup.

## Freeze Plan

Freeze duration:

```text
24 hours
```

Freeze status after execution pass:

```text
ACCEPTED_FOR_FREEZE, not final accepted
```

Allowed during Freeze:

- `curl`
- `HEAD`
- `GET`
- log inspect
- log export
- checksum verification
- read-only status checks
- rollback only if failure criteria are met

Forbidden during Freeze:

- `rsync`
- delete
- rename
- move
- chmod/chown
- nginx reload
- Docker restart
- Cloudflare rule change
- NAS configuration change
- PHP change
- Batch03 work
- cleanup or reclamation

Freeze invariant:

```text
Freeze observations must be collected from the same Production Configuration ID and matching Configuration Fingerprint that passed execution.
```

If fingerprint changes, Freeze is invalid.

## Evidence Package

Evidence package template:

```text
projects/zawarudo-board/.ai/PHASE3C1_EVIDENCE_PACKAGE_TEMPLATE.md
```

Evidence package instance:

```text
projects/zawarudo-board/.ai/PHASE3C1_EVIDENCE_PACKAGE_v1_EXECUTION_PENDING.md
```

Evidence Package Version:

```text
P3C1-EVIDENCE-v1.0-20260701
```

The accepted evidence package must become immutable after acceptance. Corrections must use addenda.

## Approval Decision

Current gate result:

```text
CONDITIONAL_GO
```

Reviewer decision:

```text
GO
```

Approval scope:

```text
Phase 3C-1 Volume Dependency Test only
```

This approval authorizes only the execution of Phase 3C-1 Volume Dependency Test under the recorded Production Configuration. It does not authorize cleanup, data reclamation, Batch03 execution, Phase 3C-2, Linode Volume retirement, or promotion of ADVS to Approved status.

Execution may begin only after all execution-time metadata has been recorded:

- Operator: recorded
- Reviewer: recorded
- Execution Timestamp: pending actual operator start
- final Production Configuration ID: recorded
- pre-execution Configuration Fingerprint: recorded, with Cloudflare revision/export `MANUAL_REQUIRED`
- rollback operator confirmation: pending actual operator start
- Evidence Package instance path/version: recorded

These fields are execution record requirements. They are not a new gate, but execution MUST NOT begin until they are complete.

Reviewer finding:

```text
No blocking governance deficiencies identified. Execution is approved within the defined scope.
```

Any change to the Production Configuration before execution requires revalidation of the recorded fingerprint.

This document grants conditional `GO` only within the boundary above.

## Explicit Non-Actions

- Phase 3C-1 was not executed.
- Symlink rename was not performed.
- Rollback was not performed.
- Cleanup was not performed.
- Batch03 was not started.
- nginx/PHP/Docker/Cloudflare/NAS configuration was not changed.
- No production file was modified by this preparation.
