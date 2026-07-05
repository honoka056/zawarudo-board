# Phase 3C-1 Evidence Package v1.0

**Project:** Zawarudo Board — `virtuelles/archive/src` dependency validation  
**Phase:** Phase 3C-1 — Volume Dependency Test  
**ADVS Version:** ADVS v1.0 Proposed  
**Evidence Package Version:** P3C1-EVIDENCE-v1.0-20260701  
**Status:** GO — ACCEPTED_FOR_FREEZE — PHASE 3C-1 EXECUTION PASS

This evidence package instance records Phase 3C-1 execution evidence. Phase 3C-1 execution has passed immediate acceptance criteria and is accepted for Freeze. This does not authorize Phase 3C-2 cleanup, Batch03, rollback, or ADVS Approved promotion. Freeze final review remains NOT_STARTED.

## 1. Gate Metadata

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
Result: GO_ACCEPTED_FOR_FREEZE
```

## 2. Production Configuration

```text
Production Configuration ID: CFG-P3C1-20260701-001
Configuration collection timestamp: 2026-07-01 19:30:03 UTC
Collector: Codex reviewer role, read-only collection
```

Fingerprint items:

| Item | Value | SHA256 / Revision | Result |
| --- | --- | --- | --- |
| VPS nginx site config | `/etc/nginx/sites-available/majeur.zawarudo.org` | `974957601d17d496f43e1f20d04adee88f17cbb157fe0cd22bc5c01afa8d0810` | COLLECTED |
| archive routing excerpt | `location ^~ /virtuelles/archive/src/ { try_files $uri @archive_nas; }` | `76c3ebb186d97ad268fd7f7cbc2cae559cf136e24d5c5a15ea0bfc575e887d9b` | COLLECTED |
| symlink inventory | `/srv/majeur/virtuelles/archive` maxdepth 1 link inventory | `c6e2f8682dee9354fd64336a4e54fb28a9a907e8d215a6421762006a433635cc` | COLLECTED |
| `/srv/majeur/virtuelles/archive/src` readlink | `/mnt/debian3/virtuelles/archive/src` | NOT_APPLICABLE | COLLECTED |
| resolved local source path | `/mnt/debian3/virtuelles/archive/src` | NOT_APPLICABLE | COLLECTED |
| NAS archive-origin health | `http://100.64.141.13:8080/healthz` | response `ok` | PASS |
| NAS archive-origin compose/config | `/srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml` | `9600aefad9e3ba39386739d8515d3011f8c4303469bde17f3f280a2a643bf46c` | COLLECTED |
| NAS archive-origin nginx config | `/srv/ssd-public/zawarudo/deploy/archive-origin/nginx/archive-origin.conf` | `0166c156c70b31049d9240036b8790b6ea50251329f7835fe9170462b3b1f7f2` | COLLECTED |
| NAS archive source path | `/srv/ssd-public/zawarudo/virtuelles/archive/src` | `drwxr-xr-x linne056:linne056` | COLLECTED |
| Cloudflare rule revision/export | not available from local context | MANUAL_REQUIRED | PENDING_OPERATOR_SUPPLY |
| rollback plan version | `P3C1-ROLLBACK-v2` | NOT_APPLICABLE | ADOPTED |
| ADVS version | `ADVS v1.0 Proposed` | NOT_APPLICABLE | COLLECTED |

Composite fingerprint:

```text
CFGFP-P3C1-20260701-001
53cde05cbe01816e50b955a80216377d848f3e05624182c52b6d939f40133d91
```

Fingerprint caveat:

```text
Cloudflare rule revision/export remains MANUAL_REQUIRED as a fingerprint caveat. Execution evidence includes cache-busting verification with X-Archive-Origin: nas and CF-Cache-Status: MISS. This caveat is not an unresolved blocker for ACCEPTED_FOR_FREEZE, but should remain visible for Freeze and post-implementation review.
```

## 3. Execution Record

