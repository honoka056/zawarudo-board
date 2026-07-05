# Decisions

## 2026-07-04

### NAS-S01 Archive Serving Cutover Prepared

Decision:

```text
Patch: NAS-S01 Archive Serving Cutover
Status: PREPARED - AWAITING MANUAL ROOT INSTALL
Current Active Patch: NAS-S01 manual install pending
Production Install: NOT PERFORMED BY CODEX
Linode Volume Removal: NOT GRANTED
```

Authorization:

```text
START NAS-S01 Archive Serving Cutover
```

Prepared change:

```text
/etc/nginx/sites-available/majeur.zawarudo.org

Change /virtuelles/archive/src/ from local-first + NAS fallback:
  try_files $uri @archive_nas;

to forced NAS origin through the existing named location:
  try_files /__nas_s01_force_archive_nas_origin_20260704__ @archive_nas;
```

Reason:

```text
This removes archive/src serving dependency on the VPS local filesystem while
preserving the existing @archive_nas proxy behavior, Range forwarding,
timeouts, and X-Archive-Origin marker.
```

Manual install:

```text
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/install-nas-s01-cutover.sh
bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/verify-nas-s01-cutover.sh
```

Rollback:

```text
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/rollback-nas-s01-cutover.sh
```

Blocker:

```text
Codex could not perform root install because sudo requires an interactive
password/TTY in this session.
```

Not performed:

```text
nginx production install
nginx reload
Linode volume removal
VPS source deletion
NAS deletion
PHP/archive.php change
production config write
Docker/DB change
```

### NAS-M01 Archive Media Backfill To NAS Complete

Decision:

```text
Patch: NAS-M01 Archive Media Backfill To NAS
Status: COMPLETE
Current Active Patch: None
Production Code Change: NOT PERFORMED
Production Serving Cutover: NOT GRANTED
Linode Volume Removal: NOT GRANTED
```

Authorization:

```text
START NAS-M01 Archive Media Backfill To NAS
```

Implemented action:

```text
Backfilled current local archive media files from:
  /srv/majeur/virtuelles/archive/src/
to:
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Verification:

```text
pre-sync dry-run: 218 new-file candidates, all <f+++++++++
real rsync: 218 files transferred, 124,526,215 bytes
post-sync dry-run: empty, 0 remaining candidates
NAS destination file count: 58593 -> 58811
source file count retained: 218
SHA256 verification: 218 local hashes matched 218 remote hashes
```

Safety boundary:

```text
--ignore-existing used
--delete absent
no NAS overwrite observed
no NAS delete performed
no VPS source delete performed
no nginx/PHP/config/symlink/Docker/DB/public URL change performed
```

Artifact:

```text
.ai/NAS_M01_ARCHIVE_MEDIA_BACKFILL_20260704.md
```

Next required gate:

```text
Serving cutover / Linode volume dependency removal requires separate START
authorization.
```

## 2026-07-03

### Phase 3D-T01 Secret Path And Config Contract Complete

Decision:

```text
Patch: 3D-T01 Secret Path And Config Contract
Status: IMPLEMENTED - AWAITING REVIEWER GATE
Current Active Patch: None
Production Rollout: NOT GRANTED
External Activation: NOT GRANTED
Next Patch Authorization: NOT GRANTED
```

Implemented artifacts:

```text
.ai/PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md
staging/phase3d-t01/validate_archive_external_config.php
```

Contract decisions:

```text
secret path: /etc/majeur/archive-external-backend.php
secret owner/mode: root:nogroup 0640
secret parent owner/mode: root:nogroup 0750
feature flag: archive.external_dual_write_enabled
default/rollback state: local-only, external_dual_write_enabled=false
inline credentials in config: forbidden
```

Verification:

```text
offline validator syntax/self-tests PASS
rollback sample validates local-only PASS
/srv/majeur/inc/archive.php hash unchanged
/srv/majeur/inc/archive.php php -l PASS
```

Implementation Evidence:

```text
None requiring Architecture Review or Specification reopening.
```

Stop condition:

```text
Await Reviewer Gate before authorizing 3D-T02.
```

### Phase 3D-G2 Production Transport Patch Plan PASS

Decision:

```text
Gate: 3D-G2 Production Transport Patch Plan
Reviewer Verdict: PASS
Status: APPROVED
Current Active Patch: None
Production Rollout: NOT GRANTED
Implementation: NOT GRANTED
```

Approved planning result:

```text
3D-G2 plan is approved as a planning artifact.
No 3D-T01 implementation is authorized by this verdict.
No rollout authorization is granted.
```

Next possible work:

```text
3D-T01 Secret Path And Config Contract
```

Authorization requirement:

```text
3D-T01 requires separate START authorization before any file/config/code
change.
```

### Phase 3D-G2 Production Transport Patch Plan Drafted

Decision:

```text
Gate: 3D-G2 Production Transport Patch Plan
Status: APPROVED / PASS
Artifact: .ai/PHASE3D_G2_PRODUCTION_TRANSPORT_PATCH_PLAN_20260703.md
Current Active Patch: None
Production Rollout Authorization: NOT GRANTED
Implementation Authorization: NOT GRANTED
```

Reviewer-gate input:

```text
3D-G1 Readiness Audit: PASS
Production External Activation: NOT READY
Blockers: Confirmed
Next Authorized Work: 3D-G2 Production Transport Patch Plan
No rollout authorization granted.
```

Required reviewer decision:

```text
Option A: planning-only, no production external activation.
Option B: implement production-capable SSH/SFTP backend as a separately
          authorized deployment-engineering patch.
