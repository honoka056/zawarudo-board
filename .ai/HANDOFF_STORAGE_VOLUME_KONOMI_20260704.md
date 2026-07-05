# Handoff: Storage / Volume / Konomi 00-64 Review - 2026-07-04

## Current State

- User decided not to upgrade the Linode root disk now.
- Current operational direction: replace the 80G Linode volume with a smaller 30G mounted volume if dependency and capacity checks are acceptable.
- No implementation is authorized for this Konomi storage idea yet.
- Stop point: read-only review was in progress; no production file was modified.

## Completed Work Before This Handoff

### NAS-M01 Archive Media Backfill

- Status: PASS approved by user.
- Backfilled `/srv/majeur/virtuelles/archive/src/` to NAS destination:
  `linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/`
- Rsync used no delete behavior.
- Post-copy verification showed all 218 backfilled local files matched by SHA256 on NAS.

### NAS-S01 Archive Serving Cutover

- Status: installed manually by user and verified.
- Current public archive serving path:
  `/virtuelles/archive/src/`
- nginx now forces this path to NAS via reverse proxy to:
  `http://100.64.141.13:8080`
- Verification passed:
  - existing archive image: HTTP 200, `x-archive-origin: nas`
  - backfilled archive image: HTTP 200, `x-archive-origin: nas`
  - MP4 Range request: HTTP 206, `x-archive-origin: nas`
  - missing file: HTTP 404, `x-archive-origin: nas`
- Install/rollback scripts were hardened with HTTP health checks only.

## Volume Dependency Findings So Far

- Known remaining large live volume dependency:
  `/srv/majeur/virtuelles/src -> /mnt/debian3/virtuelles/src`
- User already understands this path is still active and uses mounted storage.
- `/mnt/debian3/virtuelles/src` was about 18G.
- `/mnt/debian3/virtuelles/archive/src` was about 40G and is no longer the serving origin after NAS-S01, but archive writer semantics still need care before deletion.
- A 30G volume is plausible only if it keeps live data such as `/mnt/debian3/virtuelles/src` and does not keep the old 40G archive copy.

## RAM / Swap Findings

- Current 1GB RAM instance is tight but usable.
- Swap was already in use.
- Adding 1G swap would reduce OOM risk but will not improve speed.
- Extra swap should not be placed on the nearly-full root disk; if added, place it on the retained data volume after the new 30G layout is decided.

## Konomi 00 / 64 Read-Only Findings

User asked about `/var/www/konomi`:

```text
2.0G  64
503M  00
```

Confirmed so far:

- `/var/www/konomi/00/config.php`
  - `FILEIO_BACKEND` is `ftp`.
  - Large images/videos are uploaded through FTP over Tailscale to NAS.
  - Thumbnails remain local under `thumb/`.
  - The remote URL points at the existing image domain/path.
  - Do not copy secrets into new documentation; read the live config if needed.
  - 2026-07-04 UTC FTP probe using the live `/00/config.php` settings confirmed:
    - backend: `ftp`
    - host: `100.64.141.13`
    - port: `21`
    - remote dir: `/00/src`
    - public base: `https://image.2cha.org/00/src/`
    - remote thumbnail upload: `false`
    - test upload: PASS
    - remote size check: PASS
    - test delete: PASS
    - test file was deleted after verification
    - FTP password was not copied into this document.

- `/var/www/konomi/64/config.php`
  - `FILEIO_BACKEND` is `normal`.
  - `IMG_DIR` is `src/`.
  - `THUMB_DIR` is `thumb/`.
  - This means board 64 currently stores media locally under `/var/www/konomi/64/src` unless another layer outside Pixmicat changes the path.
  - No symlink was found under `/var/www/konomi/64` during the read-only scan.

- 2026-07-04 UTC NAS readiness probe for future `/02` and `/64` FTP media paths:
  - NAS operator reported these host paths exist and match `/00/src` ownership model:
    - `/srv/local-image/02/src`
    - `/srv/local-image/64/src`
  - VPS probe reused the live `/00/config.php` FTP credentials without changing any Konomi config.
  - `/02/src` probe:
    - `ftp_chdir`: PASS
    - test upload: PASS
    - remote size check: PASS (`51` bytes)
    - public HTTP read from `https://image.2cha.org/02/src/<probe>`: PASS (`HTTP/1.1 200 OK`)
    - test delete: PASS
  - `/64/src` probe:
    - `ftp_chdir`: PASS
    - test upload: PASS
    - remote size check: PASS (`51` bytes)
    - public HTTP read from `https://image.2cha.org/64/src/<probe>`: PASS (`HTTP/1.1 200 OK`)
    - test delete: PASS
  - Probe files were deleted after verification.
  - FTP password was not copied into this document.

- Symlinks found under board 00 only:
  - `/var/www/konomi/00/src.bak.local -> /mnt/debian3/konomi/00/src`
  - `/var/www/konomi/00/src.old.link -> /mnt/2cha/00/src`
  - `/var/www/konomi/00/src.symlink.bak -> /mnt/2cha/00/src`

