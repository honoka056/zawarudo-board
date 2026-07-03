# Milestone — Phase 3C-1 Verification Hold: VPS Logs Manual Required

**Project:** Zawarudo Board — `virtuelles/archive/src` dependency validation  
**Phase:** Phase 3C-1 — Volume Dependency Test verification  
**Date:** 2026-07-01  
**Status:** HOLD — VPS LOG EVIDENCE MANUAL_REQUIRED

This milestone records read-only verification only. No rollback, cleanup, rsync, reload, nginx change, PHP change, Docker change, Cloudflare change, NAS service change, Phase 3C-2, Batch03 work, or production modification was performed by Codex.

## Rollback Preconditions

`P3C1-ROLLBACK-v2` preconditions were rechecked before resuming verification.

Observed:

```text
/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
    -> /mnt/debian3/virtuelles/archive/src

/srv/majeur/virtuelles/archive/src
    empty directory
    owner/group: nobody:nogroup
```

Result:

```text
PASS under P3C1-ROLLBACK-v2
```

## Functional Verification

HTTP/cache-busting/SHA256:

```text
Batch01 jpg/png/jpeg/gif/webp: PASS
Batch02 jpg/png/jpeg/gif/webp: PASS
non-Batch old image: PASS
recent image: PASS
mp4: PASS
webm: PASS
missing object: 404 PASS
```

All successful sample responses used:

```text
X-Archive-Origin: nas
CF-Cache-Status: MISS
```

Range:

```text
mp4 range: 206, Content-Range bytes 0-1023/436611, PASS
webm range: 206, Content-Range bytes 0-1023/1118354, PASS
```

Latency/repeated request stability:

```text
8 sample classes
10 requests each
bad status: 0
curl failure/timeout: 0
max total latency: 2040.3 ms
```

## NAS Logs

NAS archive-origin access log:

```text
requested sample paths observed with 200 entries
```

NAS archive-origin error log:

```text
no recent relevant errors observed
```

## VPS Logs

VPS access/error log evidence:

```text
MANUAL_REQUIRED
```

Reason:

```text
/var/log/nginx/zawarudo.log, /var/log/nginx/zawarudo_webm.log, and /var/log/nginx/zawarudo_error.log are not readable from the current session. sudo is unavailable in this environment.
```

## Decision

Final verification decision:

```text
HOLD
```

Reason:

```text
Functional verification passed and NAS log verification passed, but Phase 3C-1 cannot enter Freeze until VPS access/error log evidence is supplied or a reviewer records an explicit exception.
```

## Current State

```text
Phase 3C-1 Execution: STARTED_BY_OPERATOR
Phase 3C-1 Functional Verification: PASS
Phase 3C-1 Log Verification: HOLD — VPS MANUAL_REQUIRED
Freeze: NOT STARTED
Rollback: NOT EXECUTED
Phase 3C-2: NOT STARTED
Batch03: NOT STARTED
ADVS v1.0: PROPOSED, NOT APPROVED
```

## Required Next Step

Operator should provide read-only VPS access/error log evidence for the Phase 3C-1 verification window, or reviewer must explicitly record an ADVS exception.

Do not enter Freeze until this is resolved.