Option C: reject SSH/SFTP for rollout and return to architecture review.
```

Recommendation:

```text
Option B, but only as a separately authorized patch series.
```

Proposed patch series:

```text
3D-T01 Secret Path And Config Contract
3D-T02 Production SSH/SFTP Backend Implementation
3D-T03 Backend Selection For External Leg
3D-T04 Non-Production Production-Like Transport Pilot
3D-T05 Limited Production Pilot Preparation
```

Not authorized:

```text
production rollout
production external backend activation
NAS write
SSH/SFTP production write
archive.php implementation change
nginx/Docker/DB/public URL change
C3/object storage work
```

### Phase 3D-G1 Readiness Audit PASS

Decision:

```text
Gate: 3D-G1 Readiness Audit
Status: PASS
Readiness Audit: COMPLETE
Production External Activation: NOT READY
Blockers: Confirmed
Current Active Patch: None
Next Authorized Work: 3D-G2 Production Transport Patch Plan
Rollout Authorization: NOT GRANTED
```

### Phase 3D-G1 Readiness Audit Complete

Decision:

```text
Gate: 3D-G1 Readiness Audit
Status: PASS
Artifact: .ai/PHASE3D_G1_READINESS_AUDIT_20260703.md
Current Active Patch: None
Production External Activation: NOT READY
Next Recommended Gate: 3D-G2 Production Transport Patch Plan
Next Gate Authorization: GRANTED AFTER REVIEWER PASS
```

Audit result:

```text
/srv/majeur/inc/archive.php sha256 unchanged:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
php -l: PASS
archive.storage_backend: absent in checked production config files
archive.external_dual_write_enabled: absent in checked production config files
archive.external_backend: absent in checked production config files
all observed board archive directories have res/src/thumb
all observed board archive directories currently lack retained .stage/.evidence
```

Blockers before production external activation:

```text
Production-capable SSH/SFTP transport is not implemented/activated.
External backend configuration is absent.
Secret storage path and operator ownership are not approved.
No production pilot target has been selected.
.stage/.evidence creation on first production pilot must be observed.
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

Next required action:

```text
Reviewer decision on PHASE3D_G1_READINESS_AUDIT_20260703.md:
  PASS / ADJUST / REJECT

If PASS, 3D-G2 Production Transport Patch Plan still requires separate START
authorization.
```

### Phase 3D Production Rollout Planning Started

Decision:

```text
Phase: Phase 3D Production Rollout
Stage: Planning
Status: DRAFTED - AWAITING REVIEWER VERDICT
Artifact: .ai/PHASE3D_PRODUCTION_ROLLOUT_PLAN_20260703.md
Current Active Patch: None
Production Activation: NOT AUTHORIZED
```

Scope:

```text
Phase 3D is Deployment Engineering, not Reference Implementation.
This session is planning only.
The plan defines cutover planning, pilot deployment, feature flag activation,
observation window, rollback plan, and production evidence.
```

Key finding:

```text
C2-RI-04 implemented a disabled SSH/SFTP harness only.
The current production code cannot produce a true external PASS through a
production transport without a separately reviewed deployment patch/gate.
If external_dual_write_enabled is enabled with only the current harness, local
publish may still succeed but the manifest will record external failure.
```

Forbidden until a later explicit gate:

```text
production external backend activation
NAS write
SSH/SFTP production write
archive.php implementation change
nginx/Docker/DB/public URL change
C3/object storage work
rollout execution
```

Next required action:

```text
Reviewer decision on PHASE3D_PRODUCTION_ROLLOUT_PLAN_20260703.md:
  APPROVED / ADJUST / REJECT

If APPROVED, the next possible gate is 3D-G1 Readiness Audit, which still
requires separate START authorization.
```

### Phase 3C-2 Reference Implementation Closed

Decision:

```text
Phase: Phase 3C-2 Storage Backend Externalization
Stage: Reference Implementation
Decision: PASS
Status: CLOSED
Implementation Status: IMPLEMENTATION VERIFIED
Specification: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Current Active Patch: None
Next Engineering Stage: Phase 3D Production Rollout Planning
```

Reviewer verification:

```text
C2-RI-01 Backend Interface: PASS
C2-RI-02 Backend Selection: PASS
C2-RI-03 Manifest vNext: PASS
C2-RI-04 SSH/SFTP Harness: PASS
C2-RI-05 Optional Dual-write: PASS
C2-RI-06 Rehearsal: PASS
```