```text
Execution start: 2026-07-01 19:37:51 UTC, operator-reported
Execution verification stopped: 2026-07-01 19:45:54 UTC
Operator: linne056
Reviewer available: Codex reviewer role
Execution method: operator-performed temporary symlink rename, per PHASE3C1_EXECUTION_APPROVAL_GATE.md
Expected local source state: /srv/majeur/virtuelles/archive/src absent; preserved as reversible renamed symlink
Observed local source state: /srv/majeur/virtuelles/archive/src exists as an empty directory
Rollback available: REVISED_PLAN_ADOPTED; P3C1-ROLLBACK-v2 handles absent `src` and auto-created empty `src` directory
```

Operator notes:

```text
Operator reported:
sudo mv -T /srv/majeur/virtuelles/archive/src /srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
Execution completed successfully.
Rollback has NOT been executed.
```

Read-only verification of local state:

```text
src_absent_exit=1
/srv/majeur/virtuelles/archive/src: directory, owner nobody:nogroup, mode drwxr-xr-x, empty
/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z -> /mnt/debian3/virtuelles/archive/src
NAS health: ok
```

Failure criteria status:

```text
Rollback path becomes ambiguous: TRIGGERED
Rollback path ambiguity addressed by P3C1-ROLLBACK-v2: ADOPTED
```

Rationale:

```text
The approved rollback plan expects restoring the disabled symlink back to /srv/majeur/virtuelles/archive/src. Because that path currently exists as a directory, the approved single-step rollback path is no longer directly applicable without an additional production filesystem operation.
```

Revised rollback plan:

```text
P3C1-ROLLBACK-v2
```

Rules:

1. If `/srv/majeur/virtuelles/archive/src` does not exist, rename `/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z` back to `/srv/majeur/virtuelles/archive/src`.
2. If `/srv/majeur/virtuelles/archive/src` is an empty directory, first rename it to `/srv/majeur/virtuelles/archive/src.empty-dir-phase3c-rollback-evidence-{timestamp}`, then rename `/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z` back to `/srv/majeur/virtuelles/archive/src`.
3. If `/srv/majeur/virtuelles/archive/src` is a non-empty directory, symlink, regular file, or other type, HOLD. Do not overwrite, delete, or merge.

## 4. HTTP Verification Results

PASS. Required HTTP image/video/missing-object samples completed after P3C1-ROLLBACK-v2 adoption. See Verification Addendum — 2026-07-01 20:02-20:08 UTC.

## 5. SHA256 Verification

PASS. Required known sample response bodies matched expected SHA256 values. See Verification Addendum — 2026-07-01 20:02-20:08 UTC.

## 6. Range 206 Verification

PASS. See Verification Addendum — 2026-07-01 20:02-20:08 UTC.

## 7. Cloudflare Cache-Busting Verification

PASS. Cache-busting HTTP samples returned `X-Archive-Origin: nas`. See Verification Addendum — 2026-07-01 20:02-20:08 UTC.

## 8. Latency Statistics

PASS. No repeated timeouts or repeated severe latency observed. See Verification Addendum — 2026-07-01 20:02-20:08 UTC.

## 9. Repeated Request Stability

PASS. Required repeated request samples completed with bad=0 and fail=0. See Verification Addendum — 2026-07-01 20:02-20:08 UTC.

## 10. VPS Log Summary

PASS. Operator-provided revised read-only sudo evidence returned `RESULT: PASS`. See VPS Log Evidence Addendum — 2026-07-01 20:25:29 UTC.

## 11. NAS Log Summary

PASS. NAS archive-origin access log observed requested sample paths; NAS archive-origin error log had no recent relevant errors. See Verification Addendum — 2026-07-01 20:02-20:08 UTC.

## 12. Rollback Status

```text
Rollback used: NO
Rollback trigger, if used: NOT_APPLICABLE
Rollback start: NOT_APPLICABLE
Rollback end: NOT_APPLICABLE
RTO observed: NOT_APPLICABLE
Rollback verification: NOT_APPLICABLE
Rollback result: NOT_APPLICABLE
Rollback remained available throughout execution: REVISED; original P3C1-ROLLBACK-v1 was ambiguous, P3C1-ROLLBACK-v2 has been adopted to handle the observed empty directory case
```

## 13. Freeze Observation Log

NOT_STARTED. Execution reached immediate verification pass and is accepted for Freeze; Freeze / Observation Window has not been started in this document.

