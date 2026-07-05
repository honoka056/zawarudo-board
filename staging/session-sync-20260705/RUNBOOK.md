# GOV-S01 Session Close Synchronization Runbook

Status: GENERATED - AWAITING REVIEWER GATE BEFORE PRODUCTION ADOPTION
Date: 2026-07-05
Patch: GOV-S01
Scope: governance handoff synchronization only

## Purpose

GOV-S01 provides a session-close workflow for copying the Zawarudo Board
handoff and staging material to the NAS as a second handoff center.

Sources:

```text
projects/zawarudo-board/.ai/
projects/zawarudo-board/staging/
```

Destination:

```text
linne056@100.64.141.13:/home/linne056/codex-test/projects/zawarudo-board/
```

The sync is additive/update-only. It does not use `--delete`, so extra files
already present on the NAS are preserved.

## Files

```text
staging/session-sync-20260705/sync-handoff-to-nas.sh
staging/session-sync-20260705/verify-sync-to-nas.sh
staging/session-sync-20260705/rollback-sync-to-nas.sh
staging/session-sync-20260705/RUNBOOK.md
```

## Execution

From the repository root:

```bash
bash projects/zawarudo-board/staging/session-sync-20260705/sync-handoff-to-nas.sh
```

The script:

```text
creates missing NAS destination directories
creates a remote pre-sync backup for rollback
rsyncs .ai/
rsyncs staging/
preserves permissions and timestamps
does not use --delete
prints rsync stats and the rollback backup path
exits non-zero on failure
```

Configurable environment variables:

```text
REMOTE       default: linne056@100.64.141.13
REMOTE_BASE  default: /home/linne056/codex-test/projects/zawarudo-board
SSH_KEY      default: ~/.ssh/konomi_sftp
SSH_OPTS     default: -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=10
BACKUP_BASE  default: /home/linne056/codex-test/.session-sync-backups/GOV-S01-<UTC stamp>
```

## Verification

Run:

```bash
bash projects/zawarudo-board/staging/session-sync-20260705/verify-sync-to-nas.sh
```

The verification script checks:

```text
destination exists
.ai destination exists
staging destination exists
important handoff files exist remotely
selected local and remote SHA256 values match
```

Expected success ending:

```text
GOV-S01 sync verification PASS
```

Expected failure ending:

```text
GOV-S01 sync verification FAIL (<n> failure(s))
```

## Rollback

Rollback is only available for syncs that completed the pre-sync backup step.
Use the backup path printed by `sync-handoff-to-nas.sh`:

```bash
bash projects/zawarudo-board/staging/session-sync-20260705/rollback-sync-to-nas.sh \
  /home/linne056/codex-test/.session-sync-backups/GOV-S01-YYYYMMDDTHHMMSSZ
```

Rollback restores the NAS `.ai` and `staging` trees from that backup. The
post-sync trees are preserved as:

```text
.ai.rollback-old
staging.rollback-old
```

Rollback is for governance files only. It must not be used for production PHP,
nginx, Docker, archive media, NAS configuration, or system configuration.

## Expected Sync Output

Typical successful sync output includes:

```text
GOV-S01 handoff sync start
source=/home/linne056/codex-test/projects/zawarudo-board
destination=linne056@100.64.141.13:/home/linne056/codex-test/projects/zawarudo-board
backup=linne056@100.64.141.13:/home/linne056/codex-test/.session-sync-backups/GOV-S01-...
delete_policy=disabled
creating remote pre-sync backup for rollback
sync .../.ai -> ...
Number of files: ...
sync .../staging -> ...
Number of files: ...
GOV-S01 handoff sync complete
rollback_backup=...
NOTE: no --delete was used; extra destination files were preserved.
```

## Boundaries

Allowed:

```text
staging only
governance only
```

Forbidden:

```text
production PHP
nginx
docker
archive media
NAS configuration
system configuration
```

## Current Active Patch

```text
GOV-S01
```

Reviewer gate is required before production adoption.
