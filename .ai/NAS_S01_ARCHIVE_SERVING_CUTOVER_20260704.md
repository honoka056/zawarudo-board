# NAS-S01 Archive Serving Cutover

Status: PREPARED - AWAITING MANUAL ROOT INSTALL
Date: 2026-07-04
Patch: NAS-S01
Scope: switch `/virtuelles/archive/src/` serving from VPS local-first behavior
to NAS-origin behavior through the existing nginx `@archive_nas` proxy path.

## Authorization

Reviewer authorized:

```text
START NAS-S01 Archive Serving Cutover
```

## Proposed Production Change

Target file:

```text
/etc/nginx/sites-available/majeur.zawarudo.org
```

Reviewed one-line change:

```diff
-        try_files $uri @archive_nas;
+        try_files /__nas_s01_force_archive_nas_origin_20260704__ @archive_nas;
```

This keeps the existing `@archive_nas` proxy configuration intact and forces
all `/virtuelles/archive/src/` requests to use the NAS origin path instead of
checking the VPS local filesystem first.

## Prepared Artifacts

```text
staging/nas-s01-20260704/majeur.zawarudo.org.before
staging/nas-s01-20260704/majeur.zawarudo.org.after
staging/nas-s01-20260704/install-nas-s01-cutover.sh
staging/nas-s01-20260704/rollback-nas-s01-cutover.sh
staging/nas-s01-20260704/verify-nas-s01-cutover.sh
```

## Pre-Install Audit

Observed:

```text
Current nginx behavior: local-first + NAS fallback
Current archive location block: try_files $uri @archive_nas
NAS origin image check: 200 OK
NAS origin MP4 Range check: 206 Partial Content
NAS origin missing-file check: 404 Not Found
/srv/majeur/virtuelles/archive/src: ordinary directory, 218 files
/mnt/debian3/virtuelles/archive/src: ordinary directory, 58393 files
```

## Root Permission Status

Codex could not install the nginx change directly because root sudo is not
available in this session:

```text
sudo -n /usr/sbin/nginx -t: sudo: a password is required
sudo /usr/sbin/nginx -t: sudo requires a terminal/password
```

Therefore NAS-S01 is prepared but not installed.

## Manual Install Command

Run on the VPS:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/install-nas-s01-cutover.sh
```

Then run:

```bash
bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/verify-nas-s01-cutover.sh
```

## Manual Rollback Command

If verification fails, run:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/rollback-nas-s01-cutover.sh
```

The install script prints the exact backup path. The rollback script uses the
latest NAS-S01 backup automatically if no backup path is provided.

## Not Performed By Codex

```text
nginx production install
nginx reload
Linode volume removal
VPS source deletion
NAS deletion
PHP/archive.php change
production config write
secret creation
Docker/DB change
3D-T02 implementation
external dual-write activation
```

## Next State

After manual install and verification PASS, record NAS-S01 as installed and
review whether `NAS-C01 Linode Volume Dependency Removal START` should be
authorized.