Closure findings:

```text
Reference Implementation completed without requiring Specification
modification.
No Implementation Evidence requiring Architecture Review was discovered.
C2-RI-06 did not modify production archive.php.
/srv/majeur/inc/archive.php hash remained:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
No unauthorized production infrastructure change.
No NAS write.
No nginx/Docker/DB/public URL change.
No C3/object storage work.
```

Next phase boundary:

```text
Reference Implementation is complete.
The remaining work is not C2 implementation.
Next work must be treated as Deployment Engineering, proposed as:
  Phase 3D Production Rollout

Expected Phase 3D concerns:
  Cutover planning
  Pilot deployment
  Feature flag activation
  Observation window
  Rollback plan
  Production evidence
```

### Phase 3C-2 C2-RI-06 Optional External Dual-Write Rehearsal Implemented

Decision:

```text
Patch: C2-RI-06 Optional External Dual-Write Rehearsal
Status: PASS
Specification: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Reviewer Gate: Rehearsal-only pipeline verification; no new architecture
Current Active Patch: None
Next Patch: None authorized
```

Reviewer-gate status:

```text
C2-RI-05 PASS was explicitly approved by user/reviewer.
C2-RI-06 START was authorized as the next patch.
C2-RI-06 rehearsal verification passed.
C2-RI-06 reviewer confirmation: PASS.
```

Findings:

```text
No production code change.
No /srv/majeur/inc/archive.php hash change.
No NAS write.
No nginx/Docker/DB/public URL change.
No new backend architecture.
No transaction persistence, resume, queue, or async retry.
Local PASS -> External PASS -> Manifest records both legs PASS.
Forced failure -> Evidence written under non-production local rehearsal tree.
Rollback rehearsal -> external_dual_write_enabled=false records local leg only.
```

Evidence:

```text
Rehearsal script:
  staging/phase3c2-ri06-rehearsal.php
Summary evidence:
  staging/phase3c2-ri06-rehearsal/evidence.json
Non-production local root:
  /tmp/phase3c2-ri06-rehearsal/local/
Non-production external root:
  /tmp/phase3c2-ri06-rehearsal/external/
Production archive.php sha256:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
```

Reason:

- C2-RI-06 is a rehearsal-only patch.
- It validates the already-implemented C2-RI-05 dual-write pipeline across
  local publish, optional external publish, manifest recording, failure
  evidence, rollback-by-disablement, and verification.
- It does not add new production behavior or new architecture.

### Phase 3C-2 C2-RI-05 Reviewer Confirmation And C2-RI-06 START

Decision:

```text
C2-RI-05: PASS
Verified:
  Declared Functional Change matches the Frozen Specification.
  Local remains the primary leg.
  Optional external leg behaves according to policy.
  Manifest correctly records both success and failure per leg.
  archiveThread() unchanged.
  No unauthorized infrastructure change.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-06 Optional External Dual-Write Rehearsal
```

Reviewer positioning for C2-RI-06:

```text
C2-RI-06 must not add functionality.
C2-RI-06 is rehearsal only.
It verifies the full pipeline:
  Local PASS
  External PASS
  Manifest
  Evidence
  Rollback
  Verification
```

### Phase 3C-2 C2-RI-05 Optional External Dual-Write Implemented

Decision:

```text
Patch: C2-RI-05 Optional External Dual-Write, Disabled By Default
Status: PASS
Specification: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Reviewer Gate: Declared Functional Change == Frozen C2 Specification
Current Active Patch: None
Next Patch: C2-RI-06 Optional External Dual-Write Rehearsal
Next Patch Authorization: GRANTED AFTER REVIEWER PASS
```

Reviewer-gate status:

```text
C2-RI-04 PASS was explicitly approved by user/reviewer.
C2-RI-05 START was authorized as the next patch.
C2-RI-05 implementation verification passed.
C2-RI-05 reviewer confirmation: PASS.
```

Findings:

```text
Optional external dual-write policy added.
Default policy remains disabled.
Local leg remains primary/authoritative/required.
External leg is optional replica.
External failure does not turn local success into archive failure.
Manifest records external failure when external fails.
Manifest records both legs PASS when external passes.
archiveThread() unchanged byte-for-byte.
No NAS write.
No nginx/Docker/DB/public URL change.
No C2-RI-06 work.
No Implementation Evidence.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri05-20260703
pre-edit sha256:  30214c591e5362eb7223c03c1c1e4843f148b886927c288bf730884be20b86e6
post-patch sha256: 5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
```

Reason:

- C2-RI-05 is the first C2 patch with declared functional behavior when
  explicitly configured.
- The default production path remains disabled/local-only.
- The required dual-write invariants were verified: local pass plus external
  fail still succeeds and records failure; local pass plus external pass
  records both legs as PASS.