## User's New Idea To Evaluate

The user proposed a design similar to the current archive serving setup:

1. User uploads to board 64 normally.
2. After upload, media is transferred to the NAS over Tailscale.
3. nginx serves the same public URL through reverse proxy, so URLs do not change.

Initial assessment:

- This is technically feasible.
- It is not the same as board 00's current FTP backend.
- It is closer to the archive model:
  - application URL stays the same;
  - NAS becomes the serving origin for media;
  - nginx handles public continuity.
- The risky part is writer semantics:
  - after upload, when is the local file safe to remove?
  - how are failed NAS transfers handled?
  - how are deletes propagated?
  - do Pixmicat features assume local `IMG_DIR` for copy, admin tools, hash tools, rebuilds, or deletion?

## Do Not Do Yet

- Do not change `/var/www/konomi/64/config.php`.
- Do not switch `FILEIO_BACKEND` for board 64 yet.
- Do not add nginx proxy locations for `/64/src/` yet.
- Do not delete or move `/var/www/konomi/64/src`.
- Do not shrink or detach the 80G volume until a concrete migration and rollback plan is approved.
- Do not start implementation without explicit START authorization.

## Recommended Next Session Start

Suggested next prompt:

```text
請讀取 .ai/HANDOFF_STORAGE_VOLUME_KONOMI_20260704.md。
只做唯讀分析：評估 Konomi 64 是否可採用 archive-like NAS serving 方案。
不得實作、不得修改設定、不得 reload nginx。
```

Recommended read-only checks next:

- Measure exact board 64 directory sizes with permission-aware commands.
- Inspect `/var/www/konomi/64/lib/fileio/fileio.normal.php`.
- Inspect Pixmicat call sites for:
  - `uploadImage`
  - `deleteImage`
  - `imageExists`
  - direct `IMG_DIR` filesystem access
  - admin hash/copy/rebuild tools
- Inspect nginx serving behavior for `/64/src/`.
- Compare with board 00's FTP behavior without exposing FTP secrets in docs.
- Produce one of these decisions:
  - keep 64 local for now;
  - switch 64 to FTP like 00;
  - design a new archive-like NAS proxy/sync plan for 64.

## Current Active Patch

None for Konomi 64.

## 2026-07-04 UTC Update: Konomi 02/64 FTP Media Backend Cutover

User approved execution after NAS paths were prepared.

Completed:

- `/02/src` backfill to NAS FTP/HTTP path:
  - local files: `234`
  - uploaded: `234`
  - conflict: `0`
  - failed: `0`
  - local bytes: `100261569`
  - remote bytes: `100261569`
- `/64/src` backfill to NAS FTP/HTTP path:
  - local files: `3433`
  - uploaded: `3433`
  - conflict: `0`
  - failed: `0`
  - local bytes: `2018154933`
  - remote bytes: `2018154933`
- Public HTTP media checks passed:
  - `https://image.2cha.org/02/src/1782885847086.jpg` returned HTTP 200.
  - `https://image.2cha.org/64/src/1782812939351.jpg` returned HTTP 200.
- User manually ran the config installer with sudo.
- `/var/www/konomi/02/config.php` now uses:
  - `FILEIO_BACKEND=ftp`
  - remote dir `/02/src`
  - public base `https://image.2cha.org/02/src/`
  - remote thumbnails disabled
- `/var/www/konomi/64/config.php` now uses:
  - `FILEIO_BACKEND=ftp`
  - remote dir `/64/src`
  - public base `https://image.2cha.org/64/src/`
  - remote thumbnails disabled
- Config syntax checks passed for both boards.
- Backups created:
  - `/var/www/konomi/02/config.php.bak-konomi-ftp-20260704T211115Z`
  - `/var/www/konomi/64/config.php.bak-konomi-ftp-20260704T211115Z`
- `mode=remake` was run for `/02` and `/64` with correct CLI server variables:
  - `HTTP_HOST=2cha.org`
  - `PHP_SELF=/02/pixmicat.php` or `/64/pixmicat.php`
- Public board pages now emit:
  - large media: `https://image.2cha.org/{02,64}/src/...`
  - thumbnails: `//2cha.org/{02,64}/thumb/...`
- Verified no generated page sample still contains the broken `//thumb/...` form after the corrected remake.
- Public page checks passed:
  - `https://2cha.org/02/` contains `https://image.2cha.org/02/src/...`
  - `https://2cha.org/64/` contains `https://image.2cha.org/64/src/...`

Known residual:

- `/64` CLI remake still emits existing `error.log` permission warnings from `lib/lib_simplelogger.php`; this was already present in prior maintenance notes and did not prevent static page regeneration.
- Local `/02/src` and `/64/src` were intentionally retained for rollback safety. Do not delete them until a separate retention/removal plan is approved.
- FTP credentials are present in production config files but are intentionally not copied into this handoff.
