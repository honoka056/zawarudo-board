# Phase 3B Batch02 Observation Report

Date: 2026-06-30  
Status: **POST-CUTOVER SAMPLE PASS / MANUAL EVIDENCE PASS**

## Scope

Batch manifest:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260630/batch02/batch02-manifest.tsv
```

Production base URL:

```text
https://majeur.zawarudo.org
```

Known state before this observation:

- Batch02 cutover package static gate review: GO.
- Batch02 quarantine directory exists.
- Batch02 rollback manifest exists.
- This observation did not execute cutover or rollback.
- This observation did not modify production.

## Manifest Summary

Manifest checksum:

```text
a7b563788bf64faac67345b18ef831f23854829e559416eee7f4cfb0bcc65860
```

Manifest shape:

```text
lines=101
entries=100
```

Summary:

- Files: 100
- Total bytes: 35,528,881
- Formats:
  - jpg: 40
  - png: 40
  - jpeg: 10
  - gif: 5
  - webp: 5
- Videos: excluded

## Local State Verification

Result: **PASS**

```text
total=100
local_absent=100
quarantine_present=100
quarantine_size_mismatch=0
```

Interpretation:

- All 100 Batch02 original VPS local paths are absent.
- All 100 Batch02 quarantine files are present.
- Quarantine file sizes match the manifest.

## Rollback Manifest Verification

Result: **PASS**

```text
rollback_lines=101
rollback_entries=100
```

Rollback manifest path:

```text
/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260630-batch02/rollback-manifest.tsv
```

## HTTP Fallback Sample Verification

Sample strategy:

- One file per extension type from Batch02.
- Covers `jpg`, `png`, `jpeg`, `gif`, `webp`.
- Body downloaded to `/tmp` for SHA256 comparison.

Result: **PASS**

| Ordinal | Filename | Type | HTTP | X-Archive-Origin | Content-Type | Content-Length | Body bytes | SHA256 | Result |
| --- | --- | --- | --- | --- | --- | ---: | ---: | --- | --- |
| 1 | `1584424262249.jpg` | jpg | 200 | nas | image/jpeg | 712968 | 712968 | match | PASS |
| 41 | `1586159850975.jpeg` | jpeg | 200 | nas | image/jpeg | 51402 | 51402 | match | PASS |
| 46 | `1586272416650.png` | png | 200 | nas | image/png | 380029 | 380029 | match | PASS |
| 91 | `1589391876464.gif` | gif | 200 | nas | image/gif | 467704 | 467704 | match | PASS |
| 96 | `1658458923909.webp` | webp | 200 | nas | image/webp | 275312 | 275312 | match | PASS |

Observed architecture state:

- `X-Archive-Origin: nas` is present on all sampled Batch02 responses.
- Since local VPS files are absent and sampled responses include `X-Archive-Origin: nas`, sampled files are being served through `@archive_nas` fallback.
- Content-Length matches manifest.
- Body byte count matches manifest.
- Body SHA256 matches manifest.

## Verification Command Context

The first HTTP verification attempt in the sandbox failed with DNS resolution error:

```text
curl: (6) Could not resolve host: majeur.zawarudo.org
```

The same read-only HTTP verification was rerun with approved network access and completed successfully.

## Log Verification Status

Initial observation status:

```text
VPS access/error log verification: NOT PERFORMED
NAS archive-origin access/error log verification: NOT PERFORMED
```

Manual evidence later provided by operator:

```text
VPS evidence: PASS
NAS evidence: PASS
requested_fail=0
error=0
ERROR_LOG PASS
NO_RELEVANT_ERRORS
```

Interpretation:

- VPS access/error log verification: PASS by operator report.
- NAS archive-origin access/error log verification: PASS by operator report.
- Request-aware monitoring has no `REQUESTED_FAIL`.
- Request-aware monitoring has no `ERROR`.
- Error-log review found no relevant archive migration errors.

## Overall Result

Post-cutover functional sample verification: **PASS**

Current status:

```text
ACCEPTED
```

Batch02 is final `ACCEPTED` after operator-provided VPS/NAS manual evidence was recorded.

Phase boundary:

- Batch03 not started.
- No rollback executed.
- No cutover executed by this observation.
- No reload.
- No production modification by this observation.
