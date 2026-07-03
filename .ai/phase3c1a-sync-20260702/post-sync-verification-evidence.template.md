# Phase 3C-1A Post-Sync Verification Evidence Template

**Rule ID:** P3C1A-SYNC-v1  
**Status:** TEMPLATE — SYNC NOT EXECUTED  

This template is for a future separately approved sync execution. It is not authorization to run rsync.

## Execution Metadata

```text
Execution ID:
Operator:
Reviewer:
Execution timestamp UTC:
Approved by:
Source path:
Destination path:
Rsync exit code:
Result:
```

## Safety Confirmation

```text
no --delete used: YES/NO
--ignore-existing used: YES/NO
no overwrite observed: YES/NO
no production PHP/nginx/Docker/Cloudflare/NAS config change: YES/NO
no rollback: YES/NO
no cleanup: YES/NO
no Phase 3C-2: YES/NO
no Batch03: YES/NO
```

## Source vs NAS Manifest Verification

| filename | source size | NAS size | source SHA256 | NAS SHA256 | result |
| --- | ---: | ---: | --- | --- | --- |
| | | | | | |

## Public URL Verification

| filename | URL | HTTP | X-Archive-Origin | Content-Length | SHA256 match | result |
| --- | --- | ---: | --- | ---: | --- | --- |
| | | | | | | |

Expected for NAS fallback sample:

```text
HTTP: 200
X-Archive-Origin: nas
Content-Length: match
SHA256: match
```

## Latency Verification

| sample class | count | min ms | median ms | p95 ms | max ms | timeout count | non-expected status count | result |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| new archive image sample | | | | | | | | |

## Log Verification

VPS access/error logs:

```text
Reviewed window:
Access sample present:
Relevant 4xx:
Relevant 5xx:
Relevant upstream/archive errors:
Result:
```

NAS archive-origin access/error logs:

```text
Reviewed window:
Access sample present:
Relevant 4xx:
Relevant 5xx:
Relevant archive-origin errors:
Result:
```

## Reviewer Decision

```text
Decision: GO / HOLD / NO-GO
Reason:
Freeze re-entry authorized by this document: NO
```

Freeze re-entry requires a separate Freeze Entry Review.
