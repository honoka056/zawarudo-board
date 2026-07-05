# Konomi FTP Media Backend Extension Plan - 02 / 64

Date: 2026-07-04 UTC

## Goal

Extend the proven `/00` Pixmicat FTP media backend model to `/02` and `/64`.

This plan keeps thumbnails local and moves only large media under `src/` to the NAS FTP/HTTP path:

- `/02/src/<file>` -> `https://image.2cha.org/02/src/<file>`
- `/64/src/<file>` -> `https://image.2cha.org/64/src/<file>`

## Current Verified Facts

- `/var/www/konomi/02/lib/fileio/fileio.ftp.php` exists.
- `/var/www/konomi/64/lib/fileio/fileio.ftp.php` exists.
- `/00`, `/02`, and `/64` `fileio.ftp.php` have the same SHA-256:
  `6cfe9ef82a5e02d48305e945891875d0dacfb2979dcd32a6dbb418b6ba8348fa`
- `/02/config.php` currently uses `FILEIO_BACKEND = normal`.
- `/64/config.php` currently uses `FILEIO_BACKEND = normal`.
- `/02/src` is about `97M`, `234` files.
- `/64/src` is about `1.9G`, `3433` files.
- `/02/thumb` and `/64/thumb` remain local.
- NAS-side probe passed for:
  - FTP upload
  - FTP size
  - public HTTP read
  - FTP delete

## Safety Model

1. Do not delete local `/02/src` or `/64/src` during cutover.
2. Backfill existing `src` files to NAS first.
3. Do not overwrite same-name remote files with different size.
4. Switch config only after backfill verification passes.
5. Keep config backups for rollback.
6. Rollback means restoring `FILEIO_BACKEND=normal`; local `src` files remain available.

## Script Order

### 1. Preflight

Read-only:

```bash
bash /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/preflight-konomi-ftp-02-64.sh
```

### 2. Backfill Dry Run

Read-only remote listing/size checks, no upload:

```bash
php /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/backfill-konomi-ftp-src.php --board=02
php /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/backfill-konomi-ftp-src.php --board=64
```

### 3. Backfill Execute

Uploads missing `/02/src` and `/64/src` files to NAS. Does not delete local files.

```bash
php /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/backfill-konomi-ftp-src.php --board=02 --execute
php /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/backfill-konomi-ftp-src.php --board=64 --execute
```

### 4. Config Cutover Dry Run

Shows intended config changes without writing:

```bash
php /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/install-konomi-ftp-config-02-64.php
```

### 5. Config Cutover Execute

Creates backups and updates `/02/config.php` and `/64/config.php`.

Run with `sudo` only if the normal user cannot write the config files:

```bash
php /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/install-konomi-ftp-config-02-64.php --execute
```

### 6. Post-Cutover Verification

After config cutover:

- open `/02/` and `/64/`
- verify old images load from `https://image.2cha.org/02/src/` and `https://image.2cha.org/64/src/`
- test a new upload on each board during an approved window
- test user deletion/admin deletion for a disposable post
- verify local thumbnails still render
- verify no probe files remain

## Rollback

Restore the backups created by the install script.

Example:

```bash
bash /home/linne056/codex-test/projects/zawarudo-board/staging/konomi-ftp-02-64-20260704/rollback-konomi-ftp-config-02-64.sh \
  /var/www/konomi/02/config.php.bak-konomi-ftp-YYYYMMDDTHHMMSSZ \
  /var/www/konomi/64/config.php.bak-konomi-ftp-YYYYMMDDTHHMMSSZ
```

Use `sudo bash ...` only if restoring requires root.

## Not Included

- No deletion of local `src`.
- No nginx changes.
- No NAS permission changes.
- No FTP password is written into these staging files.
