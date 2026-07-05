# Phase 3D-G1 Readiness Audit

Status: COMPLETE - AWAITING REVIEWER VERDICT
Date: 2026-07-03
Gate: 3D-G1 Readiness Audit
Scope: read-only production rollout readiness audit

## 1. Authorization

Reviewer approved:

```text
APPROVED 3D-G1 Readiness Audit
```

This audit did not authorize or perform production activation.

## 2. Boundary

Performed:

```text
read-only production hash verification
read-only config shape audit with secrets redacted
read-only archive path and permission audit
read-only .stage/.evidence retention inventory
read-only external backend readiness audit
```

Not performed:

```text
config write
archive.php change
NAS write
SSH/SFTP production write
external backend activation
nginx/Docker/DB/public URL change
C3/object storage work
rollout execution
```

## 3. Production Code Baseline

```text
/srv/majeur/inc/archive.php
sha256: 5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
php -l: PASS
owner/group/mode: nobody:nogroup 775
```

No production code drift was found during this audit.

## 4. Config Shape

Relevant global archive config defaults:

```text
config.dir.img = src/
config.dir.thumb = thumb/
config.dir.res = res/
config.dir.archive = archive/
config.archive.threads = true
config.archive.lifetime = false
```

Externalization config keys:

```text
archive.storage_backend: absent in checked production config files
archive.external_dual_write_enabled: absent in checked production config files
archive.external_backend: absent in checked production config files
```

Checked files:

```text
/srv/majeur/inc/config.php
/srv/majeur/inc/instance-config.php
/srv/majeur/virtuelles/config.php
```

Secret handling note:

```text
Existing production config contains sensitive fields unrelated to Phase 3D.
Secret values were not copied into this report.
Phase 3D external backend credentials must not be added to docs, git,
manifest, evidence, or any reviewed report.
```

## 5. Archive Path Inventory

Board archive directories present:

```text
/srv/majeur/aidrawing/archive
/srv/majeur/b/archive
/srv/majeur/demande/archive
/srv/majeur/guro/archive
/srv/majeur/hgame/archive
/srv/majeur/live/archive
/srv/majeur/new/archive
/srv/majeur/random/archive
/srv/majeur/virtuelles/archive
```

For each listed board archive directory:

```text
res exists
src exists
thumb exists
.stage missing
.evidence missing
```

The missing `.stage` and `.evidence` directories are not evidence of current
failure. They are created by archive attempts when needed. For rollout
planning, this means the first production attempt on each board may create
these directories and must be observed as part of pilot evidence.

## 6. Archive File Counts

Read-only file count snapshot:

```text
/srv/majeur/aidrawing/archive: 0 res, 0 src, 0 thumb
/srv/majeur/b/archive: 0 res, 0 src, 0 thumb
/srv/majeur/demande/archive: 3984 res, 55 src, 55 thumb
/srv/majeur/guro/archive: 0 res, 0 src, 0 thumb
/srv/majeur/hgame/archive: 0 res, 0 src, 0 thumb
/srv/majeur/live/archive: 0 res, 0 src, 0 thumb
/srv/majeur/new/archive: 0 res, 0 src, 0 thumb
/srv/majeur/random/archive: 8 res, 0 src, 14 thumb
/srv/majeur/virtuelles/archive: 3690 res, 218 src, 166043 thumb
```

## 7. Permissions

Observed representative production paths:

```text
/srv/majeur: nobody:nogroup 755
/srv/majeur/inc: nobody:nogroup 755
/srv/majeur/inc/archive.php: nobody:nogroup 775
/srv/majeur/virtuelles: nobody:nogroup 755
/srv/majeur/virtuelles/archive: nobody:nogroup 755
/srv/majeur/virtuelles/archive/res: nobody:nogroup 755
/srv/majeur/virtuelles/archive/src: nobody:nogroup 755
/srv/majeur/virtuelles/archive/thumb: nobody:nogroup 755
```

The archive directories are owned by `nobody:nogroup`, matching the existing
production archive writer ownership model.

## 8. External Backend Readiness

Readiness result:

```text
NOT READY for production external PASS.
READY for 3D-G2 Production Transport Patch Plan.
```

Reason:

```text
C2-RI-04 implemented a disabled SSH/SFTP harness only.
ArchivePublisher does not select an active SSH/SFTP backend.
No production external backend config is present.
No secret path policy has been approved for external credentials.
```

Operational implication:

```text
Enabling archive.external_dual_write_enabled=true with only the current code
would not produce a real external PASS. Local archive publish can still
succeed, and the manifest should record external failure because the harness
is fail-closed.
```

## 9. Blockers Before Production External Activation

B-3D-G1-1:

```text
Production-capable SSH/SFTP transport is not implemented/activated.
```

B-3D-G1-2:

```text
External backend configuration is absent.
```

B-3D-G1-3:

```text
Secret storage path and operator ownership are not approved.
```

B-3D-G1-4:

```text
No production pilot target has been selected.
```

B-3D-G1-5:

```text
.stage/.evidence creation on first production pilot must be explicitly
observed because no retained production attempt directories currently exist.
```

## 10. Readiness Verdict

```text
3D-G1 Readiness Audit: COMPLETE
Production external activation: NOT READY
Next recommended gate: 3D-G2 Production Transport Patch Plan
Current Active Patch: None
```

Reviewer decision required:

```text
Review PHASE3D_G1_READINESS_AUDIT_20260703.md.
Verdict: PASS / ADJUST / REJECT.
If PASS, authorize 3D-G2 Production Transport Patch Plan separately.
```

