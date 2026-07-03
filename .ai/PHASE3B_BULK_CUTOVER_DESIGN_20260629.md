# Phase 3B Bulk Cutover Design — Draft

## Goal

Gradually reduce VPS local archive/src dependency by moving a controlled batch of local files out of the live local path, while verifying that production requests fall back to NAS archive-origin successfully.

This is a design only. Do not implement without explicit approval.

## Principles

- Small batches, reversible at each step.
- Never delete archive media during cutover.
- Only rename/move local VPS files into a reversible quarantine path.
- NAS mirror must be verified before each batch.
- Functional verification must pass before increasing batch size.
- No PHP, Cloudflare, or NAS config changes.
- nginx config remains the Phase 2C local-first + NAS fallback design.

## Proposed Batch Model

Use staged batches:

1. Batch 0: already completed Phase 3A single canonical file.
2. Batch 1: 10 low-risk image files.
3. Batch 2: 50 mixed image files.
4. Batch 3: 10 video files.
5. Batch 4: larger mixed batch only after prior batches pass and observation window is clean.

Batch file selection should avoid recently modified files and should prefer archive media with confirmed NAS checksum match.

## Preflight For Each Batch

For each candidate file:

- Exists on VPS local archive/src.
- Exists on NAS archive-origin data path.
- Size matches.
- SHA256 matches for the full batch or a risk-adjusted subset.
- File is not already in a prior cutover backup/quarantine path.
- URL path is derivable as `/virtuelles/archive/src/{filename}`.

Generate a manifest:

```text
filename size sha256 vps_path nas_path
```

## Cutover Mechanism

Do not delete. Rename or move local VPS files into a batch-specific quarantine directory outside the live path, for example:

```text
/mnt/debian3/virtuelles/archive/src/.phase3b-quarantine/20260629-batch01/
```

Because dot directories under the source path may still be web-accessible if directly requested, evaluate whether the quarantine should instead live outside served archive/src before implementation.

Preferred safe option:

```text
/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260629-batch01/
```

The script must record an exact rollback manifest mapping original path to quarantine path.

## Functional Verification

For each batch:

- Sample every file for HTTP 200 if batch <= 50.
- For larger batches, verify all images with HEAD/GET headers and a representative body checksum sample.
- Verify at least one mp4/webm Range request -> 206 when video files are included.
- Verify `X-Archive-Origin: nas` on each tested fallback response.
- Verify `Content-Length` and `Content-Type`.
- Verify VPS access log contains requests.
- Verify NAS access log contains requests with 200/206 and expected paths.
- Verify NAS error log remains clean.

## Rollback

Rollback moves files from quarantine back to their original paths using the recorded manifest.

Rollback must:

- Refuse to overwrite an existing restored path.
- Preserve owner/mode where possible.
- Verify restored size and checksum.
- Run no nginx reload.

## Stop Conditions

Immediately stop and do not repair automatically if:

- Any candidate is missing on NAS.
- Any size/checksum mismatch is found.
- Any fallback response is not 200/206 as expected.
- `X-Archive-Origin: nas` is missing on fallback requests.
- NAS access log does not show the expected request.
- VPS access log cannot be verified.
- NAS error log records relevant errors.

## Phase 3B Open Questions

- Final quarantine location: inside archive tree or outside served tree.
- Batch size and first batch file list.
- Whether to include videos in Batch 1 or keep images-only first.
- Observation window after each batch.
- Whether to add archive-specific VPS log format before larger batches.