- C2-RI-06 requires reviewer confirmation of C2-RI-05 and a separate START
  gate.

### Phase 3C-2 C2-RI-04 Reviewer Confirmation And C2-RI-05 START

Decision:

```text
C2-RI-04: PASS
Verified:
  SSH/SFTP backend abstraction established.
  Harness implemented.
  Fail-closed by default.
  No backend activation.
  No NAS writes.
  No dual-write.
  archiveThread() unchanged.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-05 Optional External Dual-Write, Disabled By Default
```

### Phase 3C-2 C2-RI-04 SSH/SFTP Backend Harness Implemented

Decision:

```text
Patch: C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
Status: PASS
Specification: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Current Active Patch: None
Next Patch: C2-RI-05 Optional External Dual-Write, Disabled By Default
Next Patch Authorization: GRANTED AFTER REVIEWER PASS
```

Reviewer-gate status:

```text
C2-RI-03 PASS was explicitly approved by user/reviewer.
C2-RI-04 START was authorized as the next patch.
C2-RI-04 implementation verification passed.
C2-RI-04 reviewer confirmation: PASS.
```

Findings:

```text
SshSftpBackendHarness added.
Harness is disabled by default and fails closed.
ArchivePublisher selection cannot activate the harness.
storage_backend=ssh-sftp still falls back to local.
No SSH/SFTP command execution.
No NAS write.
No dual-write.
No public URL change.
No timeout/retry engine.
No nginx/Docker/DB change.
class Archive / archiveThread() unchanged byte-for-byte.
No Implementation Evidence.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri04-20260703
pre-edit sha256:  85cdcf9cab7397ed314a2cd3d3f2e2e8ea3ae70c41de70b6d6e5bbaef7369f13
post-patch sha256: 30214c591e5362eb7223c03c1c1e4843f148b886927c288bf730884be20b86e6
```

Reason:

- C2-RI-04 implements only a disabled SSH/SFTP backend harness.
- The harness can be tested for timeout defaults, remote-description sha256
  comparison, fail-closed behavior, and secret redaction without production
  activation.
- C2-RI-05 requires reviewer confirmation of C2-RI-04 and a separate START
  gate.

### Phase 3C-2 C2-RI-03 Reviewer Confirmation And C2-RI-04 START

Decision:

```text
C2-RI-03: PASS
Verified:
  Manifest schema successfully evolved to leg model.
  Local primary leg established.
  Legacy compatibility preserved.
  archiveThread() unchanged.
  No behavior change.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
```

### Phase 3C-2 C2-RI-03 Manifest Schema vNext For Legs Implemented

Decision:

```text
Patch: C2-RI-03 Manifest Schema vNext For Legs
Status: PASS
Specification: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Current Active Patch: None
Next Patch: C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
Next Patch Authorization: GRANTED AFTER REVIEWER PASS
```

Reviewer-gate status:

```text
C2-RI-02 PASS was explicitly approved by user/reviewer.
C2-RI-03 START was authorized as the next patch.
C2-RI-03 implementation verification passed.
C2-RI-03 reviewer confirmation: PASS.
```

Findings:

```text
Manifest schema version advanced to p3c2-storage-backend-manifest-v1.
Each artifact now records a local primary leg under artifacts[].legs[0].
Existing top-level artifact fields were preserved for cleanup/evidence
compatibility.
archiveThread() unchanged byte-for-byte.
No external backend.
No SSH/SFTP backend.
No NAS write.
No dual-write.
No timeout/retry/remote sha256.
No nginx/Docker/DB/public URL change.
No C2-RI-04 work.
No Implementation Evidence.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri03-20260703
pre-edit sha256:  cd6cf600edfb9bffee05f46509fa5ec2086525e5f26c15c23c0635867e107719
post-patch sha256: 85cdcf9cab7397ed314a2cd3d3f2e2e8ea3ae70c41de70b6d6e5bbaef7369f13
```

Reason:

- C2-RI-03 implements only the frozen specification's manifest schema vNext
  patch.
- The manifest now carries leg identity for the local primary backend while
  local-only behavior remains unchanged.
- C2-RI-04 requires reviewer confirmation of C2-RI-03 and a separate START
  gate.

### Phase 3C-2 C2-RI-02 Reviewer Confirmation And C2-RI-03 START

Decision:

```text
C2-RI-02: PASS
Verified:
  Backend selection abstraction established.
  Default backend remains LocalFilesystemBackend.
  Invalid backend safely falls back to local.
  archiveThread() unchanged.
  No behavior change.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-03 Manifest Schema vNext For Legs
```

### Phase 3C-2 C2-RI-02 Local Backend Selection Wiring PASS

Decision:

```text
Patch: C2-RI-02 Local Backend Selection Wiring
Status: PASS
Specification: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Current Active Patch: None
Next Patch: C2-RI-03 Manifest Schema vNext For Legs
Next Patch Authorization: NOT GRANTED
```

Reviewer findings:

```text
Zero functional change verified.
Backend selection wiring added.
Default backend remains LocalFilesystemBackend.
Explicit local and local-filesystem values select LocalFilesystemBackend.
Unauthorized external backend values fall back to LocalFilesystemBackend.
No SSH/SFTP backend added.
No NAS write.
No dual-write.
No manifest vNext.
No timeout/retry/remote sha256.
class Archive / archiveThread() unchanged byte-for-byte.
No nginx/Docker/DB/public URL change.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri02-20260703
pre-edit sha256:  724539692f7165b2c09099d72a5d374e051d1a64fcb73dda03b534344db65cdc
post-patch sha256: cd6cf600edfb9bffee05f46509fa5ec2086525e5f26c15c23c0635867e107719
```

Reason:

- C2-RI-02 implements only the frozen specification's local backend selection
  wiring patch.
- The default path remains local and unchanged.
- Invalid or future backend names cannot activate external behavior in this
  patch.
- The one-patch discipline is preserved; C2-RI-03 requires a separate START
  gate.

### Phase 3C-2 C2-RI-01 Backend Interface + LocalFilesystemBackend PASS

Decision:

```text
Patch: C2-RI-01 Backend Interface + LocalFilesystemBackend
Status: PASS
Reviewer Confirmation: PASS approved by user/reviewer on 2026-07-03
Specification: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Current Active Patch: None
Next Patch: C2-RI-02 Local Backend Selection Wiring
Next Patch Authorization: NOT GRANTED
```

Reviewer findings:

```text
Zero functional change verified.
ArchiveStorageBackend interface added.
LocalFilesystemBackend added.
ArchivePublisher public static method surface preserved.
ArchivePublisher now delegates to LocalFilesystemBackend.
class Archive / archiveThread() unchanged byte-for-byte.
No manifest schema change.
No backend selection wiring.
No external leg.
No NAS write.
No public URL change.
No DB/nginx/Docker change.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri01-20260703
pre-edit sha256:  fdc1eb5386d6ef594148d2185204c0836618030549f7bfaef43825b4e2d7ad55
post-patch sha256: 724539692f7165b2c09099d72a5d374e051d1a64fcb73dda03b534344db65cdc
```

Reason:

- C2-RI-01 implements only the frozen specification's first patch boundary:
  backend interface extraction plus local backend preservation.
- The local backend reproduces the Phase 3C-1B publisher behavior.
- All downstream archive writer behavior remains behind the existing
  `ArchivePublisher` method names.
- The one-patch discipline is preserved; C2-RI-02 requires a separate START
  gate.

### Phase 3C-2 Specification Approved And Frozen

Decision:

```text
Phase 3C-2 Storage Backend Externalization Specification Review

Verdict: APPROVED
Status: FROZEN
Specification:
  .ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md
Specification ID:
  P3C2-STORAGE-BACKEND-SPEC-20260703-001
Next Stage:
  C2 Reference Implementation Patch Series
Implementation Authorization:
  NOT GRANTED
```

Reviewer findings:

```text
No blocking contract contradiction found.
No scope violation found.
D1-D3 are incorporated.
The first C2 round preserves local archive tree authority.
The external leg is optional in the first C2 round.
SSH/SFTP push is accepted as the first specified transport shape.
Public URLs, DB schema, nginx, Docker, NAS state, and object storage are
outside the first C2 implementation scope.
```

Reviewer resolutions before freeze:

```text
Q-C2-1 Timeout defaults accepted:
  connect 5s, per-file transfer 30s, remote sha256 15s,
  overall per-artifact 45s.
Q-C2-2 First C2 round allows zero immediate retries.
Q-C2-3 C2-RI-04 begins as a disabled SSH/SFTP backend harness against a
  non-production target; dependency choice is reviewed inside that gate.
Q-C2-4 Manifest schema vNext remains C2-RI-03, after local backend selection
  wiring and before external backend harness work.
```

C2 Reference Implementation Patch Series approved as a proposal only:

```text
C2-RI-01 Backend Interface + LocalFilesystemBackend
C2-RI-02 Local Backend Selection Wiring
C2-RI-03 Manifest Schema vNext For Legs
C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
C2-RI-05 Optional External Dual-Write, Disabled By Default
C2-RI-06 Optional External Dual-Write Rehearsal
```

Implementation remains blocked until a separate START gate is granted for the
specific patch under review.

### Phase 3C-2 Specification Draft Authorized

Decision:

```text
Phase 3C-2 Storage Backend Externalization

D1: Accept Architecture Review recommendations R1-R5:
  R1 Backend Interface + LocalFilesystemBackend first
  R2 First externalization mode is Dual-write
  R3 Transport decision is fixed at specification stage; this draft selects
     SSH/SFTP push as the first C2 transport shape
  R4 Object storage / URL changes deferred to C3 or later
  R5 C2 carries forward RI discipline

D2: First C2 round explicitly excludes:
  transaction persistence
  resume
  queue worker
  async retry engine
  C2 transaction engine
  URL routing change
  object storage cutover
  public archive URL redesign

D3: Drafting the Phase 3C-2 Storage Backend Externalization Specification is
authorized.
```

