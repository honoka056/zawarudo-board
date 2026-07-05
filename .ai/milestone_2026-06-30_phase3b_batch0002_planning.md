# Milestone — Phase 3B Batch02 Planning

**Project:** Zawarudo Board — `virtuelles/archive/src` NAS fallback migration  
**Phase:** Phase 3B — Batch02 Planning  
**Date:** 2026-06-30  
**Status:** PLANNING COMPLETE — READY FOR CUTOVER GATE REVIEW

This milestone records planning-only work. No production changes, cutover, rollback, reload, rename, delete, rsync, Docker, PHP, Cloudflare, nginx, NAS service change, or CTS feature change was performed.

## Inputs

Batch01 status:

```text
ACCEPTED
```

Batch02 planning authorization:

- candidate selection allowed
- Batch02 manifest allowed
- VPS/NAS size and SHA256 comparison allowed
- planning documentation allowed
- cutover/rollback scripts not allowed
- production modification not allowed
- cutover not allowed

## Manifest

Created:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-manifest.tsv
```

Manifest checksum:

```text
a7b563788bf64faac67345b18ef831f23854829e559416eee7f4cfb0bcc65860
```

Manifest line count:

```text
101 lines including header
100 entries
```

## Candidate Summary

| Metric | Value |
| --- | ---: |
| files | 100 |
| total bytes | 35,528,881 |
| image-only | yes |
| mp4/webm | excluded |
| max file size policy | <= 1 MiB |

Extension distribution:

| Extension | Count |
| --- | ---: |
| jpg | 40 |
| png | 40 |
| jpeg | 10 |
| gif | 5 |
| webp | 5 |

Selection policy:

- Exclude Batch01 filenames.
- Keep Batch02 close to Batch01 size and media risk.
- Use image-only stable old archive files.
- Avoid video/range expansion until a later explicit gate approves it.

## Verification

VPS local archive source:

```text
/mnt/debian3/virtuelles/archive/src
```

NAS mirror source:

```text
/srv/ssd-public/zawarudo/virtuelles/archive/src
```

Verification method:

- local `stat` and `sha256sum` for VPS files
- read-only SSH to NAS using `~/.ssh/konomi_sftp`
- NAS-side `stat` and `sha256sum`
- filename-by-filename comparison

Result:

```text
total=100
missing=0
size_mismatch=0
sha_mismatch=0
```

Verdict:

- VPS/NAS size match: PASS.
- VPS/NAS SHA256 match: PASS.
- Batch02 manifest integrity: PASS.

## Artifacts

Planning report:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-planning-report.md
```

Manifest:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-manifest.tsv
```

## Explicit Non-Artifacts

The following were intentionally not created:

- Batch02 cutover script
- Batch02 rollback script
- Batch02 staging operational package
- Batch02 quarantine directory
- Batch02 rollback manifest

## Current Status

Batch02 is:

```text
READY FOR CUTOVER GATE REVIEW
```

Batch02 is not:

```text
READY FOR CUTOVER
```

Next required step:

- Perform a separate Gate Review to decide whether Batch02 can proceed to cutover preparation.

Phase boundary:

- Do not create cutover/rollback scripts without explicit approval.
- Do not execute cutover.
- Do not modify production.