## 14. Freeze Final Review

NOT_STARTED.

## 15. Operator Sign-Off

```text
Operator: linne056
Timestamp: 2026-07-01 19:37:51 UTC, operator-reported
Statement: Execution start reported; rollback not executed.
```

## 16. Reviewer Sign-Off

```text
Reviewer: Codex reviewer role
Timestamp: 2026-07-01 20:25:29 UTC
Decision: GO_ACCEPTED_FOR_FREEZE
Accepted evidence package version: P3C1-EVIDENCE-v1.0-20260701
Notes: Functional HTTP/SHA256/Range/cache-busting/latency/repeated request verification passed after P3C1-ROLLBACK-v2 adoption. NAS log verification passed. Operator-provided VPS log evidence from the revised read-only sudo script returned RESULT: PASS. No unresolved Phase 3C-1 blocker remains for the immediate execution gate.
```

## 17. Acceptance Result

```text
Result: GO_ACCEPTED_FOR_FREEZE
Conformance status: EXECUTION_GATE_CONFORMANT
Evidence package immutable from: EXECUTION_ACCEPTANCE_FOR_FREEZE
Addendum path, if any: Evidence Addenda remain allowed for Freeze observations and post-execution clarification; accepted execution evidence must not be rewritten.
Next gate: Phase 3C-1 Freeze / Observation Window. Do not proceed to Phase 3C-2 cleanup.
```

## 18. Evidence Addenda

### Re-evaluation Addendum — 2026-07-01 19:50:42 UTC

Operator reported that the empty directory had been preserved as:

```text
/srv/majeur/virtuelles/archive/src.empty-dir-phase3c-hold-20260701T193751Z
```

and that:

```text
/srv/majeur/virtuelles/archive/src
```

did not exist.

Read-only re-evaluation observed:

```text
/srv/majeur/virtuelles/archive/src
    exists as an empty directory
    owner/group: nobody:nogroup
    mode: drwxr-xr-x
    mtime: 2026-07-01 19:50:08 UTC

/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
    -> /mnt/debian3/virtuelles/archive/src

/srv/majeur/virtuelles/archive/src.empty-dir-phase3c-hold-20260701T193751Z
    exists as an empty directory
```

NAS health:

```text
ok
```

Result:

```text
HOLD_ROLLBACK_PATH_AMBIGUITY_STILL_PRESENT
```

Verification remains stopped before HTTP/Range/latency/log checks. No rollback was performed by Codex.

### Verification Addendum — 2026-07-01 20:02-20:08 UTC

Rollback precondition recheck under `P3C1-ROLLBACK-v2`:

```text
/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
    exists as symlink
    -> /mnt/debian3/virtuelles/archive/src

/srv/majeur/virtuelles/archive/src
    exists as empty directory
    owner/group: nobody:nogroup
    mode: drwxr-xr-x

NAS health: ok
```

Result:

```text
P3C1-ROLLBACK-v2 preconditions: PASS
```

HTTP / cache-busting / SHA256 results:

| Class | HTTP | X-Archive-Origin | CF-Cache-Status | Content-Length | SHA256 |
| --- | ---: | --- | --- | --- | --- |
| Batch01 jpg | 200 | nas | MISS | match | match |
| Batch01 png | 200 | nas | MISS | match | match |
| Batch01 jpeg | 200 | nas | MISS | match | match |
| Batch01 gif | 200 | nas | MISS | match | match |
| Batch01 webp | 200 | nas | MISS | match | match |
| Batch02 jpg | 200 | nas | MISS | match | match |
| Batch02 png | 200 | nas | MISS | match | match |
| Batch02 jpeg | 200 | nas | MISS | match | match |
| Batch02 gif | 200 | nas | MISS | match | match |
| Batch02 webp | 200 | nas | MISS | match | match |
| non-Batch old image `1586255599210.jpg` | 200 | nas | MISS | match | match |
| recent image `1722775346557.png` | 200 | nas | MISS | match | match |
| mp4 `1581751908869.mp4` | 200 | nas | MISS | match | match |
| webm `1581539410298.webm` | 200 | nas | MISS | match | match |
| missing object | 404 | not required | not required | not required | not required |

