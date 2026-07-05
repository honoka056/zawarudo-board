# Phase 3A Single File Cutover Test — VPS Script Runbook

## Scope

This runbook temporarily hides one canonical archive media file on the VPS by renaming it, so production nginx must fallback to NAS archive-origin for that exact URL.

Canonical test asset:

```text
1723784211493.jpg
```

## Execution Host

- Host: VPS (Production)
- User: run manually with sudo
- Command: `sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-single-file-cutover-vps.sh cutover`
- Needs sudo: yes
- Recommended before running: `sudo -v`
- Modifies production: yes, renames one archive media file
- Deletes files: no
- Batch moves files: no
- Runs rsync: no
- Modifies nginx/PHP/Cloudflare/NAS: no
- Reloads nginx: no
- Rollback: yes

## What Cutover Does

Renames:

```text
/srv/majeur/virtuelles/archive/src/1723784211493.jpg
```

to:

```text
/srv/majeur/virtuelles/archive/src/1723784211493.jpg.phase3a.bak
```

The script refuses to continue if the backup already exists.

## Rollback

Do not rollback until Functional Verification is complete and the operator explicitly chooses to restore.

Manual rollback command:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-single-file-cutover-vps.sh rollback
```

Rollback renames the `.phase3a.bak` file back to the original filename.

## Manual Execution

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-single-file-cutover-vps.sh cutover
```

After cutover, report the script output back. Functional Verification will then test HTTP 200, `X-Archive-Origin: nas`, content headers, and VPS/NAS logs.
