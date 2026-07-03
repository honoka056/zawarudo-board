# P3C1A-SYNC-v1 Runbook

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1A  
**Rule ID:** P3C1A-SYNC-v1  
**Status:** REVIEWED FOR REAL SYNC GATE — EXECUTION NOT APPROVED  
**Created:** 2026-07-02
**Reviewer update:** 2026-07-02 — refined command reviewed `GO to Real Sync Execution Approval`

This runbook is documentation only. It must not be executed without a separate explicit Real Sync Execution Approval.

## Purpose

Synchronize new archive media that production archive generation wrote to the local directory:

```text
/srv/majeur/virtuelles/archive/src/
```

to the NAS archive-origin source:

```text
linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

This rule addresses the Freeze Entry blocker:

```text
production writer / archive generation still writes new archive output to /srv/majeur/virtuelles/archive/src local directory.
```

## Non-Goals

This runbook does not authorize:

- production modification outside the approved sync operation;
- PHP writer path changes;
- nginx changes;
- Docker changes;
- Cloudflare changes;
- NAS service configuration changes;
- cron/timer creation;
- rollback;
- cleanup;
- Phase 3C-2;
- Batch03;
- Freeze entry.

## Preconditions

Before any sync execution is approved:

1. Source manifest is collected.
2. NAS pre-sync missing report is collected.
3. Dry-run is performed.
4. Dry-run output is reviewed.
5. Operator explicitly approves real execution in a separate instruction.

If any existing NAS file has the same filename but a different size or SHA256:

```text
HOLD
```

Do not overwrite or merge.

## Paths

Source:

```text
/srv/majeur/virtuelles/archive/src/
```

Destination:

```text
linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Evidence directory:

```text
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/
```

## SSH Transport

Use the existing non-interactive key:

```text
ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4
```

## Dry-Run Command Template

Do not run this command unless explicitly approved for dry-run collection.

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

Dry-run acceptance expectations:

- Only new-file transfers are listed for approved missing files.
- No deletes are listed.
- No destination overwrite risk is present.
- No parent directory surprise is present.
- No `src/src` nesting is present.
- Destination directory mtime is not listed or changed.

## Real Sync Command Template

Do not run this command unless a separate execution gate explicitly approves it.

```bash
rsync -a \
  --omit-dir-times \
  --numeric-ids \
  --ignore-existing \
  --itemize-changes \
  --out-format='%i\t%n\t%l' \
  -e 'ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4' \
  /srv/majeur/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

## Real Sync Gate Review Result

Reviewer decision:

```text
Real Sync Gate Review: GO
Meaning: GO to Real Sync Execution Approval
Real Sync Execution Approval: NOT YET APPROVED
```

Reviewed items:

```text
Command complete: PASS
--omit-dir-times: PASS
--numeric-ids: PASS
--ignore-existing: PASS
--itemize-changes: PASS
--out-format: PASS
no --delete: PASS
no overwrite-oriented flags: PASS
source path trailing slash: PASS
destination path avoids src/src nesting: PASS
SSH user/host/key: PASS
dry-run and real command shape aligned: PASS
expected transfer count 67 files: PASS
NAS mismatch count 0: PASS
NAS type conflict count 0: PASS
```

This review does not authorize execution.

## Execution-Time Checklist

Before any separately approved real sync execution, verify:

```text
[ ] Source manifest SHA256 unchanged.
[ ] NAS pre-sync report unchanged.
[ ] Dry-run evidence unchanged.
[ ] Source file count still = 67.
[ ] Source total bytes still = 80168019.
[ ] NAS mismatch still = 0.
[ ] NAS type conflict still = 0.
[ ] Operator confirms no new archive generation since dry-run.
```

If source file count, source total bytes, NAS mismatch/type conflict status, or archive-generation state changed since dry-run:

```text
HOLD
```

Restart manifest collection, NAS pre-sync report, dry-run, and Real Sync Gate Review.

## Forbidden Flags

Do not use:

```text
--delete
--delete-delay
--delete-before
--delete-after
--remove-source-files
--inplace
--append
--append-verify
```

Do not add a cron or systemd timer in Phase 3C-1A.

## Evidence Steps

1. Fill `local-new-archive-files-source-manifest.template.tsv`.
2. Fill `nas-pre-sync-missing-report.template.tsv`.
3. Fill `dry-run-evidence.template.md`.
4. After separate approval and execution only, fill `post-sync-verification-evidence.template.md`.
5. Fill `fingerprint-addendum.template.md`.
6. Fill `rollback-boundary-addendum.template.md`.

## Failure Handling

HOLD if:

- SSH fails.
- NAS path is not reachable.
- NAS existing file differs by size or SHA256.
- Dry-run lists delete behavior.
- Dry-run indicates unexpected destination path.
- Real sync transfers fewer or more files than reviewed.
- Post-sync SHA256 differs.
- Public URL sample does not return expected content from NAS fallback.
- Logs show relevant archive-origin errors.

Do not retry with broader flags without a new review.

## Completion Boundary

Successful completion of this runbook does not start Freeze.

Freeze re-entry requires a separate review confirming:

- sync evidence accepted;
- rollback boundary redefined;
- fingerprint updated;
- operator explicitly approves Freeze re-entry.
