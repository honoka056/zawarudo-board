# Phase 3C-1A Writer Path / New Archive Output Sync Strategy

**Project:** Zawarudo Board archive storage migration  
**Phase:** Phase 3C-1A — Writer Path / New Archive Output Sync Strategy  
**Date:** 2026-07-02  
**Status:** DESIGN GATE GO — ARTIFACTS PREPARED — NOT EXECUTED  
**Scope:** Documentation, runbook, and evidence templates only

This document does not authorize rsync execution, cron/timer creation, production changes, PHP changes, nginx changes, Docker changes, Cloudflare changes, NAS configuration changes, rollback, cleanup, Phase 3C-2, Batch03, or Freeze entry.

## Freeze Entry Blocker

Phase 3C-1 Freeze Entry Review found that the accepted execution evidence no longer described the current production filesystem state.

Accepted evidence expected:

```text
/srv/majeur/virtuelles/archive/src
    empty local directory after the archive/src symlink was disabled
```

Observed after accepted execution:

```text
/srv/majeur/virtuelles/archive/src
    non-empty local directory
    67 regular files
    about 77 MiB
    owner/group nobody:nogroup
    mtime clustered at 2026-07-01 23:49:51-23:49:52 UTC
```

Representative file:

```text
1724326897531.png
public URL: 200
X-Archive-Origin: absent
NAS source: missing
serving path: local hit, not NAS fallback
```

Blocker classification:

```text
Production writer / archive generation still writes new archive output to:
/srv/majeur/virtuelles/archive/src
```

This is not a NAS fallback failure for existing mirrored files. It is a writer-path and new-output synchronization gap.

## Why Freeze Precondition Was Incomplete

Phase 3C-1 validated existing archive media serving when the original VPS local archive/src symlink is unavailable. It did not define what happens when production generates new archive output during the test topology.

The missing preconditions were:

- Whether PHP archive generation may run during Freeze.
- Where new archive media is written while the original symlink is disabled.
- How new local archive media reaches the NAS archive-origin source.
- Whether local new-output files are allowed to exist during Freeze.
- How rollback remains available when `/srv/majeur/virtuelles/archive/src` is non-empty.
- How the Production Configuration Fingerprint represents new archive output and sync rule state.

## Impact on Phase 3C-1

New archive output affects Phase 3C-1 in four ways:

- Serving evidence: new files can be served as local hits and therefore do not prove NAS fallback.
- NAS completeness: NAS may be missing newly generated archive files.
- Rollback boundary: `P3C1-ROLLBACK-v2` must HOLD on a non-empty `archive/src` local directory.
- Freeze validity: Freeze requires a stable and understood Production Configuration Fingerprint.

## Strategy Comparison

### A. Freeze Before Archive Generation Is Paused

Summary:

```text
Temporarily prevent archive generation during Freeze.
```

Advantages:

- Keeps the current local directory from receiving additional new archive files.
- Simple conceptual model for Freeze.

Risks:

- Operationally disruptive.
- Requires a safe way to pause archive generation without breaking normal posting, cleanup, or moderation behavior.
- May require PHP/config changes or moderator process constraints.

Decision:

```text
Not recommended as the primary Phase 3C-1A strategy.
```

### B. Modify Writer Path to NAS-Backed Path

Summary:

```text
Change archive writer behavior so new archive media lands directly on a NAS-backed path.
```

Advantages:

- Long-term architecture may be cleaner.
- Avoids local new-output divergence.

Risks:

- Requires PHP path or mount/topology changes.
- Higher blast radius.
- Requires a new implementation and rollback plan.
- Not suitable for the current minimal-risk gate.

Decision:

```text
Not recommended for Phase 3C-1A.
```

### C. Establish New Archive Output Sync Rule

Summary:

```text
Keep the current PHP writer behavior, but define an explicit local-new-output to NAS sync rule with dry-run, review, execution approval, and verification.
```

Advantages:

- Does not change PHP writer path.
- Does not change nginx or NAS origin.
- Can be reviewed before execution.
- Can be implemented with no delete and no overwrite semantics.
- Creates clear evidence for new-output completeness.

Risks:

- Requires operational discipline.
- Does not eliminate the local writer dependency by itself.
- Needs a frequency decision before long Freeze windows.

Decision:

```text
Recommended strategy.
```

### D. Redefine Freeze to Allow Local New-Output Directory

Summary:

```text
Allow `/srv/majeur/virtuelles/archive/src` to be non-empty during Freeze, with explicit evidence and rollback boundary.
```

Advantages:

- Reflects actual production writer behavior.
- May be useful as a later formal exception or revised Freeze model.

Risks:

- Does not by itself ensure NAS has the files.
- Does not prove NAS fallback for newly generated output.
- Weakens the original dependency-removal test unless paired with sync evidence.

Decision:

```text
Useful only as an addendum to Strategy C, not as the primary solution.
```

## Recommended Strategy

Recommended strategy:

```text
C. Establish New Archive Output Sync Rule
```

The sync rule must be:

- dry-run first;
- reviewed after dry-run;
- executed only after separate explicit approval;
- no delete;
- no overwrite of already existing NAS files with different content;
- evidence-producing;
- separate from Phase 3C-2 cleanup;
- not an automatic Freeze entry trigger.

## Sync Rule Summary

Rule ID:

```text
P3C1A-SYNC-v1
```

Source path:

```text
/srv/majeur/virtuelles/archive/src/
```

Destination path:

```text
linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Transport:

```text
ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4
```

Initial rsync policy:

```text
-a
--numeric-ids
--ignore-existing
--itemize-changes
--out-format='%i\t%n\t%l'
--dry-run first
no --delete
no overwrite pass in v1
```

Checksum policy:

- Do not use `--checksum` for the initial dry-run matching decision.
- Use SHA256 manifests before and after approved execution.
- HOLD if NAS contains same filename with different size or different SHA256.

Frequency:

```text
Manual gate-run only for Phase 3C-1A.
```

Cron/timer creation is not authorized by this design gate.

Log/evidence path:

```text
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/
```

## Safety Boundaries

Mandatory safety boundaries:

- Do not delete anything on NAS.
- Do not use `--delete`, `--delete-delay`, or cleanup flags.
- Do not overwrite NAS files that already exist with different content.
- Do not modify PHP writer behavior.
- Do not modify nginx.
- Do not modify Docker or NAS service configuration.
- Do not modify Cloudflare.
- Do not affect live upload paths.
- Do not run rollback under this gate.
- Do not start Phase 3C-2.
- Do not start Batch03.
- Do not enter Freeze automatically after sync evidence is prepared.

## Required Artifacts

Prepared artifact bundle:

```text
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/
```

Required files:

- `P3C1A-SYNC-v1_RUNBOOK.md`
- `local-new-archive-files-source-manifest.template.tsv`
- `nas-pre-sync-missing-report.template.tsv`
- `dry-run-evidence.template.md`
- `post-sync-verification-evidence.template.md`
- `fingerprint-addendum.template.md`
- `rollback-boundary-addendum.template.md`

## Freeze Re-Entry Criteria

Phase 3C-1 may re-enter Freeze / Observation Window only after a separate execution gate records all of the following:

1. `P3C1A-SYNC-v1` dry-run evidence reviewed.
2. Sync execution explicitly approved separately from this design gate.
3. Sync execution completed without delete and without overwrite.
4. All known new archive media files are present on NAS.
5. Source and NAS SHA256 manifests match for synced files.
6. Public URL samples for newly synced files can be served from NAS fallback with `X-Archive-Origin: nas`.
7. VPS and NAS logs confirm sampled requests without relevant archive-origin errors.
8. Rollback boundary is redefined for non-empty local `archive/src`.
9. Production Configuration Fingerprint is updated or a new fingerprint is created.
10. Operator explicitly approves Freeze re-entry.

## Gate Status

```text
Phase 3C-1A Design Gate: GO for artifact/runbook preparation
P3C1A-SYNC-v1 Execution Gate: NOT_STARTED
Phase 3C-1 Freeze Re-entry: NO-GO / HOLD
Phase 3C-2: NOT_STARTED
Batch03: NOT_STARTED
Cleanup: NOT_STARTED
```
