# NAS-M01 Archive Media Backfill To NAS

Status: COMPLETE
Date: 2026-07-04
Patch: NAS-M01
Scope: backfill current local archive media files from VPS root filesystem to
the existing NAS archive mirror destination.

## Authorization

Reviewer authorized:

```text
START NAS-M01 Archive Media Backfill To NAS
```

This authorization was interpreted as permission to perform a conservative
NAS backfill only. It did not authorize production code changes, nginx changes,
public URL changes, Linode volume removal, symlink changes, or deletion of
source data.

## Paths

Source:

```text
/srv/majeur/virtuelles/archive/src/
```

Destination:

```text
linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Related historical source still present on the Linode volume:

```text
/mnt/debian3/virtuelles/archive/src/
```

## Pre-Sync Audit

Observed:

```text
Active target: Bazukachan
Production code/config change authorization: not granted
/srv/majeur/virtuelles/archive/src: ordinary directory, not symlink
/srv/majeur/virtuelles/archive/src file count: 218
/srv/majeur/virtuelles/archive/src apparent du: 120M
/mnt/debian3/virtuelles/archive/src apparent du: 40G
NAS destination pre-sync file count: 58593
NAS destination pre-sync apparent du: 40G
NAS destination filesystem free space: 106G
```

The source directory on the VPS root filesystem remained in place before,
during, and after the sync.

## Safety Rules Used

The real sync used these safety properties:

```text
--ignore-existing: yes
--delete: absent
--omit-dir-times: yes
source trailing slash: yes
destination trailing slash: yes
overwrite existing NAS files: no
delete NAS files: no
delete VPS source files: no
```

## Dry-Run Evidence

Command shape:

```bash
rsync -a \
  --omit-dir-times \
  --numeric-ids \
  --ignore-existing \
  --itemize-changes \
  --out-format='%i\t%n\t%l' \
  --dry-run \
  -e 'ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4' \
  /srv/majeur/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Result:

```text
exit code: 0
transfer candidates: 218
itemized lines: all <f+++++++++
delete items: 0
overwrite/update items: 0
directory metadata items: 0
src/src nested items: 0
```

## Real Sync Evidence

Command shape:

```bash
rsync -a \
  --omit-dir-times \
  --numeric-ids \
  --ignore-existing \
  --itemize-changes \
  --out-format='%i\t%n\t%l' \
  --stats \
  -e 'ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4' \
  /srv/majeur/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Result:

```text
exit code: 0
number of files: 219 (reg: 218, dir: 1)
number of created files: 218 (reg: 218)
number of deleted files: 0
number of regular files transferred: 218
total file size: 124,526,215 bytes
total transferred file size: 124,526,215 bytes
literal data: 124,526,215 bytes
total bytes sent: 124,571,382
total bytes received: 4,158
```

## Post-Sync Verification

Post-sync dry-run:

```text
exit code: 0
output: empty
remaining transfer candidates: 0
```

NAS destination after sync:

```text
file count: 58811
apparent du: 41G
filesystem free space: 106G
```

Source after sync:

```text
/srv/majeur/virtuelles/archive/src file count: 218
/srv/majeur/virtuelles/archive/src apparent du: 120M
```

Checksum verification for all 218 source files:

```text
local_hash_lines: 218
remote_hash_lines: 218
sha256_diff_exit: 0
```

## Not Performed

```text
VPS source deletion
NAS deletion
NAS overwrite
Linode volume removal
symlink change
nginx change
PHP/archive.php change
production config write
secret creation
Docker/DB/public URL change
3D-T02 implementation
external dual-write activation
```

## Result

```text
NAS-M01 backfill: COMPLETE
Data-loss protection: source retained, NAS additions checksum-verified
Current Active Patch: None
```

## Next Required Gate

To actually remove Linode volume cost, a later gate must authorize serving
cutover or volume dependency removal. NAS-M01 only backfilled the currently
local archive media files and did not change public serving behavior.
