# Phase 3B Batch02 Planning Report

Date: 2026-06-30

Status: **PLANNING COMPLETE / READY FOR GATE REVIEW**

## Scope

This is a planning-only report for the next Phase 3B batch after Batch01 acceptance.

Allowed work performed:

- Batch02 candidate selection.
- Batch02 manifest creation.
- VPS local size and SHA256 collection.
- NAS mirror size and SHA256 collection over read-only SSH.
- VPS/NAS comparison.
- Planning documentation update.

Not performed:

- No cutover script was created.
- No rollback script was created.
- No production file was moved, renamed, deleted, or modified.
- No nginx, PHP, Docker, Cloudflare, NAS service, or VPS service was modified.
- No cutover was executed.
- Batch02 was not started.

## Input Gate

The previous gate review found:

- Batch01 remains `ACCEPTED`.
- Batch01 manual VPS/NAS monitoring evidence is PASS.
- Batch02 may proceed only to planning.

## Candidate Strategy

Batch02 intentionally keeps a similar risk profile to Batch01:

- image-only assets
- no `mp4`
- no `webm`
- each file <= 1 MiB
- stable old archive files
- Batch01 filenames excluded
- extension distribution matched to Batch01:
  - `jpg`: 40
  - `png`: 40
  - `jpeg`: 10
  - `gif`: 5
  - `webp`: 5

Reason for excluding video:

- CTS-1 does not yet have mature batch manifest or video/range coverage.
- Batch02 should not add Range-specific risk before a separate gate approves that expansion.

## Manifest

Manifest path:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-manifest.tsv
```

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

| Metric | Value |
| --- | ---: |
| files | 100 |
| total bytes | 35,528,881 |
| videos | 0 |
| max file size policy | <= 1 MiB |

Extension distribution:

| Extension | Count |
| --- | ---: |
| jpg | 40 |
| png | 40 |
| jpeg | 10 |
| gif | 5 |
| webp | 5 |

## Verification

VPS source path:

```text
/mnt/debian3/virtuelles/archive/src
```

Manifest public path pattern:

```text
/virtuelles/archive/src/{filename}
```

Manifest VPS path pattern:

```text
/srv/majeur/virtuelles/archive/src/{filename}
```

NAS mirror path pattern:

```text
/srv/ssd-public/zawarudo/virtuelles/archive/src/{filename}
```

Read-only NAS verification method:

```text
ssh -i ~/.ssh/konomi_sftp linne056@100.64.141.13
```

Comparison result:

```text
total=100
missing=0
size_mismatch=0
sha_mismatch=0
```

Conclusion:

- All 100 Batch02 candidate files exist on the VPS local archive path.
- All 100 Batch02 candidate files exist on the NAS mirror path.
- VPS/NAS size comparison: PASS.
- VPS/NAS SHA256 comparison: PASS.

## Current Readiness

Batch02 is:

```text
READY FOR CUTOVER GATE REVIEW
```

Batch02 is not:

```text
READY FOR CUTOVER
```

Before any cutover can be approved, the next gate should explicitly review:

- manifest checksum
- candidate risk profile
- rollback/quarantine design
- monitoring/evidence plan
- whether HTTP verification should cover all 100 files or representative samples
- whether to keep Batch02 image-only
- operator approval for state-changing cutover preparation

## Blockers / Limits

No blocker was found for completing Batch02 planning.

Limits that remain before cutover approval:

- No Batch02 cutover script exists.
- No Batch02 rollback script exists.
- No Batch02 quarantine path or rollback manifest exists because cutover has not been prepared or executed.
- CTS-1 still cannot directly consume batch manifests.
- Video/range assets remain excluded.
- Production has not been modified.

## Boundary

Stop here and proceed to a separate Gate Review before any cutover preparation or production action.