Specification draft artifact:

```text
.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md
```

Reason:

- The Phase 3C-2 Architecture Review identified the Phase 3C-1B publisher
  boundary as the correct backend insertion point.
- Local consumers (`purgeArchive()`, `featureThread()`, `deleteFeatured()`,
  `buildArchiveIndex()`, and the nginx read path) still depend on the local
  archive tree, so C2 must preserve local authoritative behavior.
- Dual-write with an optional external leg gives externalization evidence
  without making NAS or public URL behavior part of the first C2 round.
- Transaction persistence, queue/resume machinery, URL redesign, and object
  storage are separate future phases, not prerequisites for first backend
  extraction.

### Phase 3C-1B Closed: Implementation Verified

Decision:

```text
Phase 3C-1B

CLOSED

Status

IMPLEMENTATION VERIFIED

Summary

The frozen Archive Writer Specification has been fully validated through
the RI-01 ~ RI-04 reference implementation series.

No Implementation Evidence requiring Specification changes was discovered.

Future work (C2 and beyond) shall be treated as new engineering work,
not continuation of Phase 3C-1B.
```

Final reviewer declaration:

```text
Phase 3C-1B Status: COMPLETE
Architecture: COMPLETE
Specification: IMPLEMENTATION VERIFIED
Reference Implementation: RI-01 PASS / RI-02 PASS / RI-03 PASS / RI-04 PASS
Final Verification: PASS
Current Active Patch: None
Phase Status: CLOSED
Next Engineering Phase: C2 - Storage Backend Externalization
```

Reason:

- Every step from architecture through specification, RI-01 through RI-04,
  and Final Verification carried a gate, a rollback artifact, a review, a
  ledger entry, and a session log entry.
- The Final Verification Review confirmed conformance to the frozen
  specification; findings F1-F7 are Future Work, not specification
  failures, and none blocks closure.
