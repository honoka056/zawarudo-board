# Milestone — Phase 3B-1 Batch 0001 Prepared

**Project:** Zawarudo Board — `virtuelles/archive/src` NAS mirror-first migration  
**Phase:** Phase 3B-1 — Micro Batch Cutover Preparation  
**Date:** 2026-06-29  
**Status:** CUTOVER EXECUTED BY OPERATOR — POST-CUTOVER SAMPLE PASS / LOG CHECKS MANUAL_REQUIRED

## Batch Manifest

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Summary:

- Files: 100
- Total size: 34,514,171 bytes
- Image-only: yes
- mp4/webm: excluded
- VPS/NAS size match: PASS
- VPS/NAS SHA256 match: PASS

## Prepared Artifacts

Cutover script:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-cutover-vps.sh
```

Rollback script:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-rollback-vps.sh
```

Observation checklist:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/OBSERVATION_CHECKLIST.md
```

CTS verification runbook:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/CTS_VERIFICATION_RUNBOOK.md
```

## Scope Boundaries

- Cutover was executed manually by the operator on VPS Production after review.
- 100 Batch01 local VPS files were moved to quarantine.
- Rollback manifest was created.
- Rollback script remains available.
- No rollback executed by Codex.
- No rsync executed.
- No nginx reload.
- No nginx/PHP/Cloudflare/NAS changes.

## Post-Cutover Observation

Observation report:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-observation-report.md
```

Results:

- Local VPS Batch01 files absent: PASS (`100/100`)
- Quarantine files present: PASS (`100/100`)
- Quarantine size check: PASS
- Rollback manifest readable: PASS (`100` entries)
- HTTP fallback sample: PASS
- `X-Archive-Origin: nas`: PASS for sampled files
- Content-Length: PASS for sampled files
- Content-Type: PASS for sampled files
- Body SHA256: PASS for sampled files
- CTS local sanity check: MANUAL_REQUIRED due root-only VPS log check; HTTP/content checks PASS
- VPS access/error log: MANUAL_REQUIRED
- NAS access/error log: MANUAL_REQUIRED

## Next Step

Do not start Batch02 until the observation window and manual log checks are accepted.