Range results:

| Class | HTTP | X-Archive-Origin | Content-Range | Content-Length |
| --- | ---: | --- | --- | ---: |
| mp4 range | 206 | nas | `bytes 0-1023/436611` | 1024 |
| webm range | 206 | nas | `bytes 0-1023/1118354` | 1024 |

Latency and repeated request stability:

| Class | Count | Bad | Fail | Start median ms | Start p95 ms | Total median ms | Total p95 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Batch01 jpg | 10 | 0 | 0 | 1077.8 | 1140.3 | 1578.3 | 1644.1 |
| Batch02 jpg | 10 | 0 | 0 | 1093.2 | 1118.9 | 1838.0 | 1886.5 |
| old image | 10 | 0 | 0 | 1091.9 | 1162.9 | 1333.8 | 1408.1 |
| recent image | 10 | 0 | 0 | 1066.1 | 1127.8 | 1950.6 | 2040.3 |
| mp4 | 10 | 0 | 0 | 1086.6 | 1159.9 | 1750.5 | 1814.5 |
| webm | 10 | 0 | 0 | 1086.5 | 1115.1 | 1901.8 | 2021.4 |
| mp4 range | 10 | 0 | 0 | 1076.7 | 1134.7 | 1076.8 | 1134.8 |
| webm range | 10 | 0 | 0 | 1087.9 | 1121.6 | 1088.0 | 1121.7 |

NAS log verification:

```text
archive-origin access log: requested sample paths observed with 200 entries
archive-origin error log: no recent relevant errors observed
```

Note:

```text
Client-facing Range responses returned 206 with valid Content-Range. NAS archive-origin access log recorded proxied object GETs as 200, which does not contradict client-facing Range acceptance.
```

VPS log verification:

```text
VPS access log: PASS, operator-provided evidence
VPS error log: PASS, operator-provided evidence
Evidence command:
sudo PHASE3C1_ERROR_LOG_SINCE="2026/07/01 19:37:51" bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3c-20260701/phase3c1/phase3c1-vps-log-evidence-sudo.sh

Result:
ACCESS_SAMPLE: PASS for all Phase 3C-1 sample paths
Range path presence: PASS for mp4/webm; client-facing 206 verified separately
ERROR_LOG: PASS, no archive-context @archive_nas/upstream/timeout/5xx/archive-origin matches since 2026/07/01 19:37:51
RESULT: PASS
```

Current decision:

```text
GO_ACCEPTED_FOR_FREEZE
```

Reason:

```text
The previous VPS log blocker has been resolved by operator-provided revised script evidence with RESULT: PASS. Phase 3C-1 immediate execution criteria are satisfied. Proceed only to Freeze / Observation Window; do not proceed to Phase 3C-2 cleanup.
```

### VPS Log Evidence Addendum — 2026-07-01 20:25:29 UTC

Operator supplied the latest VPS log evidence from the revised read-only sudo script.

Command:

```text
sudo PHASE3C1_ERROR_LOG_SINCE="2026/07/01 19:37:51" bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3c-20260701/phase3c1/phase3c1-vps-log-evidence-sudo.sh
```

Access log evidence:

```text
ACCESS_SAMPLE: PASS for all required Phase 3C-1 samples.
Batch01 image samples: PASS.
Batch02 image samples: PASS.
Additional archive images: PASS.
mp4 direct sample: PASS.
webm direct sample: PASS.
mp4 range path presence: PASS.
webm range path presence: PASS.
```

Error log evidence:

```text
ERROR_LOG: PASS no archive-context @archive_nas/upstream/timeout/5xx/archive-origin matches since 2026/07/01 19:37:51.
```

Result:

```text
RESULT: PASS
```

Reviewer conclusion:

```text
The blocker "VPS log evidence has not yet produced corrected PASS output" is resolved.
Decision: GO_ACCEPTED_FOR_FREEZE
Scope: Phase 3C-1 Volume Dependency Test only.
Not authorized: rollback, Phase 3C-2, cleanup, Batch03, ADVS Approved promotion, production configuration change.
```