- C2 (Storage Backend Externalization: replacing the ArchivePublisher
  backend's local filesystem with a NAS backend) starts as new engineering
  work with its own governance, not as a continuation of this phase.

### Phase 3C-1B Specification Approved And Frozen

Decision:

```text
Specification Approved
Status: FROZEN
Next Stage: Reference Implementation
Rule: No further architecture expansion unless implementation reveals a blocker.
```

Phase 3C-1B has moved from architecture/planning/specification into
contract-driven reference implementation. The frozen specification is:

```text
.ai/PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md
```

Specification changes require implementation evidence. Implementation
difficulty alone is not sufficient reason to modify the specification.

Acceptable evidence for reopening the specification includes:

```text
contract contradiction
PHP runtime incompatibility
existing archive DB schema incompatibility
inability to preserve the Compatibility Contract
previously unknown production behavior that violates a frozen assumption
```

Reason:

- Architecture review, implementation planning, C1a safety patch, C1a review,
  and C1b specification are complete enough to support coding.
- Continuing to add architecture/specification documents would create
  Documentation Creep without improving the first implementation patch.
- The next validation step is implementation testing the architecture, not
  architecture expanding ahead of implementation.

### Adopt Phase 3C-1B-RI Reference Implementation Patch Series

Decision: The next stage should be named Phase 3C-1B-RI, with the following
reference implementation sequence:

```text
RI-01 ArchivePublisher Wrapper
RI-02 Strict Verification
RI-03 Manifest
RI-04 Failure Evidence
```

Reference Implementation is not Production Rollout. RI patches must remain
small, reviewable, independently rollbackable, and independently verifiable.

RI-01 must target zero functional change:

```text
@copy(...)              -> ArchivePublisher::copy(...)  -> copy(...)
@file_put_contents(...) -> ArchivePublisher::write(...) -> file_put_contents(...)
```

RI-01 establishes the Publisher Boundary only. It must preserve current local
filesystem behavior and avoid broader `archiveThread()` restructuring unless
the smallest boundary extraction requires it.

Reason:

- Publisher Boundary enables later verification, manifest, failure evidence,
  NAS backend, and transaction-engine work without repeatedly reshaping
  `archiveThread()`.
- A zero-functional-change wrapper patch is easier to code review, roll back,
  syntax-check, and regression-test.
- The RI sequence aligns with ADVS-style small, reversible, evidence-producing
  changes.

### Freeze Governance Document Set For Phase 3C-1B-RI

Decision: No new governance document types may be added during Phase 3C-1B-RI.
The governance set is closed at:

```text
DECISIONS.md
PROJECT_MAP.md
SESSION_LOG.md
RI_IMPLEMENTATION_HISTORY.md
```

Routing rule:

```text
RI progress and gate decisions -> RI_IMPLEMENTATION_HISTORY.md
Decision changes               -> DECISIONS.md
Detailed process               -> SESSION_LOG.md
```

Exception: a new major phase (for example, an actual entry into Phase
3C-1B-C2) may introduce new document types, subject to its own review.

Reason:

- The current document set already covers ledger, decisions, index, and
  chronological detail without overlap.
- Adding further document types would recreate the Documentation Creep the
  2026-07-03 specification freeze was designed to stop.

## 2026-06-23

### Catalog Modernization Frontend Principle: CSS-first, minimal vanilla JS, no heavy frameworks

Decision: Catalog Modernization (and, by extension, Pixmicat frontend modernization) must deliver
UX improvements primarily with CSS plus a minimal amount of vanilla JavaScript. No heavyweight
frontend framework (React/Vue/etc.) may be introduced. All effects must be:

- **Low resource cost** — prefer GPU-friendly CSS (`opacity`/`transform`), `IntersectionObserver`
  with `unobserve` after use; no scroll/resize loops, no `setInterval`, no third-party libraries,
  no extra network requests.
- **Toggleable (可關閉)** — effects must be disableable. Honor `prefers-reduced-motion`, and the
  real implementation should also expose a user-facing off switch (or a stored setting).
- **Progressive enhancement** — base content/layout must work with CSS only; JS only enhances.
  If JS is blocked/unsupported, the page must remain fully usable (e.g. cards stay visible).

Reason:

- Aligns with blueprint Objective D ("avoid excessive JavaScript dependencies"), PROJECT_VISION §4
  (progressive enhancement, performance budget), and the Infinity Next cautionary case (heavy
  rewrite/framework risk).
- Keeps the catalog cheap to serve and maintain, consistent with the static-gen + light-JS ethos.

Compliance note: the current public mockup (`staging/catalog_sample.htm`, v4) already follows this —
CSS-driven hover/zoom, IntersectionObserver fade-in that unobserves, a `.js-anim` gate so cards
stay visible without JS, `prefers-reduced-motion` respected, no framework, no external resource.
Open item for the real build: add an explicit user-facing effects off switch (the mockup currently
relies on `prefers-reduced-motion` + graceful degradation only).

### Adopt PIXMICAT_LONG_TERM_BLUEPRINT as Top-Level Living Reference

Decision: `~/codex-test/PIXMICAT_LONG_TERM_BLUEPRINT.md` is adopted as the top-level
engineering blueprint and living document. Its long-term objectives **A–H** are the canonical
objective taxonomy. `PROJECT_VISION.md`, `TECHNICAL_DEBT.md`, and `ROADMAP.md` are aligned to
A–H (VISION §6.1, ROADMAP §0.1 mapping table, TECHNICAL_DEBT register `Obj` column).

Reason:

- The blueprint refines and supersedes the earlier charter as the standing direction document;
  it explicitly requires VISION/TECHNICAL_DEBT/ROADMAP/DECISIONS to stay in sync.
- Cross-mapping objectives ↔ debt ↔ phases keeps the outline deliverables coherent and reviewable.

Directional confirmations carried from the blueprint (not yet board-specific commitments):

- Objective C (MariaDB) and H (storage): "measure first, do not rush" — keeps open decisions
  #2 and #3 in `NEXT_ACTIONS.md` in the "measure before deciding" state.
- Objective G: reversible moderation (soft-hide/quarantine) preferred over deletion as default.
- No production change in this session; documentation-only, governance-compliant.

### Adopt Charter Deliverables as Outline-First Documents

Decision: The three modernization-charter deliverables — `PROJECT_VISION.md`,
`TECHNICAL_DEBT.md`, and `ROADMAP.md` — are created in `.ai/` as **outline versions first**
(chapter skeletons + key bullets), to be expanded section-by-section after the requester
selects priorities.

Reason:

- Requester chose "outline first, then expand" to avoid misdirected effort on a 20-year-wide
  scope before priorities are confirmed.
- Keeps the documentation-only, governance-compliant posture (no production changes).

### Modernization Direction: Incremental, No Rewrite, Keep Static-Gen Model

Decision: Pixmicat modernization follows incremental, reversible change on the existing
PHP + static-HTML-generation + module architecture. No platform replacement (not LynxChan,
not vichan); no big-bang rewrite.

Reason:

- External research: Infinity Next (Laravel rewrite) was abandoned (licensing + CAPTCHA),
  a direct cautionary case for the charter's "avoid unnecessary rewrites" constraint.
- vichan/lainchan (closest architecture) validates keeping static-gen + dynamic-PHP model.
- LynxChan is a modern reference for JSON-first/modular front-end, not a migration target.

## 2026-06-15

### Adopt Mandatory Project Governance Policy

Decision: The handoff package now has a mandatory Project Governance Policy.

Reason:

- Future contributors need a reliable workflow for startup, shutdown, documentation, and source-of-truth handling.
- Important project knowledge must not exist only in chat output.
- The handoff package must be the primary source of truth when it conflicts with chat history, memory, comments, or assumptions.

Policy:

- All project-related work must be documented in the handoff package.
- Before starting any project work, contributors must read all files under `.ai/` and review `CURRENT_STATUS.md`, `DECISIONS.md`, `OPEN_QUESTIONS.md`, and `NEXT_ACTIONS.md`.
- After completing any task, contributors must update `SESSION_LOG.md` and any other handoff documents affected by the work.
- Bazukachan and Pixmicat findings, decisions, and implementation plans must remain separate unless an explicit cross-project relationship is documented.
- AI agents and human maintainers must follow this policy before making recommendations, implementation plans, code changes, or architecture decisions.

### Adopt Change Control Policy

Decision: The project now requires explicit documentation gates for architecture decisions, implementation completion, and future work items.

Reason:

- Architectural decisions need a single accepted record.
- Implementation completion must leave a chronological trace.
- Future work must remain visible to future contributors.

Policy:

- No architectural decision is considered accepted until it is recorded in `DECISIONS.md`.
- No implementation task is considered complete until `SESSION_LOG.md` has been updated.
- No future work item may be added without being recorded in `NEXT_ACTIONS.md`.

### Keep the Two Project Lines Separate

Decision: Treat `/srv/majeur` and `/var/www/konomi/00` as separate systems.

Reason:

- `/srv/majeur` is the Bazukachan line and may be publicly named Zawarudo Board.
- `/var/www/konomi/00` is Pixmicat!-PIO / Konomi.
- API behavior, routing, and implementation constraints must not be copied between them without audit.

### Do Not Modify Production Code From This Handoff Task

Decision: This task only creates documentation under `~/codex-test/projects/zawarudo-board/`.

Reason:

- The requested output is a local handoff package.
- The user explicitly prohibited modifications to `/srv/majeur`, `/var/www/konomi/00`, and production website files.

### Bazukachan Has an Existing JSON API Baseline

Decision: Future Bazukachan API work should begin by documenting and validating the existing 4chan-compatible JSON API.

Reason:

- `/srv/majeur/inc/api.php` exists and identifies itself as a 4chan-compatible JSON API translation class.
- Generated JSON files such as `catalog.json`, `threads.json`, and `res/{thread_id}.json` are present.

### Avoid Cross-Board Post Lookup Until ID Scope Is Solved

Decision: Avoid `GET /api/post/{id}` unless cross-board ID uniqueness is proven or a lookup strategy is designed.

Reason:

- The safer design direction is `GET /api/post/{board}/{id}`.
- Board-scoped lookup avoids assuming global post ID uniqueness.

### Pixmicat API Requires Its Own Audit

Decision: Pixmicat API work must start with a separate read-only audit of Pixmicat routing, modules, and data access.

Reason:

- `mod_api.php` belongs to Pixmicat, not Bazukachan.
- In this observation, `/var/www/konomi/00/module/mod_api.php` was not present.
- Pixmicat has module conventions that must be respected.

### Archive Video Player Bug Fix: Use Minimal str_replace in archiveThread()

Decision: The recommended fix for the archive video player bug is Option A — a targeted str_replace of `player.php?v=/virtuelles/src/` to `player.php?v=/virtuelles/archive/src/` inserted in `Archive::archiveThread()` immediately after the existing href rewrite (archive.php line ~50), before the file_put_contents write (line ~68).

Reason:

- The fix is three lines, does not touch any other logic, and the replacement string is sufficiently specific to avoid false matches.
- Option B (using config variables) carries silent-failure risk if variable names differ from assumptions; Option A's hardcoded strings are safer for the first implementation.
- This fix is a hard pre-requisite for Phase 4 cutover; it must pass staging validation before any media path migration proceeds.
- The fix only affects future archive generation; existing 197 affected HTML files require a separate batch repair step (described in ARCHIVE_VIDEO_PLAYER_FIX_PLAN.md).

### Prefer Independent Static Subdirectory for Tomari Guruguru Integration

Decision: For Konomi homepage planning, Tomari Guruguru should be treated as an independent static app, preferably deployed under a same-origin subdirectory such as `/tomari-guruguru/`. If homepage embedding is required, iframe-loading that independent page is preferred over direct React embedding.

Reason:

- `/var/www/konomi/index.html` is a legacy frameset homepage that loads `menu.html` and `mainmenu.htm`.
- `/var/www/konomi/00/index.htm` is generated Pixmicat output from `inc_pixmicat.tpl`, with existing CSS, jQuery, Pixmicat scripts, and module hooks.
- Tomari Guruguru is a React/Vite app with full-page assumptions and global runtime behavior.
- Direct embedding would create higher CSS, JavaScript, event, and asset-path conflict risk.
- A same-origin static subdirectory preserves isolation, can be linked first, and can later be iframe-embedded with lower risk.

Constraints:

- This is an analysis/planning decision only; no production files were modified.
- Bundled Tomari character/audio assets must not be deployed publicly until rights are confirmed or assets are replaced with owned/permitted material.
