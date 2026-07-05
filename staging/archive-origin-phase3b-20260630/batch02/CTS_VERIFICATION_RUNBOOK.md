# Phase 3B Batch 0002 CTS Verification Runbook

## Current CTS Limitation

CTS-1 currently has one canonical asset and does not yet support batch manifests. Therefore Batch 0002 verification should use the manifest as the batch source of truth and CTS concepts/status semantics for reporting.

No CTS asset promotion is performed in Batch 0002 package preparation.

## Required Verification After Cutover

For each file in:

```text
staging/archive-origin-phase3b-20260630/batch02/batch02-manifest.tsv
```

Verify:

- HTTP status: 200
- `X-Archive-Origin: nas`
- `Content-Length` equals `size_bytes`
- `Content-Type` is appropriate for extension
- NAS access log contains request
- VPS access log contains request

## Recommended Execution Strategy

For Batch 0002, verify all 100 files because total size is only about 33.88 MiB.

Expected status model:

- HTTP/content/header checks: `PASS` or `FAIL`
- VPS access log: manual root verification if needed
- NAS access log: SSH read-only verification

## Report Expectations

The verification report should include:

- batch id
- manifest SHA256
- total files
- total bytes
- per-file status
- aggregate status
- manual log verification status

Do not proceed to larger batches until Batch 0002 verification and observation pass.
