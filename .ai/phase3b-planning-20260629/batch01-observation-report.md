# Phase 3B-1 Batch 0001 Observation Report

Date: 2026-06-29  
Status: **POST-CUTOVER SAMPLE PASS / LOG CHECKS MANUAL_REQUIRED**

## Scope

Batch manifest:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Production base URL:

```text
https://majeur.zawarudo.org
```

Known operator result before this observation:

- Cutover script: PASS
- Batch01 local VPS files moved to quarantine: PASS
- nginx reload: not executed
- rollback manifest: created
- rollback script: available

## Manifest Summary

- Manifest lines: 101 including header
- Batch files: 100
- Total bytes: 34,514,171
- Formats:
  - jpg: 40
  - png: 40
  - jpeg: 10
  - webp: 5
  - gif: 5
- Videos: excluded

## Local State Verification

Result: **PASS**

```text
total=100 local_absent=100 quarantine_present=100 quarantine_size_mismatch=0
```

Interpretation:

- All 100 Batch01 original VPS local paths are absent.
- All 100 quarantine files are present.
- Quarantine file sizes match the manifest.

## Rollback Manifest Verification

Result: **PASS**

```text
rollback_manifest_readable=YES lines=101 entries=100
```

Rollback manifest path:

```text
/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260629-batch01/rollback-manifest.tsv
```

## HTTP Fallback Sample Verification

Sample strategy:

- One file per extension type from Batch01.
- Covers `jpg`, `png`, `jpeg`, `gif`, `webp`.
- Body downloaded to `/tmp` for SHA256 comparison.

Result: **PASS**

| Ordinal | Filename | Type | HTTP | X-Archive-Origin | Content-Type | Content-Length | SHA256 | Result |
| --- | --- | --- | --- | --- | --- | ---: | --- | --- |
| 1 | `1580575318418.jpg` | jpg | 200 | nas | image/jpeg | 181968 | match | PASS |
| 2 | `1580575379790.png` | png | 200 | nas | image/png | 147936 | match | PASS |
| 46 | `1584776389950.jpeg` | jpeg | 200 | nas | image/jpeg | 421611 | match | PASS |
| 52 | `1585079204597.gif` | gif | 200 | nas | image/gif | 590395 | match | PASS |
| 96 | `1657991403239.webp` | webp | 200 | nas | image/webp | 342310 | match | PASS |

Observed architecture state:

- `X-Archive-Origin: nas` is present on all sampled Batch01 responses.
- Since local VPS files are absent and responses include `X-Archive-Origin: nas`, sampled files are being served through `@archive_nas` fallback.
- Content-Length matches manifest.
- Body SHA256 matches manifest.

## CTS Verification

CTS-1 currently does not support batch manifests, so Batch01 verification used manifest-driven checks with CTS status semantics.

CTS local sanity check was also run for the existing Phase 3A canonical asset:

```text
asset: phase3a-canonical-jpg
mode: local
result: MANUAL_REQUIRED
```

CTS check details:

- VPS file: PASS
- HTTP status: PASS
- Content-Type: PASS
- Content-Length: PASS
- `X-Archive-Origin`: PASS expected absent for local mode
- body SHA256: PASS
- VPS access log: MANUAL_REQUIRED

CTS report:

```text
projects/zawarudo-board/.ai/CTS/reports/20260629-171239-local-phase3a-canonical-jpg/report.txt
```

## Log Verification Status

VPS access/error logs:

```text
/var/log/nginx/zawarudo.log
/var/log/nginx/zawarudo_error.log
```

Status: **MANUAL_REQUIRED**

Reason:

- Files are present but not readable by the non-root Codex user.
- No sudo was attempted.

NAS archive-origin logs:

```text
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log
```

Status: **MANUAL_REQUIRED**

Reason:

- NAS log path is not present on the current VPS filesystem.
- Verify on NAS host or through an approved read-only access method.

Manual log checklist:

- VPS access log contains the sampled Batch01 URLs.
- NAS archive-origin access log contains the sampled Batch01 URLs with 200 responses.
- NAS archive-origin error log has no relevant new errors for the sampled URLs.
- VPS error log has no relevant new fallback/upstream errors for the sampled URLs.

Sample URLs to check:

```text
/virtuelles/archive/src/1580575318418.jpg
/virtuelles/archive/src/1580575379790.png
/virtuelles/archive/src/1584776389950.jpeg
/virtuelles/archive/src/1585079204597.gif
/virtuelles/archive/src/1657991403239.webp
```

## Overall Result

Post-cutover functional sample verification: **PASS**

Remaining manual checks:

- VPS access/error log verification.
- NAS archive-origin access/error log verification.

Do not start Batch02 until the observation window and manual log checks are accepted.
