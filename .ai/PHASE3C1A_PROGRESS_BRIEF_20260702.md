# Phase 3C-1A Progress Brief — Writer Path / New Archive Output Sync

**Date:** 2026-07-02  
**Audience:** Executive / sponsor / next-session operator  
**Current Phase:** Phase 3C-1A  
**Current Gate:** Real Sync Execution Approval  
**Current Status:** READY_FOR_EXECUTION_APPROVAL  

## Executive Summary

Phase 3C-1 had previously passed the Volume Dependency Test and was expected to proceed into a Freeze / Observation Window. Freeze Entry Review found a new blocker: the local archive directory `/srv/majeur/virtuelles/archive/src` was no longer empty. It contained 67 files totaling `80168019` bytes, all created in a narrow timestamp window around `2026-07-01 23:49:51Z` to `23:49:52Z`.

The blocker was not a NAS fallback serving failure. Investigation showed that the archive writer / archive generation path still produces new archive media into the VPS local archive path. Since those new outputs were not present on NAS, public requests for them were served locally and did not carry `X-Archive-Origin: nas`.

Phase 3C-1A was created to handle this new-output class safely. The selected strategy is not to modify the PHP writer path during this gate and not to start cleanup. Instead, the project now has a reviewed `P3C1A-SYNC-v1` new archive output sync rule. Dry-run evidence passed. Real Sync Gate Review passed. The project is ready for Real Sync Execution Approval Review, but real sync execution is not yet approved and has not started.

## A. Problem Discovery

Freeze Entry Review expected the local archive path to remain empty after the Phase 3C-1 symlink-disable test. Instead:

```text
/srv/majeur/virtuelles/archive/src/
```

was observed as a non-empty local directory with 67 regular files. The files were approximately 77 MiB total and had tightly clustered mtimes.

A sample file, `1724326897531.png`, returned public HTTP 200 but did not include the NAS fallback marker header. The NAS source was missing. This proved the sample was a local hit, not a NAS fallback hit.

## B. Root Cause

The production archive generation process still writes new archive media into:

```text
/srv/majeur/virtuelles/archive/src/
```

This is consistent with the archive code path that copies board media into the board archive image directory during archive generation. Because the original symlink had been disabled during Phase 3C-1, the path existed as a local directory. New archive output was written into that directory.

Root cause:

```text
Freeze precondition assumed old local archive media were absent, but did not account for new archive output being generated into the local archive path after the symlink was disabled.
```

## C. Why Freeze Was Blocked

The Freeze / Observation Window was intended to observe NAS fallback behavior with the VPS local archive source unavailable. A non-empty local archive directory breaks that assumption for newly generated archive media.

The impact is specific but important:

- Old sampled archive media can still validate NAS fallback.
- New archive output may be served directly from VPS local disk.
- Public requests for those new files may not exercise NAS fallback.
- Freeze evidence would mix NAS fallback hits and local hits.
- Rollback boundary becomes more complex because local `archive/src` is no longer empty.

Therefore, Freeze Re-entry remains `HOLD`.

## D. Sync Strategy

The recommended strategy is a new archive output sync rule:

```text
P3C1A-SYNC-v1
```

The strategy intentionally does not:

- modify PHP writer path;
- modify nginx;
- modify Docker;
- modify Cloudflare;
- modify NAS configuration;
- create cron/systemd timers;
- delete NAS files;
- overwrite NAS files with different content;
- start cleanup;
- start Freeze;
- start Phase 3C-2;
- start Batch03.

The rule is designed as a gated manual sync process:

```text
Manifest
NAS missing/mismatch report
Dry-run
Dry-run review
Real Sync Gate Review
Real Sync Execution Approval
Execution
Post-sync verification
Fingerprint / rollback-boundary addenda
Freeze re-entry review
```

## E. Dry Run Results

Dry-run evidence collection passed.

Source manifest:

```text
files: 67
total bytes: 80168019
owner/group: nobody:nogroup
mtime window: 2026-07-01 23:49:51Z to 2026-07-01 23:49:52Z
```

NAS pre-sync report:

```text
missing: 67
mismatch: 0
type conflict: 0
copy candidates: 67
```

Original dry-run command exited `0`, but reported 67 file candidates plus one directory mtime item:

```text
.d..t......	./	4096
```

The command was refined by adding:

```text
--omit-dir-times
```

Refined dry-run result:

```text
exit code: 0
file candidates: 67
directory metadata items: 0
delete items: 0
src/src nesting: 0
```

## F. Real Sync Readiness

Real Sync Gate Review passed, but execution is not approved.

Current gate state:

```text
Phase 3C-1A Design/Artifact Gate: PASS
P3C1A Dry Run Evidence: PASS
Real Sync Gate Review: PASS
Real Sync Execution Approval: READY — NOT YET APPROVED
Real Sync Execution: NOT_STARTED
Freeze Re-entry: HOLD
```

Reviewed command shape:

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

Before execution can be approved, the execution-time checklist must pass:

- Source manifest SHA256 unchanged.
- NAS pre-sync report unchanged.
- Dry-run evidence unchanged.
- Source file count still `67`.
- Source total bytes still `80168019`.
- NAS mismatch still `0`.
- NAS type conflict still `0`.
- Operator confirms no new archive generation since dry-run.

## G. Current Risks

The main risk is drift between dry-run and execution. If another archive generation occurs, the source file count may increase from 67 to a different number. In that case, execution must HOLD and the manifest/report/dry-run/review chain must restart.

`--ignore-existing` is conservative because it avoids overwriting existing NAS files, but it depends on the pre-sync mismatch report staying clean. A same-name different-content NAS file must remain a hard blocker.

The local archive output directory remains non-empty. That means the original Freeze plan is still blocked until the new output is synced and verified, and until rollback/fingerprint addenda are updated.

## H. Recommended Next Session

Next required action:

```text
Real Sync Execution Approval Review
```

The next session should not start with real sync directly. It should first revalidate the execution-time checklist. If and only if the checklist passes and the operator explicitly approves execution, the reviewed command may be run.

After a later approved execution, the required follow-up is:

```text
post-sync verification evidence
fingerprint addendum
rollback-boundary addendum
Freeze re-entry review
```

Not authorized by this brief:

```text
real rsync
Freeze
Phase 3C-2
Batch03
cleanup
rollback
cron/systemd timer
production/PHP/nginx/Docker/Cloudflare/NAS configuration changes
```
