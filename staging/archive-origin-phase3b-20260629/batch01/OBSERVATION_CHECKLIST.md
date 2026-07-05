# Phase 3B Batch 0001 Observation Checklist

## Scope

Observe the first micro batch after manual cutover.

Batch manifest:

```text
staging/archive-origin-phase3b-20260629/batch01/batch01-manifest.tsv
```

Batch summary:

- Files: 100
- Types: images only (`jpg`, `jpeg`, `png`, `webp`, `gif`)
- Total size: 34,514,171 bytes
- Videos: none

## Required Immediate Checks

- Cutover script reports PASS.
- 100 original VPS paths are absent.
- 100 quarantine files exist.
- HTTP fallback verification returns 200 for selected/all batch files.
- `X-Archive-Origin: nas` appears on fallback responses.
- `Content-Length` matches manifest.
- `Content-Type` matches extension expectation.
- NAS access log records 200 responses for tested files.
- VPS access log records tested requests.
- NAS error log remains clean.

## Observation Window

Recommended first window:

```text
60 minutes
```

Pass criteria:

- No relevant user reports.
- No 5xx attributable to archive fallback.
- NAS origin remains reachable.
- NAS access log records expected requests.
- NAS error log remains clean.

## Stop / Rollback Conditions

Rollback immediately if:

- Any tested fallback returns non-200.
- `X-Archive-Origin: nas` is missing on a cutover file.
- Content-Length mismatches manifest.
- NAS origin logs relevant errors.
- VPS/NAS logs cannot confirm requests.
- Operator observes user-visible image failures.

Rollback script:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-rollback-vps.sh
```
