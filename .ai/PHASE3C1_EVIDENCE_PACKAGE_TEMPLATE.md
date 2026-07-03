# Phase 3C-1 Evidence Package Template

**Project:** Zawarudo Board — `virtuelles/archive/src` dependency validation  
**Phase:** Phase 3C-1 — Volume Dependency Test  
**ADVS Version:** ADVS v1.0 Proposed  
**Evidence Package Version:** P3C1-EVIDENCE-v1.0-TEMPLATE  
**Status:** TEMPLATE — NOT EXECUTED — NOT ACCEPTED

This is a template. It is not evidence until execution data is recorded and reviewed. After acceptance, the completed Evidence Package must be immutable; corrections must use Evidence Addenda.

## 1. Gate Metadata

```text
Gate ID:
Phase:
Execution ID:
Execution Time:
Operator:
Reviewer:
Production Configuration ID:
Configuration Fingerprint:
Rollback Plan Version:
Evidence Package Version:
ADVS Version:
Result:
```

## 2. Production Configuration

```text
Production Configuration ID:
Configuration collection timestamp:
Collector:
```

Fingerprint items:

| Item | Value | SHA256 / Revision | Result |
| --- | --- | --- | --- |
| VPS nginx site config | | | |
| archive routing excerpt | | | |
| symlink inventory | | | |
| `/srv/majeur/virtuelles/archive/src` readlink | | | |
| NAS archive-origin compose/config | | | |
| NAS archive source path | | | |
| NAS archive-origin health | | | |
| Cloudflare rule revision/export | | | |
| rollback plan version | P3C1-ROLLBACK-v1 | | |
| ADVS version | ADVS v1.0 Proposed | | |

## 3. Execution Record

```text
Execution start:
Execution end:
Operator:
Reviewer available:
Execution method:
Expected local source state:
Rollback available:
```

Operator notes:

```text
PENDING
```

## 4. HTTP Verification Results

| Class | URL | Cache Busting | HTTP | X-Archive-Origin | Content-Type | Content-Length | Result |
| --- | --- | --- | ---: | --- | --- | ---: | --- |
| Batch01 image | | | | | | | |
| Batch02 image | | | | | | | |
| non-Batch old image | | | | | | | |
| recent archive image | | | | | | | |
| mp4 | | | | | | | |
| webm | | | | | | | |
| missing object | | | | | | | |

## 5. SHA256 Verification

| Class | URL | Expected SHA256 | Observed SHA256 | Result |
| --- | --- | --- | --- | --- |
| Batch01 image | | | | |
| Batch02 image | | | | |
| non-Batch old image | | | | |
| recent archive image | | | | |
| video sample, if practical | | | | |

## 6. Range 206 Verification

| Class | URL | Range Header | HTTP | Content-Range | X-Archive-Origin | Result |
| --- | --- | --- | ---: | --- | --- | --- |
| mp4 range | | | | | | |
| webm range | | | | | | |

## 7. Cloudflare Cache-Busting Verification

| Class | URL | Cache-Busting Token | CF-Cache-Status | X-Archive-Origin | HTTP | Result |
| --- | --- | --- | --- | --- | ---: | --- |
| image | | | | | | |
| video/range, if practical | | | | | | |

## 8. Latency Statistics

Each row should represent 10 sequential requests unless reviewer accepts a different count.

| Class | Request Count | Min ms | Median ms | P95 ms | Max ms | Timeout Count | Non-Expected Status Count | Result |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Batch01 image | | | | | | | | |
| Batch02 image | | | | | | | | |
| non-Batch image | | | | | | | | |
| recent image | | | | | | | | |
| mp4 | | | | | | | | |
| webm | | | | | | | | |
| range | | | | | | | | |
| cache-busting | | | | | | | | |

## 9. Repeated Request Stability

| Class | Request Count | Expected Status | Observed Statuses | Timeout Count | Intermittent Failure | Result |
| --- | ---: | --- | --- | ---: | --- | --- |
| image cached | | | | | | |
| image cache-busting | | | | | | |
| mp4 | | | | | | |
| webm | | | | | | |
| range | | | | | | |

## 10. VPS Log Summary

Access log:

```text
Reviewed window:
Requested samples:
REQUESTED_PASS:
REQUESTED_FAIL:
ERROR:
Relevant 4xx:
Relevant 5xx:
Result:
```

Error log:

```text
Reviewed window:
Relevant fallback/upstream errors:
Relevant timeout errors:
Unrelated ignored errors:
Result:
```

## 11. NAS Log Summary

Access log:

```text
Reviewed window:
Requested samples:
HTTP 200:
HTTP 206:
Relevant 4xx:
Relevant 5xx:
Result:
```

Error log:

```text
Reviewed window:
Relevant archive-origin errors:
Relevant timeout errors:
Result:
```

## 12. Rollback Status

```text
Rollback used: YES/NO
Rollback trigger, if used:
Rollback start:
Rollback end:
RTO observed:
Rollback verification:
Rollback result:
```

If rollback was not used:

```text
Rollback remained available throughout execution: YES/NO
```

## 13. Freeze Observation Log

Freeze starts only after immediate execution verification passes.

```text
Freeze start:
Freeze end:
Starting Configuration Fingerprint:
Ending Configuration Fingerprint:
Fingerprint match: YES/NO
```

Observation rows:

| Timestamp | Observation Type | Target | Evidence | Operator | Action Taken | Result | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| | | | | | | | |

## 14. Freeze Final Review

```text
Freeze duration completed:
Same Configuration Fingerprint:
No forbidden action during Freeze:
No unresolved user-visible failures:
No relevant VPS/NAS errors:
Reviewer result:
```

## 15. Operator Sign-Off

```text
Operator:
Timestamp:
Statement:
```

## 16. Reviewer Sign-Off

```text
Reviewer:
Timestamp:
Decision:
Accepted evidence package version:
Notes:
```

## 17. Acceptance Result

```text
Result:
Conformance status:
Evidence package immutable from:
Addendum path, if any:
Next gate:
```

Allowed results:

- `EXECUTION_PASS_ENTER_FREEZE`
- `HOLD`
- `FAIL_ROLLBACK_USED`
- `ACCEPTED_AFTER_FREEZE`
- `NON_CONFORMING`
- `CONFORMANT_WITH_RECORDED_EXCEPTION`

## 18. Evidence Addenda

If required, addenda must be created as separate files and referenced here.

| Addendum | Reason | Acceptance Impact | Reviewer |
| --- | --- | --- | --- |
| | | | |
