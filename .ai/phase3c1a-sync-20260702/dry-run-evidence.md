# Phase 3C-1A Dry-Run Evidence

**Rule ID:** P3C1A-SYNC-v1  
**Dry-run ID:** P3C1A-DRYRUN-20260702-001  
**Status:** DRY-RUN COLLECTED — REAL SYNC NOT AUTHORIZED  
**Collector:** Codex  
**Collection timestamp UTC:** 2026-07-02 01:37:46 UTC  

## Scope

Approved scope:

```text
P3C1A Dry Run Evidence Collection only.
```

This evidence collection did not execute real rsync, did not create cron or systemd timers, did not modify production/PHP/nginx/Docker/Cloudflare/NAS configuration, did not delete, did not overwrite, did not rollback, did not cleanup, did not enter Freeze, did not enter Phase 3C-2, and did not start Batch03.

## Freeze Entry Blocker

```text
production writer / archive generation still writes new archive output to /srv/majeur/virtuelles/archive/src local directory.
```

## Paths

```text
Source path: /srv/majeur/virtuelles/archive/src/
Destination path: linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
Evidence directory: projects/zawarudo-board/.ai/phase3c1a-sync-20260702/
```

## Evidence Files

```text
local source manifest:
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/local-new-archive-files-source-manifest.tsv

NAS pre-sync missing/mismatch report:
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/nas-pre-sync-missing-report.tsv

original runbook dry-run raw output:
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/rsync-dry-run-output.raw.txt

original runbook dry-run exit code:
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/rsync-dry-run-exit-code.txt

refined dry-run raw output:
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/rsync-dry-run-omit-dir-times-output.raw.txt

refined dry-run exit code:
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/rsync-dry-run-omit-dir-times-exit-code.txt
```

## Source Manifest Summary

```text
source_manifest_file_count: 67
source_manifest_total_bytes: 80168019
source_owner_group: nobody:nogroup
source_mtime_window_utc: 2026-07-01 23:49:51Z to 2026-07-01 23:49:52Z
```

## NAS Pre-Sync Missing / Mismatch Summary

```text
nas_missing_count: 67
nas_match_count: 0
nas_mismatch_count: 0
nas_type_conflict_count: 0
copy_candidate_count: 67
hold_conflict_count: 0
```

Interpretation:

```text
All 67 source files are absent from the NAS destination path.
No same-name NAS file with different size or SHA256 was found.
No NAS type conflict was found.
```

## Original Runbook Dry-Run Command

This command was run with `--dry-run`; it did not write to NAS.

```bash
rsync -a \
  --numeric-ids \
  --ignore-existing \
  --itemize-changes \
  --out-format="%i\t%n\t%l" \
  --dry-run \
  -e "ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  /srv/majeur/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Original runbook dry-run result:

```text
rsync_exit_code: 0
dry_run_output_lines: 68
file_transfer_candidates: 67
directory_metadata_items: 1
delete_items: 0
src_src_nested_items: 0
```

Observation:

```text
The original runbook command listed 67 new-file candidates plus one destination directory metadata item:

.d..t......	./	4096

This is not a file overwrite and no real write occurred, but it fails the preferred no parent-directory metadata surprise property for the Real Sync Gate.
```

## Refined Dry-Run Command

This command was run with `--dry-run`; it did not write to NAS.

The only sync-rule refinement is `--omit-dir-times`, added to avoid changing destination directory mtime during any future separately approved real sync.

```bash
rsync -a \
  --omit-dir-times \
  --numeric-ids \
  --ignore-existing \
  --itemize-changes \
  --out-format="%i\t%n\t%l" \
  --dry-run \
  -e "ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  /srv/majeur/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Refined dry-run result:

```text
rsync_exit_code: 0
dry_run_output_lines: 67
file_transfer_candidates: 67
directory_metadata_items: 0
delete_items: 0
src_src_nested_items: 0
unexpected_path_items: 0
```

Expected safety properties:

```text
--dry-run used: YES
--ignore-existing used: YES
--delete absent: YES
no overwrite behavior: YES
no src/src nesting: YES
scope limited to archive/src files: YES
destination directory mtime item suppressed: YES, with --omit-dir-times
```

## Itemized Output Summary

The refined dry-run raw output contains 67 lines, all in this form:

```text
<f+++++++++	<filename>	<size_bytes>
```

First five refined dry-run lines:

```text
<f+++++++++	1724152457396.jpg	156327
<f+++++++++	1724152777603.jpg	190736
<f+++++++++	1724153255106.jpg	206413
<f+++++++++	1724153320427.jpg	179452
<f+++++++++	1724153361855.png	1572740
```

Last five refined dry-run lines:

```text
<f+++++++++	1724499819837.png	3344550
<f+++++++++	1724500066083.png	1451585
<f+++++++++	1724500484937.png	2171257
<f+++++++++	1724500502313.png	4258150
<f+++++++++	1724500510206.png	2906897
```

Full itemized output is preserved in:

```text
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/rsync-dry-run-omit-dir-times-output.raw.txt
```

## Collector Assessment

```text
Dry-run evidence collection result: GO_FOR_REAL_SYNC_GATE_REVIEW_WITH_COMMAND_REFINEMENT
Reason:
- Source manifest contains 67 local new archive files.
- NAS pre-sync report shows all 67 are missing on NAS.
- NAS pre-sync report shows zero same-name SHA256/size mismatches.
- NAS pre-sync report shows zero type conflicts.
- Refined dry-run lists exactly 67 new-file transfer candidates.
- Refined dry-run lists no delete behavior.
- Refined dry-run lists no overwrite behavior.
- Refined dry-run lists no src/src nesting.
- Refined dry-run avoids destination directory mtime item with --omit-dir-times.

Real sync authorized by this document: NO
Freeze re-entry authorized by this document: NO
Phase 3C-2 authorized by this document: NO
Batch03 authorized by this document: NO
```

## Required Real Sync Gate Review Point

Before any real sync execution is approved, the Real Sync Gate should review and explicitly approve the refined command shape:

```text
rsync -a --omit-dir-times --numeric-ids --ignore-existing --itemize-changes --out-format=... <source> <destination>
```

Do not execute the original runbook command without reviewing the directory mtime item.

## Real Sync Gate Review Addendum

**Review timestamp UTC:** 2026-07-02 01:44:50 UTC  
**Reviewer decision:** GO  
**Meaning:** GO to Real Sync Execution Approval  
**Real sync execution approved by this review:** NO  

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
source path /srv/.../src/ trailing slash: PASS
destination path avoids src/src nesting: PASS
SSH user/host/key: PASS
dry-run and real command shape aligned: PASS
expected transfer count 67 files: PASS
NAS mismatch count 0: PASS
NAS type conflict count 0: PASS
```

Gate state after review:

```text
Phase 3C-1A Design/Artifact Gate: PASS
P3C1A Dry Run Evidence: PASS
Real Sync Gate Review: PASS
Real Sync Execution Approval: READY, NOT YET APPROVED
Real Sync Execution: NOT_STARTED
Freeze Re-entry: HOLD
```

Execution-time checklist required before real sync approval:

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

If any checklist item fails, hold execution and restart manifest collection, NAS pre-sync report, dry-run, and Real Sync Gate Review.
